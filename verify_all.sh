#!/usr/bin/env bash
# HoneySpeak v1.5.0 Consolidated Verification Runner
# Strictly pure Honey V1 (`~/bin/hny 1.0.0`) + standard coreutils — ZERO Python.
# Strictly read-only on /home/kingchipo/HoneyDev/; all outputs live under /home/kingchipo/AGDEV/honeyspeak/.
#
# Usage:
#   ./verify_all.sh --quick   # Structural audit + R30/R31/R35..R41 masters + --orders 12 + Law-L1 Ex 18..20 + GPU validate + SHA-256
#   ./verify_all.sh --full    # Everything in --quick PLUS all 30 unified suites (r9..r31 + r35..r41) on all 45 unified libraries

set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT"

HNY="${HNY:-$HOME/bin/hny}"
MODE="${1:---quick}"

LIBS45=(
  src/unified/core.hny
  src/unified/sandhi_tools.hny
  src/unified/rupa_engine.hny
  src/vcheck.hny
  src/speak.hny
  src/scene.hny
  src/tour.hny
  src/unified/gfx.hny
  src/unified/film.hny
  src/unified/tour3d.hny
  src/unified/native_crystal.hny
  src/unified/native_media.hny
  src/unified/native_sound_agent.hny
  src/unified/native_frontier.hny
  src/unified/native_physics.hny
  src/unified/api_object_closure.hny
  src/unified/api_ganita_proofs.hny
  src/unified/api_algebra_dynamics.hny
  src/unified/api_primes_spectral.hny
  src/unified/api_panini_discover.hny
  src/unified/api_panini_compile.hny
  src/unified/hx_trust_laws.hny
  src/unified/hx_movers_exact.hny
  src/unified/hx_crystal_memory.hny
  src/unified/hx_solids_waves.hny
  src/unified/mem_geom_ntt.hny
  src/unified/mem_curve_interval.hny
  src/unified/mem_rank_plan.hny
  src/unified/snd_pcm_dict.hny
  src/unified/lt_engine_clocks.hny
  src/unified/pc_light_circuits.hny
  src/unified/bp_save_audit.hny
  src/unified/im_plane_search.hny
  src/unified/im_context_tower.hny
  src/unified/im_flow_epistemic.hny
  src/unified/im_rule_induce.hny
  src/unified/im_plant_measure.hny
  src/unified/im_memory_near.hny
  src/unified/world_physics.hny
  src/unified/world_pbr.hny
  src/unified/world_scene_graph.hny
  src/unified/world_camera.hny
  src/unified/world_export.hny
  src/unified/world_esfr.hny
  src/unified/world_audio.hny
)

echo "================================================================"
echo "  HoneySpeak v1.5.0 Verification Runner (mode: $MODE)"
echo "  Runtime: $("$HNY" version 2>&1 | head -n 1)"
echo "================================================================"

echo "[1/8] Checking zero-Python boundary (core + skills) & 45-library presence..."
py_cnt=$(find "$ROOT/src" "$ROOT/examples" "$ROOT/tests" "$ROOT/fuzz" "$ROOT/skills" "$ROOT/spec" "$ROOT/checklist" -name '*.py' 2>/dev/null | wc -l)
if [ "$py_cnt" -ne 0 ]; then
  echo "FAIL: Found $py_cnt Python files in HoneySpeak core/skills!"
  exit 1
fi
for f in "${LIBS45[@]}"; do
  [ -f "$f" ] || { echo "FAIL: Missing library $f"; exit 1; }
done
total_lines=$(wc -l "${LIBS45[@]}" | tail -n 1 | awk '{print $1}')
echo "  OK: 45 unified libraries present ($total_lines source lines), PY_FILES_CORE_AND_SKILLS=0"

echo "[2/8] Auditing 0 symbol collisions & pure-library side-effect ban..."
dups=$(grep -hE '^[A-Za-z_][A-Za-z0-9_]*[[:space:]]*(\(|=)' "${LIBS45[@]}" \
  | sed -E 's/^([A-Za-z_][A-Za-z0-9_]*).*/\1/' | sort | uniq -d | wc -l)
if [ "$dups" -ne 0 ]; then
  echo "FAIL: Found $dups duplicate top-level symbols across 45 libraries!"
  exit 1
fi
pure_libs=("${LIBS45[@]:10}")
bad_top=$(grep -nE '^(ask|flow[[:space:]]+on|state|crystal|number|know|plant|file)\b' "${pure_libs[@]}" | wc -l || true)
if [ "$bad_top" -ne 0 ]; then
  echo "FAIL: Found $bad_top forbidden top-level statements in pure libraries #11-#45!"
  exit 1
fi
echo "  OK: DUPLICATE_SYMBOLS_45=0, FORBIDDEN_TOPLEVEL_11_45=0"

echo "[3/8] Verifying all pre-run prediction SHA-256 hashes..."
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
echo "  OK: PRED_SHA256 OK=$pred_ok FAIL=0"

echo "[4/8] Running Layer 10 (R30), Layer 11 (R31), & Layer 12 (R35..R41) master suites on all 45 libraries..."
out30=$("$HNY" merge "${LIBS45[@]}" fuzz/r30_honeysound_all4.hny | "$HNY" run - 2>&1)
printf "%s\n" "$out30" | grep -q "decided  \[25439654452887726151667110739, 1\]" || { echo "FAIL: R30_ALL_PASS != 1"; exit 1; }
out31=$("$HNY" merge "${LIBS45[@]}" fuzz/r31_honeymind_all6.hny | "$HNY" run - 2>&1)
printf "%s\n" "$out31" | grep -q "decided  \[25439659175254209021312324435, 1\]" || { echo "FAIL: R31_ALL_PASS != 1"; exit 1; }
out35=$("$HNY" merge "${LIBS45[@]}" fuzz/r35_world_physics_pbr.hny | "$HNY" run - --values 2>&1)
printf "%s\n" "$out35" | grep -q 'R35_ALL_PASS.*1' || printf "%s\n" "$out35" | tail -n 1 | grep -qE '(, 1\]|^1$)' || { echo "FAIL: R35_ALL_PASS != 1"; exit 1; }
out36=$("$HNY" merge "${LIBS45[@]}" fuzz/r36_world_scene_graph.hny | "$HNY" run - --values 2>&1)
printf "%s\n" "$out36" | grep -q 'R36_ALL_PASS.*1' || printf "%s\n" "$out36" | tail -n 1 | grep -qE '(, 1\]|^1$)' || { echo "FAIL: R36_ALL_PASS != 1"; exit 1; }
out37=$("$HNY" merge "${LIBS45[@]}" fuzz/r37_world_camera.hny | "$HNY" run - --values 2>&1)
printf "%s\n" "$out37" | grep -q 'R37_ALL_PASS.*1' || printf "%s\n" "$out37" | tail -n 1 | grep -qE '(, 1\]|^1$)' || { echo "FAIL: R37_ALL_PASS != 1"; exit 1; }
out38=$("$HNY" merge "${LIBS45[@]}" fuzz/r38_world_export.hny | "$HNY" run - --values 2>&1)
printf "%s\n" "$out38" | grep -q 'R38_ALL_PASS.*1' || printf "%s\n" "$out38" | tail -n 1 | grep -qE '(, 1\]|^1$)' || { echo "FAIL: R38_ALL_PASS != 1"; exit 1; }
out39=$("$HNY" merge "${LIBS45[@]}" fuzz/r39_world_esfr.hny | "$HNY" run - --values 2>&1)
printf "%s\n" "$out39" | grep -q 'R39_ALL_PASS.*1' || printf "%s\n" "$out39" | tail -n 1 | grep -qE '(, 1\]|^1$)' || { echo "FAIL: R39_ALL_PASS != 1"; exit 1; }
out40=$("$HNY" merge "${LIBS45[@]}" fuzz/r40_world_compiler.hny | "$HNY" run - --values 2>&1)
printf "%s\n" "$out40" | grep -q 'R40_ALL_PASS.*1' || printf "%s\n" "$out40" | tail -n 1 | grep -qE '(, 1\]|^1$)' || { echo "FAIL: R40_ALL_PASS != 1"; exit 1; }
out41=$("$HNY" merge "${LIBS45[@]}" fuzz/r41_coupled_physics_audio.hny | "$HNY" run - --values 2>&1)
printf "%s\n" "$out41" | grep -q 'R41_ALL_PASS.*1' || printf "%s\n" "$out41" | tail -n 1 | grep -qE '(, 1\]|^1$)' || { echo "FAIL: R41_ALL_PASS != 1"; exit 1; }
echo "  OK: R30=1, R31=1, R35=1, R36=1, R37=1, R38=1, R39=1, R40=1, R41=1 on all 45 unified libraries"

echo "[5/8] Running --orders 12 order-independence audit across all 45 libraries..."
o12=$("$HNY" merge "${LIBS45[@]}" fuzz/r38_world_export.hny | "$HNY" run - --orders 12 2>&1)
printf "%s\n" "$o12" | grep -q "The same answers in 12 other orders" || { echo "FAIL: --orders 12 did not confirm invariance"; exit 1; }
o12_line=$(printf "%s\n" "$o12" | grep "The same answers in 12 other orders" | tail -n 1)
echo "  OK: $o12_line"

echo "[6/8] Verifying binary media artifacts & native Honey CLI operators..."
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
"$HNY" measure fuzz/r31_honeymind_all6.hny >/dev/null 2>&1 || true

echo "[7/8] Running Law-L1 gate (--orders 4 --assert-pass) on showcase worlds & optional hny_gpu validation..."
for ex in \
  examples/18_vessel_living_rainbow.hny \
  examples/19_realistic_water_pour.hny \
  examples/20_declarative_water_pour.hny; do
  gate_out=$("$ROOT/honeyspeak_gate.sh" "$ex" --orders 4 --assert-pass 2>&1) || {
    echo "FAIL: Law-L1 gate refused $ex: $gate_out"
    exit 1
  }
  echo "  OK: $gate_out"
done

GPU_BIN=""
if [[ -n "${HNY_GPU:-}" && -x "${HNY_GPU}" ]]; then
  GPU_BIN="$HNY_GPU"
elif [[ -x "$HOME/HoneyDev/Honey Lang2/honey/target/release/hny_gpu" ]]; then
  GPU_BIN="$HOME/HoneyDev/Honey Lang2/honey/target/release/hny_gpu"
elif [[ -x "$HOME/HoneyDev/Honey Lang2/honey/target/debug/hny_gpu" ]]; then
  GPU_BIN="$HOME/HoneyDev/Honey Lang2/honey/target/debug/hny_gpu"
elif command -v hny_gpu >/dev/null 2>&1; then
  GPU_BIN="$(command -v hny_gpu)"
fi

if [[ -n "$GPU_BIN" && -s fuzz/out/declarative_water_pour_esfr.wgsl ]]; then
  gpu_val=$("$GPU_BIN" validate fuzz/out/declarative_water_pour_esfr.wgsl --w 640 --h 360 --stages 3 2>&1) || {
    echo "FAIL: hny_gpu validate failed on declarative_water_pour_esfr.wgsl:"
    printf "%s\n" "$gpu_val"
    exit 1
  }
  echo "  OK: $(printf "%s\n" "$gpu_val" | head -n 1)"
else
  echo "  SKIP: optional hny_gpu validate (hny_gpu binary or fuzz/out/declarative_water_pour_esfr.wgsl not present)"
fi

if [ "$MODE" = "--full" ]; then
  echo "[8/8] Running ALL 30 unified suites (r9..r31 + r35..r41) on all 45 unified libraries..."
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
    fuzz/r40_world_compiler.hny fuzz/r41_coupled_physics_audio.hny; do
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
  echo "[8/8] Skipping full 30-suite sweep in --quick mode (run './verify_all.sh --full' for all 30 suites)."
fi

echo "================================================================"
echo "  HONEYSPEAK v1.5.0 VERIFICATION: ALL CHECKS PASSED"
echo "================================================================"
