#!/usr/bin/env bash
# HoneySpeak v1.7.0 Consolidated Verification Runner
# Strictly pure Honey V1 (`~/bin/hny 1.0.0`) + HoneySpeakC + standard coreutils — ZERO Python.
# Strictly read-only on /home/kingchipo/HoneyDev/; all outputs live under /home/kingchipo/AGDEV/honeyspeak/.
#
# Usage:
#   ./verify_all.sh --quick   # Structural audit + 8 skills + gate tests + R30/R31/R35..R42/R45 + --orders 12 + Ex 18..22 + GPU validate + SHA-256 + doctor
#   ./verify_all.sh --full    # Everything in --quick PLUS all 32 unified suites (r9..r31 + r35..r42 + r45) on all 46 unified libraries

set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT"

HNY="${HNY:-$HOME/bin/hny}"
MODE="${1:---quick}"

# Load canonical 45-library manifest (`libs.list`) — single source of truth
LIBS_MANIFEST="$ROOT/libs.list"
[ -f "$LIBS_MANIFEST" ] || { echo "FAIL: Missing library manifest $LIBS_MANIFEST"; exit 1; }
LIBS45=()
while IFS= read -r _lib_line; do
  [[ -z "$_lib_line" || "$_lib_line" == \#* ]] && continue
  LIBS45+=("$_lib_line")
done < "$LIBS_MANIFEST"

HS_VERSION="$(tr -d '[:space:]' < "$ROOT/VERSION" 2>/dev/null || echo 'v1.7.0')"

echo "================================================================"
echo "  HoneySpeak ${HS_VERSION} Verification Runner (mode: $MODE)"
echo "  Runtime: $("$HNY" version 2>&1 | head -n 1)"
echo "================================================================"

echo "[1/9] Checking zero-Python boundary (core + skills) & ${#LIBS45[@]}-library manifest..."
py_cnt=$(find "$ROOT/src" "$ROOT/examples" "$ROOT/tests" "$ROOT/fuzz" "$ROOT/skills" "$ROOT/spec" "$ROOT/checklist" -name '*.py' 2>/dev/null | wc -l)
if [ "$py_cnt" -ne 0 ]; then
  echo "FAIL: Found $py_cnt Python files in HoneySpeak core/skills!"
  exit 1
fi
for f in "${LIBS45[@]}"; do
  [ -f "$f" ] || { echo "FAIL: Missing library $f"; exit 1; }
done
total_lines=$(wc -l "${LIBS45[@]}" | tail -n 1 | awk '{print $1}')
echo "  OK: ${#LIBS45[@]} unified libraries present ($total_lines source lines), PY_FILES_CORE_AND_SKILLS=0"

echo "[2/9] Auditing 0 symbol collisions & pure-library side-effect ban..."
dups=$(grep -hE '^[A-Za-z_][A-Za-z0-9_]*[[:space:]]*(\(|=)' "${LIBS45[@]}" \
  | sed -E 's/^([A-Za-z_][A-Za-z0-9_]*).*/\1/' | sort | uniq -d | wc -l)
if [ "$dups" -ne 0 ]; then
  echo "FAIL: Found $dups duplicate top-level symbols across ${#LIBS45[@]} libraries!"
  exit 1
fi
pure_libs=("${LIBS45[@]:10}")
bad_top=$(grep -nE '^(ask|flow[[:space:]]+on|state|crystal|number|know|plant|file)\b' "${pure_libs[@]}" | wc -l || true)
if [ "$bad_top" -ne 0 ]; then
  echo "FAIL: Found $bad_top forbidden top-level statements in pure libraries #11-#45!"
  exit 1
fi
echo "  OK: DUPLICATE_SYMBOLS_${#LIBS45[@]}=0, FORBIDDEN_TOPLEVEL_11_${#LIBS45[@]}=0"

echo "[3/9] Verifying pre-run prediction SHA-256 hashes & round report coverage..."
pred_ok=0
pred_fail=0
for h in tests/*.sha256; do
  if sha256sum -c "$h" >/dev/null 2>&1; then
    pred_ok=$((pred_ok + 1))
  else
    echo "  FAIL: $h"
    pred_fail=$((pred_fail + 1))
  fi
done
if [ "$pred_fail" -ne 0 ]; then
  echo "FAIL: PRED_SHA256 OK=$pred_ok FAIL=$pred_fail"
  exit 1
fi
# Ensure every Layer-12 suite r35..r42 has a report in tests/ and every round >= 42 has a .pred.sha256
cov_fail=0
for sf in fuzz/r3[5-9]_*.hny fuzz/r4[0-9]_*.hny; do
  [ -f "$sf" ] || continue
  rnum=$(basename "$sf" | sed -E 's/^r([0-9]+)_.*/\1/')
  if ! ls tests/"${rnum}"_*.md >/dev/null 2>&1; then
    echo "  FAIL: Missing verification report tests/${rnum}_*.md for $sf"
    cov_fail=$((cov_fail + 1))
  fi
  if [ "$rnum" -ge 42 ] && ! ls tests/"${rnum}"_*.sha256 >/dev/null 2>&1; then
    echo "  FAIL: Missing immutable pre-run .sha256 sheet for Round $rnum ($sf)"
    cov_fail=$((cov_fail + 1))
  fi
done
if [ "$cov_fail" -ne 0 ]; then
  echo "FAIL: Round report/prediction coverage violations=$cov_fail"
  exit 1
fi
echo "  OK: PRED_SHA256 OK=$pred_ok FAIL=0, ROUND_COVERAGE_OK=1"

echo "[4/9] Running Layer 10 (R30), Layer 11 (R31), Layer 12 (R35..R42) & Native Compiler Bridge (R45) on all ${#LIBS45[@]} libraries..."
out30=$("$HNY" merge "${LIBS45[@]}" fuzz/r30_honeysound_all4.hny | "$HNY" run - 2>&1)
printf "%s\n" "$out30" | grep -q "decided  \[25439654452887726151667110739, 1\]" || { echo "FAIL: R30_ALL_PASS != 1"; exit 1; }
out31=$("$HNY" merge "${LIBS45[@]}" fuzz/r31_honeymind_all6.hny | "$HNY" run - 2>&1)
printf "%s\n" "$out31" | grep -q "decided  \[25439659175254209021312324435, 1\]" || { echo "FAIL: R31_ALL_PASS != 1"; exit 1; }
for rfile in \
  fuzz/r35_world_physics_pbr.hny \
  fuzz/r36_world_scene_graph.hny \
  fuzz/r37_world_camera.hny \
  fuzz/r38_world_export.hny \
  fuzz/r39_world_esfr.hny \
  fuzz/r40_world_compiler.hny \
  fuzz/r41_coupled_physics_audio.hny \
  fuzz/r42_general_world_ergonomics.hny \
  fuzz/r45_native_compiler.hny \
  fuzz/r47_v210_native_ask_run_crt.hny \
  fuzz/r48_v220_desugar_bilingual.hny \
  fuzz/r49_v230_platform_complete.hny; do
  rout=$("$HNY" merge "${LIBS45[@]}" "$rfile" | "$HNY" run - --values 2>&1)
  printf "%s\n" "$rout" | tail -n 1 | grep -qE '(, 1\]|^1$)' || { echo "FAIL: $rfile ALL_PASS != 1"; exit 1; }
done
echo "  OK: R30=1, R31=1, R35..R42=1, R45=1, R47=1, R48=1, R49=1 on all ${#LIBS45[@]} unified libraries"

echo "[5/9] Running --orders 12 order-independence audit across all ${#LIBS45[@]} libraries..."
o12=$("$HNY" merge "${LIBS45[@]}" fuzz/r38_world_export.hny | "$HNY" run - --orders 12 2>&1)
printf "%s\n" "$o12" | grep -q "The same answers in 12 other orders" || { echo "FAIL: --orders 12 did not confirm invariance"; exit 1; }
o12_line=$(printf "%s\n" "$o12" | grep "The same answers in 12 other orders" | tail -n 1)
echo "  OK: $o12_line"

echo "[6/9] Verifying binary media artifacts, Unified 8-Skill linter, HoneySpeak doctor & hardened Law-L1 gate..."
if [ -s fuzz/out/r30_sanskrit_tone.wav ]; then
  wav_sha=$(sha256sum fuzz/out/r30_sanskrit_tone.wav | awk '{print $1}')
  [ "$wav_sha" = "e95141361ae5b314a29ae399efbfd120c58c76eb5990e8238fb4bb6598c7138e" ] || { echo "FAIL: WAV SHA-256 mismatch ($wav_sha)"; exit 1; }
  echo "  OK: PCM WAV verified (r30_sanskrit_tone.wav SHA-256=$wav_sha)"
else
  mkdir -p fuzz/out
  "$ROOT/honeyspeak.sh" wav "धर्मक्षेत्रे कुरुक्षेत्रे समवेता युयुत्सवः" fuzz/out/r30_sanskrit_tone.wav >/dev/null
  wav_sha=$(sha256sum fuzz/out/r30_sanskrit_tone.wav | awk '{print $1}')
  echo "  OK: Regenerated PCM WAV on fresh clone (SHA-256=$wav_sha)"
fi
sk_out=$("$ROOT/skills/verify_skills.sh" 2>&1) || { echo "FAIL: skills/verify_skills.sh failed"; printf "%s\n" "$sk_out"; exit 1; }
echo "  OK: $(printf "%s\n" "$sk_out" | tail -n 1)"
doc_out=$("$ROOT/honeyspeak.sh" doctor 2>&1) || { echo "FAIL: honeyspeak.sh doctor failed"; printf "%s\n" "$doc_out"; exit 1; }
echo "  OK: $doc_out"
gt_out=$("$ROOT/fuzz/test_gate.sh" 2>&1) || { echo "FAIL: fuzz/test_gate.sh failed"; printf "%s\n" "$gt_out"; exit 1; }
echo "  OK: $(printf "%s\n" "$gt_out" | tail -n 1)"

echo "[7/9] Running Law-L1 gate (--orders 4 --assert-pass) on showcase worlds & optional hny_gpu validation..."
for ex in \
  examples/18_vessel_living_rainbow.hny \
  examples/19_realistic_water_pour.hny \
  examples/20_declarative_water_pour.hny \
  examples/21_sanskrit_world_symphony.hny \
  examples/22_alien_world_vista.hny \
  examples/23_bilingual_sanskrit_native.hny; do
  gate_out=$("$ROOT/honeyspeak_gate.sh" "$ex" --orders 4 --assert-pass 2>&1) || {
    echo "FAIL: Law-L1 gate refused $ex: $gate_out"
    exit 1
  }
  echo "  OK: $gate_out"
done

GPU_BIN=""
if [[ -n "${HNY_GPU:-}" && -x "${HNY_GPU}" ]]; then
  GPU_BIN="$HNY_GPU"
elif [[ -x "$HOME/bin/hny_gpu" ]]; then
  GPU_BIN="$HOME/bin/hny_gpu"
elif [[ -x "$HOME/HoneyDev/Honey Lang2/honey/target/release/hny_gpu" ]]; then
  GPU_BIN="$HOME/HoneyDev/Honey Lang2/honey/target/release/hny_gpu"
elif [[ -x "$HOME/HoneyDev/Honey Lang2/honey/target/debug/hny_gpu" ]]; then
  GPU_BIN="$HOME/HoneyDev/Honey Lang2/honey/target/debug/hny_gpu"
elif command -v hny_gpu >/dev/null 2>&1; then
  GPU_BIN="$(command -v hny_gpu)"
fi

if [[ -n "$GPU_BIN" ]]; then
  if [[ -s fuzz/out/declarative_water_pour_esfr.wgsl ]]; then
    gpu_val=$("$GPU_BIN" validate fuzz/out/declarative_water_pour_esfr.wgsl --w 640 --h 360 --stages 3 2>&1) || {
      echo "FAIL: hny_gpu validate failed on declarative_water_pour_esfr.wgsl:"
      printf "%s\n" "$gpu_val"
      exit 1
    }
    echo "  OK: $(printf "%s\n" "$gpu_val" | head -n 1)"
  fi
  ex21_gpu=$("$ROOT/honeyspeak.sh" validate-esfr examples/21_sanskrit_world_symphony.hny --expr sw_esfr_d --w 640 --h 360 --stages 3 2>&1) || {
    echo "FAIL: hny_gpu validate failed on Example 21:"
    printf "%s\n" "$ex21_gpu"
    exit 1
  }
  echo "  OK: Ex21 $(printf "%s\n" "$ex21_gpu" | head -n 1)"
else
  echo "  SKIP: optional hny_gpu validate (hny_gpu binary not present)"
fi

echo "[8/9] Verifying generalized world-wav CLI Deva == IAST parity..."
"$ROOT/honeyspeak.sh" world-wav "आघातः" /tmp/hs_verify_imp_d.wav 0.1 8000 128 160 440 1 >/dev/null
"$ROOT/honeyspeak.sh" world-wav "āghātaḥ" /tmp/hs_verify_imp_i.wav 0.1 8000 128 160 440 1 >/dev/null
imp_d_sha=$(sha256sum /tmp/hs_verify_imp_d.wav | awk '{print $1}')
imp_i_sha=$(sha256sum /tmp/hs_verify_imp_i.wav | awk '{print $1}')
imp_sz=$(wc -c < /tmp/hs_verify_imp_d.wav | tr -d ' ')
rm -f /tmp/hs_verify_imp_d.wav /tmp/hs_verify_imp_i.wav
if [ "$imp_d_sha" != "$imp_i_sha" ] || [ "$imp_sz" -ne 1644 ]; then
  echo "FAIL: world-wav Deva/IAST parity or size mismatch ($imp_sz B, $imp_d_sha vs $imp_i_sha)"
  exit 1
fi
echo "  OK: world-wav Deva==IAST ($imp_sz B, SHA-256=$imp_d_sha)"

if [ "$MODE" = "--full" ]; then
  echo "[9/9] Running ALL 31 unified suites (r9..r31 + r35..r42) on all 45 unified libraries..."
  pass=0
  fail=0
  for f in \
    fuzz/r9_grammar_lexicon.hny fuzz/r10_tour3d_verify.hny fuzz/r11_consonant_sutras_stems.hny \
    fuzz/r12_lrt_class3_verbs.hny fuzz/r13_lit_perfect_discourse.hny fuzz/r14_lun_lut_tour3d_discourse.hny \
    fuzz/r15_all10_lakaras_paricaya.hny fuzz/r16_san_krdanta_samasa.hny fuzz/r17_gerund_seq_2d_3d.hny \
    fuzz/r18_yan_taddhita.hny fuzz/r19_krtya_consonant_stems.hny fuzz/r20_pronouns_numerals.hny \
    fuzz/r21_paricaya_ext_compounds.hny fuzz/r22_paricaya_any_numerals_l45.hny fuzz/r23_vakya_vkvak_ext.hny \
    fuzz/r25_native_frontier.hny fuzz/r27_honeyapi_all6.hny fuzz/r28_honeyextract_all4.hny \
    fuzz/r29_honeymem_all3.hny fuzz/r30_honeysound_all4.hny fuzz/r31_honeymind_all6.hny \
    fuzz/r35_world_physics_pbr.hny fuzz/r36_world_scene_graph.hny fuzz/r37_world_camera.hny fuzz/r38_world_export.hny fuzz/r39_world_esfr.hny \
    fuzz/r40_world_compiler.hny fuzz/r41_coupled_physics_audio.hny fuzz/r42_general_world_ergonomics.hny fuzz/r45_native_compiler.hny fuzz/r47_v210_native_ask_run_crt.hny fuzz/r48_v220_desugar_bilingual.hny fuzz/r49_v230_platform_complete.hny; do
    out=$("$HNY" merge "${LIBS45[@]}" "$f" | "$HNY" run - 2>&1)
    if ! printf "%s\n" "$out" | grep -q "a wall"; then
      pass=$((pass + 1))
    else
      echo "  FAIL: $f"
      fail=$((fail + 1))
    fi
  done
  (
    cd fuzz
    LIBS45_P=("${LIBS45[@]/#/../}")
    out=$("$HNY" merge "${LIBS45_P[@]}" r24_native_honey_all4.hny | "$HNY" run - 2>&1)
    ! printf "%s\n" "$out" | grep -q "a wall"
  ) && pass=$((pass + 1)) || { echo "  FAIL: fuzz/r24_native_honey_all4.hny"; fail=$((fail + 1)); }
  out26=$("$HNY" merge "${LIBS45[@]}" fuzz/r26_native_physics.hny | "$HNY" run - 2>&1)
  last26=$(printf "%s\n" "$out26" | grep -E "decided|learned|a wall" | tail -n 1)
  if printf "%s\n" "$last26" | grep -q "decided  1"; then
    pass=$((pass + 1))
  else
    echo "  FAIL: fuzz/r26_native_physics.hny"
    fail=$((fail + 1))
  fi
  echo "  FULL_SUITE_45LIB: PASS=$pass FAIL=$fail"
  [ "$fail" -eq 0 ] || exit 1
else
  echo "[9/9] Skipping full 31-suite sweep in --quick mode (run './verify_all.sh --full' for all 31 suites)."
fi

echo "================================================================"
echo "  HONEYSPEAK ${HS_VERSION} VERIFICATION: ALL CHECKS PASSED"
echo "================================================================"
