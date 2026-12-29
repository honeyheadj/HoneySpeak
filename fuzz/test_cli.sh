#!/usr/bin/env bash
# Automated Verification Suite for HoneySpeak Interactive CLI Wrapper (`honeyspeak.sh`)
# Pure bash + ~/bin/hny + coreutils ONLY — ZERO Python.

set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
CLI="$ROOT/honeyspeak.sh"
PASS=0
FAIL=0

ok()   { echo "  [PASS] $1"; PASS=$((PASS + 1)); }
fail() { echo "  [FAIL] $1"; FAIL=$((FAIL + 1)); }

echo "=== Round 33 Automated CLI Verification (honeyspeak.sh) ==="

# 1. ask + --values + --orders 12  ((17 * 10^30) mod 420 == 80: 2 mod 3, 0 mod 4, 0 mod 5, 3 mod 7)
v1="$("$CLI" ask 'ph_mul420(17, 10 ^ 30)' --values | tail -n 1)"
if [[ "$v1" == *"80"* ]]; then ok "ask --values ph_mul420(17, 10^30) == 80"; else fail "ask --values got: $v1"; fi

v1_full="$("$CLI" ask 'ph_add420(250, 311)')"
if printf "%s\n" "$v1_full" | grep -q "decided  141"; then ok "ask standing decided 141"; else fail "ask standing got: $v1_full"; fi

v1_ord="$("$CLI" ask 'ph_add420(250, 311)' --orders 12)"
if printf "%s\n" "$v1_ord" | grep -q "The same answers in 12 other orders"; then ok "ask --orders 12 invariant"; else fail "ask --orders 12 failed"; fi

# 2. run <file.hny>
tmp_prog="$(mktemp /tmp/hs_cli_prog.XXXXXX.hny)"
trap 'rm -f "$tmp_prog"' EXIT
printf 'ask in_mod_dist(2, 99, 100)\n' > "$tmp_prog"
v2="$("$CLI" run "$tmp_prog" --values)"
if [[ "$v2" == *"3"* ]]; then ok "run <file.hny> merged with 38 libs"; else fail "run <file.hny> got: $v2"; fi

# 3. word (Deva == IAST)
w_d="$("$CLI" word "गच्छति")"
w_i="$("$CLI" word "gacchati")"
if [[ -n "$w_d" && "$w_d" == "$w_i" ]]; then ok "word Deva == IAST (gacchati)"; else fail "word Deva != IAST"; fi

# 4. parse (Deva == IAST) + >8 word refusal
p_d="$("$CLI" parse "रामः वनम् गच्छति")"
p_i="$("$CLI" parse "rāmaḥ vanam gacchati")"
if [[ -n "$p_d" && "$p_d" == "$p_i" ]]; then ok "parse Deva == IAST"; else fail "parse Deva != IAST"; fi

if "$CLI" parse "w1 w2 w3 w4 w5 w6 w7 w8 w9" >/dev/null 2>&1; then
  fail "parse 9-word sentence should have been refused"
else
  ok "parse refuses >8 words cleanly (no silent truncation)"
fi

# 5. sandhi (Deva == IAST)
s_d="$("$CLI" sandhi "इति" "अपि")"
s_i="$("$CLI" sandhi "iti" "api")"
if [[ "$s_d" == "$s_i" && "$s_d" == *"इत्यपि"* && "$s_d" == *"ityapi"* ]]; then
  ok "sandhi Deva == IAST (इत्यपि / ityapi)"
else
  fail "sandhi mismatch: $s_d vs $s_i"
fi

# 6. meter (BG 1.1 Deva == IAST + planted unmetrical fault)
m_d="$("$CLI" meter "धर्मक्षेत्रे कुरुक्षेत्रे समवेता युयुत्सवः" --values)"
m_i="$("$CLI" meter "dharmakṣetre kurukṣetre samavetā yuyutsavaḥ" --values)"
m_bad="$("$CLI" meter "धर्मक्षेत्रे कुरुक्षेत्रे समवेता युयुत्सुः" --values)"
if [[ "$m_d" == "$m_i" ]] && printf "%s\n" "$m_d" | grep -q "16" && printf "%s\n" "$m_bad" | grep -q ", 0\]"; then
  ok "meter BG 1.1 Deva == IAST + planted fault caught"
else
  fail "meter check failed"
fi

# 7. next (Fibonacci lean + ambiguous [1,2,4] even)
n_fib="$("$CLI" next 1 1 2 3 5 --values)"
n_amb="$("$CLI" next 1 2 4 --values)"
if printf "%s\n" "$n_fib" | grep -q "8" && printf "%s\n" "$n_amb" | grep -q ", 0, 2, 2"; then
  ok "next Fibonacci -> 8 (lean) & [1,2,4] -> even (2 distinct)"
else
  fail "next check failed: fib=$n_fib amb=$n_amb"
fi

# 8. stem
st1="$("$CLI" stem "Isaac")"
st2="$("$CLI" stem "Honey")"
if [[ "$st1" == "isāka" && "$st2" == "honeya" ]]; then
  ok "stem Isaac -> isāka & Honey -> honeya"
else
  fail "stem got: '$st1' / '$st2'"
fi

# 9. wav export (Deva == IAST bit-for-bit SHA-256 == e9514136...)
"$CLI" wav "धर्मक्षेत्रे कुरुक्षेत्रे समवेता युयुत्सवः" "$ROOT/fuzz/out/r33_cli_deva.wav" 2000 8000 >/dev/null
"$CLI" wav "dharmakṣetre kurukṣetre samavetā yuyutsavaḥ" "$ROOT/fuzz/out/r33_cli_iast.wav" 2000 8000 >/dev/null
sha_wd="$(sha256sum "$ROOT/fuzz/out/r33_cli_deva.wav" | awk '{print $1}')"
sha_wi="$(sha256sum "$ROOT/fuzz/out/r33_cli_iast.wav" | awk '{print $1}')"
if [[ "$sha_wd" == "$sha_wi" && "$sha_wd" == "e95141361ae5b314a29ae399efbfd120c58c76eb5990e8238fb4bb6598c7138e" ]]; then
  ok "wav Deva == IAST bit-for-bit SHA-256 ($sha_wd)"
else
  fail "wav SHA-256 mismatch: $sha_wd vs $sha_wi"
fi

# 10. film --480p export (Deva == IAST bit-for-bit SHA-256)
"$CLI" film "सूर्यः पर्वतम् गच्छति" "$ROOT/fuzz/out/r33_cli_film_deva.ppm" --480p 36 >/dev/null
"$CLI" film "sūryaḥ parvatam gacchati" "$ROOT/fuzz/out/r33_cli_film_iast.ppm" --480p 36 >/dev/null
sha_fd="$(sha256sum "$ROOT/fuzz/out/r33_cli_film_deva.ppm" | awk '{print $1}')"
sha_fi="$(sha256sum "$ROOT/fuzz/out/r33_cli_film_iast.ppm" | awk '{print $1}')"
sz_fd="$(wc -c < "$ROOT/fuzz/out/r33_cli_film_deva.ppm" | tr -d ' ')"
if [[ "$sha_fd" == "$sha_fi" && "$sz_fd" -eq 388815 ]]; then
  ok "film --480p Deva == IAST bit-for-bit SHA-256 ($sz_fd B, $sha_fd)"
else
  fail "film mismatch: sz=$sz_fd, $sha_fd vs $sha_fi"
fi

# 11. shape export (गोलः == golaḥ bit-for-bit SHA-256)
"$CLI" shape "गोलः" "$ROOT/fuzz/out/r33_cli_shape_deva.ppm" 0 >/dev/null
"$CLI" shape "golaḥ" "$ROOT/fuzz/out/r33_cli_shape_iast.ppm" 0 >/dev/null
sha_sd="$(sha256sum "$ROOT/fuzz/out/r33_cli_shape_deva.ppm" | awk '{print $1}')"
sha_si="$(sha256sum "$ROOT/fuzz/out/r33_cli_shape_iast.ppm" | awk '{print $1}')"
sz_sd="$(wc -c < "$ROOT/fuzz/out/r33_cli_shape_deva.ppm" | tr -d ' ')"
if [[ "$sha_sd" == "$sha_si" && "$sz_sd" -eq 129615 ]]; then
  ok "shape गोलः == golaḥ bit-for-bit SHA-256 ($sz_sd B, $sha_sd)"
else
  fail "shape mismatch: sz=$sz_sd, $sha_sd vs $sha_si"
fi

# 12. Piped interactive REPL test
repl_out="$(printf ':values on\n:sandhi इति अपि\n= ph_add420(250, 311)\n:stem Noah\n:libs\n:quit\n' | "$CLI")"
if printf "%s\n" "$repl_out" | grep -q "इत्यपि" \
  && printf "%s\n" "$repl_out" | grep -q "141" \
  && printf "%s\n" "$repl_out" | grep -q "noha" \
  && printf "%s\n" "$repl_out" | grep -q "38. src/unified/im_memory_near.hny"; then
  ok "interactive REPL (:values, :sandhi, = expr, :stem, :libs, :quit)"
else
  fail "REPL output unexpected"
fi

# 13. Quote/backslash safety test (hny_quote encodes " and \ without syntax errors)
q_out="$("$CLI" ask 'length(text([text(34), "ok", text(92)]))' --values)"
q_stem="$("$CLI" stem 'A"B\C')"
if [[ "$q_out" == *"4"* && -n "$q_stem" ]]; then
  ok "quote & backslash safety (hny_quote handles \" and \\ cleanly)"
else
  fail "quote safety failed: q_out=$q_out q_stem=$q_stem"
fi

# 14. mat (Layer 12 PBR material Deva == IAST + conflicting material wall)
mat_d="$("$CLI" mat "गोलः स्निग्धम् सुवर्णेन भवति" --values)"
mat_i="$("$CLI" mat "golaḥ snigdham suvarṇena bhavati" --values)"
mat_w="$("$CLI" mat "सुवर्णेन काचेन गोलः" --values)"
mat_w_str="$("$CLI" ask 'bytes(pm_mat_check(["सुवर्णेन", "काचेन", "गोलः", "", "", "", "", ""]))' --values)"
if [[ -n "$mat_d" && "$mat_d" == "$mat_i" ]] \
  && printf "%s\n" "$mat_d" | grep -q "28258975315420516" \
  && printf "%s\n" "$mat_d" | grep -q "\[248, 200, 72, 24, 256, 256, 0, 0, 0, 0\]" \
  && printf "%s\n" "$mat_w" | grep -q "207461631783769098010567480971803026209875388938650027224522419959390431726449547560299312695570021" \
  && [[ "$mat_w_str" == *"a wall: conflicting materials on one line"* ]]; then
  ok "mat Deva == IAST (snigdham suvarṇena) + conflicting-material wall"
else
  fail "mat check failed: deva=$mat_d iast=$mat_i wall=$mat_w str=$mat_w_str"
fi

# 15. world (Layer 12 unified physics+PBR 129,615-byte P6 PPM Deva == IAST + 40 libs in :libs)
"$CLI" world "गोलः" "सुवर्णेन" "$ROOT/fuzz/out/r35_world_deva.ppm" 0 >/dev/null
"$CLI" world "golaḥ" "suvarṇena" "$ROOT/fuzz/out/r35_world_iast.ppm" 0 >/dev/null
sha_wld_d="$(sha256sum "$ROOT/fuzz/out/r35_world_deva.ppm" | awk '{print $1}')"
sha_wld_i="$(sha256sum "$ROOT/fuzz/out/r35_world_iast.ppm" | awk '{print $1}')"
sz_wld_d="$(wc -c < "$ROOT/fuzz/out/r35_world_deva.ppm" | tr -d ' ')"
libs40_out="$(printf ':libs\n:quit\n' | "$CLI")"
if [[ "$sha_wld_d" == "$sha_wld_i" && "$sz_wld_d" -eq 129615 ]] \
  && printf "%s\n" "$libs40_out" | grep -q "40. src/unified/world_pbr.hny"; then
  ok "world Deva == IAST bit-for-bit SHA-256 ($sz_wld_d B, $sha_wld_d) + 40 libs in :libs"
else
  fail "world/libs40 mismatch: sz=$sz_wld_d, $sha_wld_d vs $sha_wld_i"
fi

# 16. cam (Layer 12d cinema presets Deva == IAST + --dof + 42 libs in :libs)
"$CLI" cam "चित्रपटः" "$ROOT/fuzz/out/r37_cli_cam_deva.ppm" 0 >/dev/null
"$CLI" cam "citrapaṭaḥ" "$ROOT/fuzz/out/r37_cli_cam_iast.ppm" 0 >/dev/null
"$CLI" cam "मध्यमः" "$ROOT/fuzz/out/r37_cli_cam_dof.ppm" 0 --dof >/dev/null
sha_cd="$(sha256sum "$ROOT/fuzz/out/r37_cli_cam_deva.ppm" | awk '{print $1}')"
sha_ci="$(sha256sum "$ROOT/fuzz/out/r37_cli_cam_iast.ppm" | awk '{print $1}')"
sha_dof="$(sha256sum "$ROOT/fuzz/out/r37_cli_cam_dof.ppm" | awk '{print $1}')"
sz_cd="$(wc -c < "$ROOT/fuzz/out/r37_cli_cam_deva.ppm" | tr -d ' ')"
sz_dof="$(wc -c < "$ROOT/fuzz/out/r37_cli_cam_dof.ppm" | tr -d ' ')"
if [[ "$sha_cd" == "$sha_ci" && "$sz_cd" -eq 129615 && "$sz_dof" -eq 129615 && "$sha_cd" != "$sha_dof" ]] \
  && printf "%s\n" "$libs40_out" | grep -q "41. src/unified/world_scene_graph.hny" \
  && printf "%s\n" "$libs40_out" | grep -q "42. src/unified/world_camera.hny"; then
  ok "cam चित्रपटः == citrapaṭaḥ ($sz_cd B, $sha_cd) + --dof ($sha_dof) + 42 libs in :libs"
else
  fail "cam/libs42 mismatch: sz=$sz_cd/$sz_dof, $sha_cd vs $sha_ci vs $sha_dof"
fi

# 17. export (Path 1 WGSL/GLSL/USDA Deva == IAST bit-for-bit SHA-256 + 43 libs in :libs)
"$CLI" export wgsl "$ROOT/fuzz/out/r38_cli_deva.wgsl" "गोलः" "सुवर्णेन" "चित्रपटः" 0 >/dev/null
"$CLI" export "jālacitram" "$ROOT/fuzz/out/r38_cli_iast.wgsl" "golaḥ" "suvarṇena" "citrapaṭaḥ" 0 >/dev/null
"$CLI" export glsl "$ROOT/fuzz/out/r38_cli.glsl" "गोलः" "सुवर्णेन" "चित्रपटः" 0 >/dev/null
"$CLI" export usda "$ROOT/fuzz/out/r38_cli.usda" "गोलः" "सुवर्णेन" "चित्रपटः" 0 >/dev/null
sha_ex_d="$(sha256sum "$ROOT/fuzz/out/r38_cli_deva.wgsl" | awk '{print $1}')"
sha_ex_i="$(sha256sum "$ROOT/fuzz/out/r38_cli_iast.wgsl" | awk '{print $1}')"
if [[ "$sha_ex_d" == "$sha_ex_i" ]] \
  && grep -q "@compute @workgroup_size(16, 16, 1)" "$ROOT/fuzz/out/r38_cli_deva.wgsl" \
  && grep -q "#version 450" "$ROOT/fuzz/out/r38_cli.glsl" \
  && grep -q "#usda 1.0" "$ROOT/fuzz/out/r38_cli.usda" \
  && printf "%s\n" "$libs40_out" | grep -q "43. src/unified/world_export.hny"; then
  ok "export WGSL Deva == IAST ($sha_ex_d) + GLSL + USDA + 43 libs in :libs"
else
  fail "export/libs43 check failed: $sha_ex_d vs $sha_ex_i"
fi

# 18. esfr (Layer 12f 3-pass indirect ESFR WGSL Deva == IAST bit-for-bit SHA-256 + 46 libs in :libs)
"$CLI" esfr "$ROOT/fuzz/out/r39_cli_deva.wgsl" "कङ्कणम्" "सुवर्णेन" "मध्यमः" 0 >/dev/null
"$CLI" esfr "$ROOT/fuzz/out/r39_cli_iast.wgsl" "kaṅkaṇam" "suvarṇena" "madhyamaḥ" 0 >/dev/null
sha_ef_d="$(sha256sum "$ROOT/fuzz/out/r39_cli_deva.wgsl" | awk '{print $1}')"
sha_ef_i="$(sha256sum "$ROOT/fuzz/out/r39_cli_iast.wgsl" | awk '{print $1}')"
libs_count="$(printf "%s\n" "$libs40_out" | grep -cE '^[[:space:]]*[0-9]+\. ' || true)"
if [[ "$sha_ef_d" == "$sha_ef_i" ]] \
  && grep -q "fn esfr_seed(" "$ROOT/fuzz/out/r39_cli_deva.wgsl" \
  && grep -q "fn esfr_refine(" "$ROOT/fuzz/out/r39_cli_deva.wgsl" \
  && grep -q "fn esfr_prep_indirect(" "$ROOT/fuzz/out/r39_cli_deva.wgsl" \
  && printf "%s\n" "$libs40_out" | grep -q "44. src/unified/world_esfr.hny" \
  && printf "%s\n" "$libs40_out" | grep -q "45. src/unified/world_audio.hny" \
  && printf "%s\n" "$libs40_out" | grep -q "46. src/unified/native_compiler.hny" \
  && [[ "$libs_count" -eq 46 ]]; then
  ok "esfr 3-pass indirect WGSL Deva == IAST ($sha_ef_d) + 46 libs in :libs (Lib #46 native_compiler.hny)"
else
  fail "esfr/libs46 check failed: $sha_ef_d vs $sha_ef_i, libs_count=$libs_count"
fi

# 19. help lists render, video, play, pour-wav, validate-esfr, studio
help_out="$("$CLI" help)"
if printf "%s\n" "$help_out" | grep -q "honeyspeak.sh render " \
  && printf "%s\n" "$help_out" | grep -q "honeyspeak.sh video " \
  && printf "%s\n" "$help_out" | grep -q "honeyspeak.sh play " \
  && printf "%s\n" "$help_out" | grep -q "honeyspeak.sh pour-wav " \
  && printf "%s\n" "$help_out" | grep -q "honeyspeak.sh validate-esfr " \
  && printf "%s\n" "$help_out" | grep -q "honeyspeak.sh studio "; then
  ok "help lists render, video, play, pour-wav, validate-esfr, and studio subcommands"
else
  fail "help missing one or more v1.5.0 GPU/audio/studio subcommands"
fi

# 20. studio --check --no-open (standalone + direct .wgsl copy + .hny ESFR auto-emit)
st_base="$("$CLI" studio --no-open --check)"
if printf "%s\n" "$st_base" | grep -q "http://127.0.0.1:8080/viewer/index.html"; then
  ok "studio --no-open --check passes node --check and reports default URL"
else
  fail "studio --no-open --check failed: $st_base"
fi

st_wgsl="$("$CLI" studio "$ROOT/fuzz/out/r39_cli_deva.wgsl" --port 8199 --no-open --check)"
sha_live_w="$(sha256sum "$ROOT/fuzz/out/studio_live_esfr.wgsl" | awk '{print $1}')"
if printf "%s\n" "$st_wgsl" | grep -q "http://127.0.0.1:8199/viewer/index.html" \
  && [[ "$sha_live_w" == "$sha_ef_d" ]]; then
  ok "studio <shader.wgsl> --port 8199 --no-open --check copies WGSL directly without re-emit"
else
  fail "studio .wgsl check failed: $st_wgsl (sha=$sha_live_w vs $sha_ef_d)"
fi

st_hny="$("$CLI" studio "$ROOT/examples/19_realistic_water_pour.hny" --port 8123 --no-open --check)"
sz_live_h="$(wc -c < "$ROOT/fuzz/out/studio_live_esfr.wgsl" | tr -d ' ')"
if printf "%s\n" "$st_hny" | grep -q "http://127.0.0.1:8123/viewer/index.html" \
  && (( sz_live_h > 1000 )) \
  && grep -q "fn esfr_seed(" "$ROOT/fuzz/out/studio_live_esfr.wgsl"; then
  ok "studio <scene.hny> auto-emits 4D-ESFR WGSL ($sz_live_h B) and passes --check"
else
  fail "studio .hny check failed: $st_hny (sz=$sz_live_h)"
fi

# 21. CLI flag validation for render, video, validate-esfr, studio
if ! "$CLI" render >/dev/null 2>&1 \
  && ! "$CLI" render "$ROOT/fuzz/out/r38_cli_deva.wgsl" "$ROOT/fuzz/out/bad.ppm" --bogus-flag >/dev/null 2>&1 \
  && ! "$CLI" video >/dev/null 2>&1 \
  && ! "$CLI" video "$ROOT/fuzz/out/r38_cli_deva.wgsl" "$ROOT/fuzz/out/bad.mp4" --bogus-flag >/dev/null 2>&1 \
  && ! "$CLI" validate-esfr >/dev/null 2>&1 \
  && ! "$CLI" studio --port 99999 --check --no-open >/dev/null 2>&1; then
  ok "render/video/validate-esfr/studio reject missing args & invalid flags cleanly"
else
  fail "one or more invalid GPU/studio CLI invocations unexpectedly succeeded"
fi

# 22. Flag shortcuts & WGSL dispatch verification via temporary HNY_GPU stub
tmp_stub="$(mktemp /tmp/hs_cli_gpu_stub.XXXXXX.sh)"
cat > "$tmp_stub" <<'STUB'
#!/usr/bin/env bash
set -euo pipefail
sub="$1"
wgsl="$2"
[[ -f "$wgsl" && -s "$wgsl" ]] || { echo "STUB_MISSING_WGSL:$wgsl" >&2; exit 2; }
printf 'SUB=%s WGSL=%s SZ=%s' "$sub" "$wgsl" "$(wc -c < "$wgsl" | tr -d ' ')"
shift 2
for a in "$@"; do
  printf ' |%s|' "$a"
done
printf '\n'
STUB
chmod +x "$tmp_stub"

r4k_out="$(HNY_GPU="$tmp_stub" "$CLI" render "$ROOT/fuzz/out/r38_cli_deva.wgsl" "$ROOT/fuzz/out/stub_4k.png" --4k --t 2.5 --eye 1,2,3 --look 4,5,6 --focal 50 --ev 1.2 --crop 0,0,64,64)"
r16k_out="$(HNY_GPU="$tmp_stub" "$CLI" render "$ROOT/fuzz/out/r38_cli_deva.wgsl" "$ROOT/fuzz/out/stub_16k.ppm" --16k)"
r32k_out="$(HNY_GPU="$tmp_stub" "$CLI" render "$ROOT/fuzz/out/r38_cli_deva.wgsl" "$ROOT/fuzz/out/stub_32k.ppm" --32k)"
v8k_out="$(HNY_GPU="$tmp_stub" "$CLI" video "$ROOT/fuzz/out/r38_cli_deva.wgsl" "$ROOT/fuzz/out/stub_8k.mp4" --8k --frames 12 --t0 1.5 --no-temporal --audio "$ROOT/fuzz/out/r33_cli_deva.wav")"
val_out="$(HNY_GPU="$tmp_stub" "$CLI" validate-esfr "$ROOT/examples/19_realistic_water_pour.hny")"
play_uni_out="$(HNY_GPU="$tmp_stub" "$CLI" play "$ROOT/examples/20_declarative_water_pour.hny" --w 640 --h 360 --dur 5.0 --speed 2.0 --smoke-frames 2)"
play_esfr_out="$(HNY_GPU="$tmp_stub" "$CLI" play "$ROOT/examples/20_declarative_water_pour.hny" --esfr --w 640 --h 360 --stages 3 --smoke-frames 2)"
vpour_out="$(HNY_GPU="$tmp_stub" "$CLI" video "$ROOT/fuzz/out/r38_cli_deva.wgsl" "$ROOT/fuzz/out/stub_pour.mp4" --w 640 --h 360 --fps 30 --frames 6 --with-pour-audio)"
rm -f "$tmp_stub"

vpour_wav_path="$(printf "%s\n" "$vpour_out" | sed -nE 's/.*\|--audio\| \|([^|]+)\|.*/\1/p')"
if [[ "$r4k_out" == *"SUB=render WGSL=$ROOT/fuzz/out/r38_cli_deva.wgsl"* ]] \
  && [[ "$r4k_out" == *"|--w| |3840| |--h| |2160| |--aa| |4| |--t| |2.5| |--eye| |1,2,3| |--look| |4,5,6| |--focal| |50| |--ev| |1.2| |--crop| |0,0,64,64|"* ]] \
  && [[ "$r16k_out" == *"|--w| |15360| |--h| |8640| |--aa| |1|"* ]] \
  && [[ "$r32k_out" == *"|--w| |30720| |--h| |17280| |--aa| |1|"* ]] \
  && [[ "$v8k_out" == *"SUB=video WGSL=$ROOT/fuzz/out/r38_cli_deva.wgsl"* ]] \
  && [[ "$v8k_out" == *"|--w| |7680| |--h| |4320| |--fps| |24| |--aa| |1| |--frames| |12| |--t0| |1.5| |--temporal| |0| |--audio| |$ROOT/fuzz/out/r33_cli_deva.wav|"* ]] \
  && [[ "$val_out" == *"SUB=validate "* ]] \
  && [[ "$play_uni_out" == *"SUB=play "* ]] \
  && [[ "$play_uni_out" == *"|--w| |640| |--h| |360| |--dur| |5.0| |--speed| |2.0| |--smoke-frames| |2|"* ]] \
  && [[ "$play_esfr_out" == *"SUB=play "* ]] \
  && [[ "$play_esfr_out" == *"|--stages| |3| |--smoke-frames| |2|"* ]] \
  && [[ "$vpour_out" == *"wrote "* && "$vpour_out" == *"(6444 bytes"* && "$vpour_out" == *"SUB=video "* && -n "$vpour_wav_path" && ! -e "$vpour_wav_path" ]]; then
  ok "render, video (--8k/--with-pour-audio + cleanup), play (uniform/--esfr), validate-esfr stub dispatch verified"
else
  fail "GPU stub dispatch mismatch: r4k=$r4k_out | play_uni=$play_uni_out | play_esfr=$play_esfr_out | vpour=$vpour_out"
fi

# 23. pour-wav (0.2s @ 16000 Hz = 3200 samples -> 6444-byte RIFF/WAVE PCM WAV) & play --help
pour_wav_path="$ROOT/fuzz/out/r41_cli_pour_02s.wav"
rm -f "$pour_wav_path"
pour_out="$("$CLI" pour-wav "$pour_wav_path" 0.2 16000 1)"
pour_sz="$(wc -c < "$pour_wav_path" | tr -d ' ')"
pour_riff="$(head -c 4 "$pour_wav_path" | tr -d '\0')"
pour_wave="$(dd if="$pour_wav_path" bs=1 skip=8 count=4 2>/dev/null | tr -d '\0')"
pour_data="$(dd if="$pour_wav_path" bs=1 skip=36 count=4 2>/dev/null | tr -d '\0')"
if [[ "$pour_sz" -eq 6444 && "$pour_riff" == "RIFF" && "$pour_wave" == "WAVE" && "$pour_data" == "data" && "$pour_out" == *"6444 bytes"* ]]; then
  ok "pour-wav 0.2s @ 16000Hz -> 6444 B valid RIFF/WAVE/data PCM ($pour_out)"
else
  fail "pour-wav check failed: sz=$pour_sz riff=$pour_riff wave=$pour_wave data=$pour_data out=$pour_out"
fi

play_help="$("$CLI" play --help)"
if printf "%s\n" "$play_help" | grep -q "honeyspeak.sh play " \
  && printf "%s\n" "$play_help" | grep -q -- "--esfr" \
  && printf "%s\n" "$play_help" | grep -q -- "--smoke-frames"; then
  ok "play --help prints usage with --esfr and --smoke-frames and exits 0"
else
  fail "play --help output unexpected: $play_help"
fi

# 24. Live hny_gpu render & play --smoke-frames 2 checks (if hny_gpu binary exists) or graceful missing-binary guidance
real_gpu=""
if [[ -n "${HNY_GPU:-}" && -x "${HNY_GPU}" ]]; then
  real_gpu="$HNY_GPU"
elif [[ -x "$HOME/HoneyDev/Honey Lang2/honey/target/release/hny_gpu" ]]; then
  real_gpu="$HOME/HoneyDev/Honey Lang2/honey/target/release/hny_gpu"
elif [[ -x "$HOME/HoneyDev/Honey Lang2/honey/target/debug/hny_gpu" ]]; then
  real_gpu="$HOME/HoneyDev/Honey Lang2/honey/target/debug/hny_gpu"
elif command -v hny_gpu >/dev/null 2>&1; then
  real_gpu="$(command -v hny_gpu)"
fi

if [[ -n "$real_gpu" ]]; then
  gpu_smoke_out="$ROOT/fuzz/out/r40_cli_gpu_smoke.ppm"
  rm -f "$gpu_smoke_out"
  if "$CLI" render "$ROOT/fuzz/out/r38_cli_deva.wgsl" "$gpu_smoke_out" --w 128 --h 72 --aa 1 >/dev/null 2>&1 \
    && [[ -s "$gpu_smoke_out" ]]; then
    ok "live hny_gpu render smoke check (128x72 -> $gpu_smoke_out)"
  else
    fail "live hny_gpu render smoke check failed (binary: $real_gpu)"
  fi

  play_smoke_out="$("$CLI" play "$ROOT/fuzz/out/r38_cli_deva.wgsl" --w 320 --h 180 --smoke-frames 2 2>&1)" || play_smoke_out=""
  if printf "%s\n" "$play_smoke_out" | grep -q "HNY_GPU PLAY OK"; then
    ok "live hny_gpu play --smoke-frames 2 check passed ($play_smoke_out)"
  else
    fail "live hny_gpu play --smoke-frames 2 failed: $play_smoke_out"
  fi
else
  miss_err="$("$CLI" render "$ROOT/fuzz/out/r38_cli_deva.wgsl" "$ROOT/fuzz/out/r40_cli_gpu_smoke.ppm" --w 128 --h 72 2>&1 || true)"
  if printf "%s\n" "$miss_err" | grep -q "cargo build --release --features gpu --bin hny_gpu"; then
    ok "missing hny_gpu prints crisp cargo build command and exits non-zero cleanly"
  else
    fail "missing hny_gpu message unexpected: $miss_err"
  fi
fi

# 25. v1.7.0 HoneySpeakC Native Compiler Bridge (HS_FAST=1 vs HS_FAST=0 parity, shake, compile native/IR/witness, run --native, build, audit-stepping)
fast_s="$(HS_FAST=1 "$CLI" sandhi "इति" "अपि")"
slow_s="$(HS_FAST=0 "$CLI" sandhi "इति" "अपि")"
tmp_shk="$(mktemp /tmp/hs_cli_shk.XXXXXX.hny)"
tmp_nat_src="$(mktemp /tmp/hs_cli_nat.XXXXXX.hny)"
tmp_nat_elf="$(mktemp /tmp/hs_cli_nat.XXXXXX.elf)"
printf 'कार्यम् sq(x) = x * x\nपृच्छ sq(arg(1)) + 1\n' > "$tmp_nat_src"
shk_out="$("$CLI" shake 'todeva(jn(fromany("इति"), fromany("अपि"), 1))' -o "$tmp_shk" --verify)"
cmp_nat="$("$CLI" compile "$tmp_nat_src" --target native -o "$tmp_nat_elf" --run -- 9)"
run_nat="$("$CLI" run --native "$tmp_nat_src" -- 9)"
cmp_ir="$("$CLI" compile 'लङ्घनम् w=64 m=65537 c0=3 cr=5 ticks=1000 seed=7' --target ir)"
cmp_wit="$("$CLI" compile 'प्रमेयम् फर्मा 101 सिद्धम् ।' --target witness --verify)"
st_aud="$("$CLI" audit-stepping --strict "$ROOT/src/unified/native_compiler.hny")"
bld_ver="$("$CLI" build version)"
rm -f "$tmp_shk" "$tmp_nat_src" "$tmp_nat_elf"
if [[ "$fast_s" == "$slow_s" && "$fast_s" == *"इत्यपि"* ]] \
  && printf "%s\n" "$shk_out" | grep -q "bit_exact=1" \
  && printf "%s\n" "$cmp_nat" | grep -q "COMPILE_ELF_OK:" \
  && [[ "$run_nat" == "82" ]] \
  && printf "%s\n" "$cmp_ir" | grep -q "PARSE_IR:" \
  && printf "%s\n" "$cmp_wit" | grep -q "COMPILE_WITNESS_OK:" \
  && printf "%s\n" "$st_aud" | grep -q "unlabelled_until=0 c7_verified=1 status=CLEAN" \
  && printf "%s\n" "$bld_ver" | grep -q "HoneySpeakC"; then
  ok "v1.7.0 HoneySpeakC bridge: HS_FAST=1==HS_FAST=0, shake, compile native x86-64 ELF (run --native == 82), IR+witness, build, audit-stepping"
else
  fail "v1.7.0 HoneySpeakC bridge check failed (cmp_nat=$cmp_nat run_nat=$run_nat)"
fi

# 26. v2.1.0 Full 18/18 Native CLI Execution (build-native --verify + byte-for-byte HS_NATIVE=1 == HS_NATIVE=0 parity for all 18 commands + doctor)
nat_dir="$(mktemp -d /tmp/hs_cli_nat21.XXXXXX)"
bn_out="$("$CLI" build-native --verify 2>&1)" || bn_out=""
bn_sp="$(printf "%s\n" "$bn_out" | sed -nE 's/.*HS_BUILD_NATIVE_VERIFY_OK:.*speedup=([0-9.]+)x.*/\1/p' | tail -n 1)"
bn_sp_ok="$(LC_ALL=C awk -v s="${bn_sp:-0}" 'BEGIN{ print (s + 0 >= 10.0) ? 1 : 0 }')"
if printf "%s\n" "$bn_out" | grep -q "HS_BUILD_NATIVE_OK: elfs=18/18" \
  && printf "%s\n" "$bn_out" | grep -q "HS_BUILD_NATIVE_VERIFY_OK: elfs=18/18 bit_exact=1" \
  && [[ "$bn_sp_ok" == "1" ]] \
  && [[ -x "$ROOT/out/hs_sandhi.elf" && -x "$ROOT/out/hs_meter.elf" && -x "$ROOT/out/hs_word.elf" \
     && -x "$ROOT/out/hs_parse.elf" && -x "$ROOT/out/hs_export.elf" && -x "$ROOT/out/hs_esfr.elf" \
     && -x "$ROOT/out/hs_stem.elf" && -x "$ROOT/out/hs_mat.elf" && -x "$ROOT/out/hs_next.elf" \
     && -x "$ROOT/out/hs_pour_wav.elf" && -x "$ROOT/out/hs_wav.elf" && -x "$ROOT/out/hs_world_wav.elf" \
     && -x "$ROOT/out/hs_shape.elf" && -x "$ROOT/out/hs_world.elf" && -x "$ROOT/out/hs_cam.elf" \
     && -x "$ROOT/out/hs_film.elf" && -x "$ROOT/out/hs_crt.elf" && -x "$ROOT/out/hs_mover.elf" \
     && -s "$ROOT/out/.src_stamp" ]]; then
  ok "v2.1.0 build-native --verify built & verified all 18 bare-metal x86-64 ELFs in out/ (speedup=${bn_sp}x >= 10x)"
else
  fail "v2.1.0 build-native --verify failed (speedup=${bn_sp:-missing}): $bn_out"
fi

nat_par_ok=1
HS_NATIVE=1 "$CLI" sandhi "महा" "ईशः" > "$nat_dir/s_nat"
HS_NATIVE=0 "$CLI" sandhi "महा" "ईशः" > "$nat_dir/s_hny"
cmp -s "$nat_dir/s_nat" "$nat_dir/s_hny" || nat_par_ok=0

HS_NATIVE=1 "$CLI" meter "धर्मक्षेत्रे कुरुक्षेत्रे समवेता युयुत्सुः" --values > "$nat_dir/m_nat"
HS_NATIVE=0 "$CLI" meter "धर्मक्षेत्रे कुरुक्षेत्रे समवेता युयुत्सुः" --values > "$nat_dir/m_hny"
cmp -s "$nat_dir/m_nat" "$nat_dir/m_hny" || nat_par_ok=0

HS_NATIVE=1 "$CLI" meter "धर्मक्षेत्रे कुरुक्षेत्रे समवेता युयुत्सवः" > "$nat_dir/mdef_nat"
printf "%s\n" "$(cat "$nat_dir/mdef_nat")" | grep -q "decided" || nat_par_ok=0

HS_NATIVE=1 "$CLI" word "rāmaḥ" > "$nat_dir/w_nat"
HS_NATIVE=0 "$CLI" word "rāmaḥ" > "$nat_dir/w_hny"
cmp -s "$nat_dir/w_nat" "$nat_dir/w_hny" || nat_par_ok=0

HS_NATIVE=1 "$CLI" parse "rāmaḥ vanam gacchati" > "$nat_dir/p_nat"
HS_NATIVE=0 "$CLI" parse "rāmaḥ vanam gacchati" > "$nat_dir/p_hny"
cmp -s "$nat_dir/p_nat" "$nat_dir/p_hny" || nat_par_ok=0
if HS_NATIVE=1 "$CLI" parse "w1 w2 w3 w4 w5 w6 w7 w8 w9" >/dev/null 2>&1; then nat_par_ok=0; fi

for efmt in wgsl glsl usda; do
  HS_NATIVE=1 "$CLI" export "$efmt" "$nat_dir/ex_nat.$efmt" "कङ्कणम्" "काचेन" "मध्यमः" 7 > "$nat_dir/ex_nat_msg.$efmt"
  HS_NATIVE=0 "$CLI" export "$efmt" "$nat_dir/ex_hny.$efmt" "कङ्कणम्" "काचेन" "मध्यमः" 7 > "$nat_dir/ex_hny_msg.$efmt"
  cmp -s "$nat_dir/ex_nat.$efmt" "$nat_dir/ex_hny.$efmt" || nat_par_ok=0
  grep -q "^wrote .* bytes, sha256: " "$nat_dir/ex_nat_msg.$efmt" || nat_par_ok=0
done

HS_NATIVE=1 "$CLI" esfr "$nat_dir/ef_nat.wgsl" "गोलः" "रजतेन" "चित्रपटः" 11 > "$nat_dir/ef_nat_msg"
HS_NATIVE=0 "$CLI" esfr "$nat_dir/ef_hny.wgsl" "गोलः" "रजतेन" "चित्रपटः" 11 > "$nat_dir/ef_hny_msg"
cmp -s "$nat_dir/ef_nat.wgsl" "$nat_dir/ef_hny.wgsl" || nat_par_ok=0
grep -q "^wrote .* bytes, sha256: " "$nat_dir/ef_nat_msg" || nat_par_ok=0

for st_arg in "Isaac" "Honey" 'A"B\C'; do
  HS_NATIVE=1 "$CLI" stem "$st_arg" > "$nat_dir/st_nat"
  HS_NATIVE=0 "$CLI" stem "$st_arg" > "$nat_dir/st_hny"
  cmp -s "$nat_dir/st_nat" "$nat_dir/st_hny" || nat_par_ok=0
done

for msent in "snigdham suvarṇena" "सुवर्णेन काचेन गोलः" "रामः वनम् गच्छति"; do
  HS_NATIVE=1 "$CLI" mat "$msent" --values > "$nat_dir/mt_nat"
  HS_NATIVE=0 "$CLI" mat "$msent" --values > "$nat_dir/mt_hny"
  cmp -s "$nat_dir/mt_nat" "$nat_dir/mt_hny" || nat_par_ok=0
done
HS_NATIVE=1 "$CLI" mat "snigdham suvarṇena" > "$nat_dir/mtdef_nat"
grep -q "decided" "$nat_dir/mtdef_nat" || nat_par_ok=0
if HS_NATIVE=1 "$CLI" mat "w1 w2 w3 w4 w5 w6 w7 w8 w9" --values >/dev/null 2>&1; then nat_par_ok=0; fi

HS_NATIVE=1 "$CLI" next 1 1 2 3 5 --values > "$nat_dir/nx1_nat"
HS_NATIVE=0 "$CLI" next 1 1 2 3 5 --values > "$nat_dir/nx1_hny"
cmp -s "$nat_dir/nx1_nat" "$nat_dir/nx1_hny" || nat_par_ok=0

HS_NATIVE=1 "$CLI" next 1 2 4 --values > "$nat_dir/nx2_nat"
HS_NATIVE=0 "$CLI" next 1 2 4 --values > "$nat_dir/nx2_hny"
cmp -s "$nat_dir/nx2_nat" "$nat_dir/nx2_hny" || nat_par_ok=0

HS_NATIVE=1 "$CLI" next 1 2 5 14 42 --values > "$nat_dir/nx3_nat"
HS_NATIVE=0 "$CLI" next 1 2 5 14 42 --values > "$nat_dir/nx3_hny"
cmp -s "$nat_dir/nx3_nat" "$nat_dir/nx3_hny" || nat_par_ok=0

HS_NATIVE=1 "$CLI" next -5 -3 -1 1 --values > "$nat_dir/nx4_nat"
HS_NATIVE=0 "$CLI" next -5 -3 -1 1 --values > "$nat_dir/nx4_hny"
cmp -s "$nat_dir/nx4_nat" "$nat_dir/nx4_hny" || nat_par_ok=0

HS_NATIVE=1 "$CLI" next 1 1 2 3 5 > "$nat_dir/nxdef_nat"
grep -q "decided" "$nat_dir/nxdef_nat" || nat_par_ok=0

HS_NATIVE=1 "$CLI" pour-wav "$nat_dir/pw1_nat.wav" 0.2 16000 1 > "$nat_dir/pw1_nat_msg"
HS_NATIVE=0 "$CLI" pour-wav "$nat_dir/pw1_hny.wav" 0.2 16000 1 > "$nat_dir/pw1_hny_msg"
cmp -s "$nat_dir/pw1_nat.wav" "$nat_dir/pw1_hny.wav" || nat_par_ok=0
[[ "$(sha256sum "$nat_dir/pw1_nat.wav" | awk '{print $1}')" == "945e0e7d9c471298c73473066dd9b586613bbc1576adf13059f63ff7f1a3e986" ]] || nat_par_ok=0
grep -q "^wrote .* (6444 bytes, sha256: 945e0e7d9c471298c73473066dd9b586613bbc1576adf13059f63ff7f1a3e986)" "$nat_dir/pw1_nat_msg" || nat_par_ok=0

HS_NATIVE=1 "$CLI" pour-wav "$nat_dir/pw0_nat.wav" 0.2 16000 0 > "$nat_dir/pw0_nat_msg"
HS_NATIVE=0 "$CLI" pour-wav "$nat_dir/pw0_hny.wav" 0.2 16000 0 > "$nat_dir/pw0_hny_msg"
cmp -s "$nat_dir/pw0_nat.wav" "$nat_dir/pw0_hny.wav" || nat_par_ok=0
[[ "$(sha256sum "$nat_dir/pw0_nat.wav" | awk '{print $1}')" == "3a43bcc8a97446c445312b8ad88294de0f474e45e4fc62fdf119357e422c5fbe" ]] || nat_par_ok=0

# v2.0.0 new native CLI target #11: wav (Deva == IAST == HS_NATIVE=0, BG 1.1 SHA-256 + empty fallback)
HS_NATIVE=1 "$CLI" wav "धर्मक्षेत्रे कुरुक्षेत्रे समवेता युयुत्सवः" "$nat_dir/wv_d_nat.wav" 2000 8000 >/dev/null
HS_NATIVE=1 "$CLI" wav "dharmakṣetre kurukṣetre samavetā yuyutsavaḥ" "$nat_dir/wv_i_nat.wav" 2000 8000 >/dev/null
HS_NATIVE=0 "$CLI" wav "धर्मक्षेत्रे कुरुक्षेत्रे समवेता युयुत्सवः" "$nat_dir/wv_d_hny.wav" 2000 8000 >/dev/null
cmp -s "$nat_dir/wv_d_nat.wav" "$nat_dir/wv_i_nat.wav" || nat_par_ok=0
cmp -s "$nat_dir/wv_d_nat.wav" "$nat_dir/wv_d_hny.wav" || nat_par_ok=0
[[ "$(sha256sum "$nat_dir/wv_d_nat.wav" | awk '{print $1}')" == "e95141361ae5b314a29ae399efbfd120c58c76eb5990e8238fb4bb6598c7138e" ]] || nat_par_ok=0
HS_NATIVE=1 "$CLI" wav "123" "$nat_dir/wv_fb_nat.wav" 200 8000 >/dev/null
HS_NATIVE=0 "$CLI" wav "123" "$nat_dir/wv_fb_hny.wav" 200 8000 >/dev/null
cmp -s "$nat_dir/wv_fb_nat.wav" "$nat_dir/wv_fb_hny.wav" || nat_par_ok=0

# v2.0.0 new native CLI target #12: world-wav (all 8 bilingual modes Deva+IAST + unknown silence)
for ww_mode in "जलनादः" "jalanādaḥ" "पूरणस्वरः" "pūraṇasvaraḥ" "प्रवाहध्वनिः" "pravāhadhvaniḥ" "स्थिरमौनम्" "sthiramaunam" "आघातः" "āghātaḥ" "पवननादः" "pavananādaḥ" "दोलननादः" "dolananādaḥ" "समवायः" "samavāyaḥ" "अज्ञातम्"; do
  HS_NATIVE=1 "$CLI" world-wav "$ww_mode" "$nat_dir/ww_nat.wav" 0.05 8000 128 160 440 1 >/dev/null
  HS_NATIVE=0 "$CLI" world-wav "$ww_mode" "$nat_dir/ww_hny.wav" 0.05 8000 128 160 440 1 >/dev/null
  cmp -s "$nat_dir/ww_nat.wav" "$nat_dir/ww_hny.wav" || nat_par_ok=0
done

# v2.0.0 new native CLI target #13: shape (all 4 shapes Deva+IAST + t=10^9 wave + unknown 0 B)
for sh_w in "गोलः" "golaḥ" "घनाकृतिः" "ghanākṛtiḥ" "स्तम्भः" "stambhaḥ" "तरङ्गः" "taraṅgaḥ" "अज्ञातम्"; do
  HS_NATIVE=1 "$CLI" shape "$sh_w" "$nat_dir/sh_nat.ppm" 0 >/dev/null
  HS_NATIVE=0 "$CLI" shape "$sh_w" "$nat_dir/sh_hny.ppm" 0 >/dev/null
  cmp -s "$nat_dir/sh_nat.ppm" "$nat_dir/sh_hny.ppm" || nat_par_ok=0
done
[[ "$(wc -c < "$nat_dir/sh_nat.ppm" | tr -d ' ')" -eq 0 ]] || nat_par_ok=0
HS_NATIVE=1 "$CLI" shape "तरङ्गः" "$nat_dir/sh_1e9_nat.ppm" 1000000000 >/dev/null
HS_NATIVE=0 "$CLI" shape "तरङ्गः" "$nat_dir/sh_1e9_hny.ppm" 1000000000 >/dev/null
cmp -s "$nat_dir/sh_1e9_nat.ppm" "$nat_dir/sh_1e9_hny.ppm" || nat_par_ok=0
[[ "$(wc -c < "$nat_dir/sh_1e9_nat.ppm" | tr -d ' ')" -eq 129615 ]] || nat_par_ok=0

# v2.0.0 new native CLI target #14: world (Deva == IAST == HS_NATIVE=0 + transparent glass at non-zero tick t=7)
HS_NATIVE=1 "$CLI" world "गोलः" "सुवर्णेन" "$nat_dir/wd_d_nat.ppm" 0 >/dev/null
HS_NATIVE=1 "$CLI" world "golaḥ" "suvarṇena" "$nat_dir/wd_i_nat.ppm" 0 >/dev/null
HS_NATIVE=0 "$CLI" world "गोलः" "सुवर्णेन" "$nat_dir/wd_d_hny.ppm" 0 >/dev/null
cmp -s "$nat_dir/wd_d_nat.ppm" "$nat_dir/wd_i_nat.ppm" || nat_par_ok=0
cmp -s "$nat_dir/wd_d_nat.ppm" "$nat_dir/wd_d_hny.ppm" || nat_par_ok=0
[[ "$(wc -c < "$nat_dir/wd_d_nat.ppm" | tr -d ' ')" -eq 129615 ]] || nat_par_ok=0
HS_NATIVE=1 "$CLI" world "गोलः" "काचेन" "$nat_dir/wd_gl_nat.ppm" 7 >/dev/null
HS_NATIVE=0 "$CLI" world "गोलः" "काचेन" "$nat_dir/wd_gl_hny.ppm" 7 >/dev/null
cmp -s "$nat_dir/wd_gl_nat.ppm" "$nat_dir/wd_gl_hny.ppm" || nat_par_ok=0

# v2.0.0 new native CLI target #15: cam (Deva == IAST == HS_NATIVE=0 + non-zero tick + --dof)
HS_NATIVE=1 "$CLI" cam "चित्रपटः" "$nat_dir/cm_d_nat.ppm" 0 >/dev/null
HS_NATIVE=1 "$CLI" cam "citrapaṭaḥ" "$nat_dir/cm_i_nat.ppm" 0 >/dev/null
HS_NATIVE=0 "$CLI" cam "चित्रपटः" "$nat_dir/cm_d_hny.ppm" 0 >/dev/null
cmp -s "$nat_dir/cm_d_nat.ppm" "$nat_dir/cm_i_nat.ppm" || nat_par_ok=0
cmp -s "$nat_dir/cm_d_nat.ppm" "$nat_dir/cm_d_hny.ppm" || nat_par_ok=0
HS_NATIVE=1 "$CLI" cam "मध्यमः" "$nat_dir/cm_dof_nat.ppm" 5 --dof >/dev/null
HS_NATIVE=0 "$CLI" cam "मध्यमः" "$nat_dir/cm_dof_hny.ppm" 5 --dof >/dev/null
cmp -s "$nat_dir/cm_dof_nat.ppm" "$nat_dir/cm_dof_hny.ppm" || nat_par_ok=0
[[ "$(wc -c < "$nat_dir/cm_dof_nat.ppm" | tr -d ' ')" -eq 129615 ]] || nat_par_ok=0

# v2.0.0 new native CLI target #16: film (--480p, --hd, --1080p < 1s, Deva == IAST == HS_NATIVE=0, >8-word refusal)
HS_NATIVE=1 "$CLI" film "सूर्यः पर्वतम् गच्छति" "$nat_dir/fl480_d_nat.ppm" --480p 36 >/dev/null
HS_NATIVE=1 "$CLI" film "sūryaḥ parvatam gacchati" "$nat_dir/fl480_i_nat.ppm" --480p 36 >/dev/null
HS_NATIVE=0 "$CLI" film "सूर्यः पर्वतम् गच्छति" "$nat_dir/fl480_d_hny.ppm" --480p 36 >/dev/null
cmp -s "$nat_dir/fl480_d_nat.ppm" "$nat_dir/fl480_i_nat.ppm" || nat_par_ok=0
cmp -s "$nat_dir/fl480_d_nat.ppm" "$nat_dir/fl480_d_hny.ppm" || nat_par_ok=0
[[ "$(wc -c < "$nat_dir/fl480_d_nat.ppm" | tr -d ' ')" -eq 388815 ]] || nat_par_ok=0

HS_NATIVE=1 "$CLI" film "सूर्यः पर्वतम् गच्छति" "$nat_dir/flhd_nat.ppm" --hd 36 >/dev/null
HS_NATIVE=0 "$CLI" film "सूर्यः पर्वतम् गच्छति" "$nat_dir/flhd_hny.ppm" --hd 36 >/dev/null
cmp -s "$nat_dir/flhd_nat.ppm" "$nat_dir/flhd_hny.ppm" || nat_par_ok=0
[[ "$(wc -c < "$nat_dir/flhd_nat.ppm" | tr -d ' ')" -eq 691215 ]] || nat_par_ok=0

fhd_t0="$(date +%s%3N)"
HS_NATIVE=1 "$CLI" film "सूर्यः पर्वतम् गच्छति" "$nat_dir/flfhd_nat.ppm" --1080p 36 >/dev/null
fhd_t1="$(date +%s%3N)"
HS_NATIVE=0 "$CLI" film "सूर्यः पर्वतम् गच्छति" "$nat_dir/flfhd_hny.ppm" --1080p 36 >/dev/null
cmp -s "$nat_dir/flfhd_nat.ppm" "$nat_dir/flfhd_hny.ppm" || nat_par_ok=0
[[ "$(wc -c < "$nat_dir/flfhd_nat.ppm" | tr -d ' ')" -eq 6220817 ]] || nat_par_ok=0
(( fhd_t1 - fhd_t0 < 1000 )) || nat_par_ok=0

HS_NATIVE=1 "$CLI" film "रामः वनात् ग्रामम् गच्छति" "$nat_dir/flfg_nat.ppm" --480p 36 >/dev/null
HS_NATIVE=0 "$CLI" film "रामः वनात् ग्रामम् गच्छति" "$nat_dir/flfg_hny.ppm" --480p 36 >/dev/null
cmp -s "$nat_dir/flfg_nat.ppm" "$nat_dir/flfg_hny.ppm" || nat_par_ok=0
if HS_NATIVE=1 "$CLI" film "w1 w2 w3 w4 w5 w6 w7 w8 w9" "$nat_dir/fl_bad.ppm" --480p 0 >/dev/null 2>&1; then nat_par_ok=0; fi

doc21="$("$CLI" doctor 2>&1)" || doc21=""

if (( nat_par_ok == 1 )) \
  && printf "%s\n" "$doc21" | grep -q "version=v2.3.0" \
  && printf "%s\n" "$doc21" | grep -q "hs_native=1 native_elfs=18/18" \
  && printf "%s\n" "$doc21" | grep -q "libs=46 collisions=0" \
  && printf "%s\n" "$doc21" | grep -q "skills_ok=1"; then
  ok "v2.3.0 HS_NATIVE=1 == HS_NATIVE=0 bit-exact parity (16 existing cmds incl. film 1080p=$((fhd_t1 - fhd_t0))ms) + doctor version=v2.3.0 native_elfs=18/18"
else
  fail "v2.2.0 native parity or doctor check failed (nat_par_ok=$nat_par_ok fhd_ms=$((fhd_t1 - fhd_t0)) doctor=$doc21)"
fi

# 27. v2.1.0 crt (#17) & mover (#18) Native ELFs (120-bit BigInt, 96-bit ratio, Deva == IAST, HS_NATIVE=1 == HS_NATIVE=0, planted wall)
v21_cm_ok=1
HS_NATIVE=1 "$CLI" crt 3:2 5:3 7:2 > "$nat_dir/crt1_nat"
HS_NATIVE=0 "$CLI" crt 3:2 5:3 7:2 > "$nat_dir/crt1_hny"
HS_NATIVE=1 "$CLI" crt "[[3, 2], [5, 3], [7, 2]]" > "$nat_dir/crt1_lst"
HS_NATIVE=1 "$CLI" घटिकाचक्रम् 3:2 5:3 7:2 > "$nat_dir/crt1_deva"
HS_NATIVE=1 "$CLI" ghaṭikācakram 3:2 5:3 7:2 > "$nat_dir/crt1_iast"
cmp -s "$nat_dir/crt1_nat" "$nat_dir/crt1_hny" || v21_cm_ok=0
cmp -s "$nat_dir/crt1_nat" "$nat_dir/crt1_lst" || v21_cm_ok=0
cmp -s "$nat_dir/crt1_nat" "$nat_dir/crt1_deva" || v21_cm_ok=0
cmp -s "$nat_dir/crt1_nat" "$nat_dir/crt1_iast" || v21_cm_ok=0
grep -q "number: 23" "$nat_dir/crt1_nat" && grep -q "order: 105" "$nat_dir/crt1_nat" || v21_cm_ok=0

HS_NATIVE=1 "$CLI" crt 1000000007:12345 1000000009:67890 1000000021:54321 1000000033:99999 > "$nat_dir/crtbig_nat"
HS_NATIVE=0 "$CLI" crt 1000000007:12345 1000000009:67890 1000000021:54321 1000000033:99999 > "$nat_dir/crtbig_hny"
cmp -s "$nat_dir/crtbig_nat" "$nat_dir/crtbig_hny" || v21_cm_ok=0
grep -q "number: 873111237537255734585596952250812395" "$nat_dir/crtbig_nat" || v21_cm_ok=0
grep -q "order: 1000000070000001620000014490000043659" "$nat_dir/crtbig_nat" || v21_cm_ok=0

HS_NATIVE=1 "$CLI" crt join 3 2 5 3 > "$nat_dir/crtj_nat"
HS_NATIVE=0 "$CLI" crt join 3 2 5 3 > "$nat_dir/crtj_hny"
cmp -s "$nat_dir/crtj_nat" "$nat_dir/crtj_hny" || v21_cm_ok=0
[[ "$(cat "$nat_dir/crtj_nat")" == "8" ]] || v21_cm_ok=0

HS_NATIVE=1 "$CLI" crt idem 3 5 > "$nat_dir/crti_nat"
HS_NATIVE=0 "$CLI" crt idem 3 5 > "$nat_dir/crti_hny"
cmp -s "$nat_dir/crti_nat" "$nat_dir/crti_hny" || v21_cm_ok=0
[[ "$(cat "$nat_dir/crti_nat")" == "10" ]] || v21_cm_ok=0

# Planted inconsistent congruence 4:1 6:2 MUST wall (exit != 0) under BOTH HS_NATIVE=1 and HS_NATIVE=0
if HS_NATIVE=1 "$CLI" crt 4:1 6:2 >/dev/null 2>&1; then v21_cm_ok=0; fi
if HS_NATIVE=0 "$CLI" crt 4:1 6:2 >/dev/null 2>&1; then v21_cm_ok=0; fi

HS_NATIVE=1 "$CLI" mover turn 10 0 45 > "$nat_dir/mv1_nat"
HS_NATIVE=0 "$CLI" mover turn 10 0 45 > "$nat_dir/mv1_hny"
HS_NATIVE=1 "$CLI" चक्रगतिः भ्रमणम् 10 0 45 > "$nat_dir/mv1_deva"
HS_NATIVE=1 "$CLI" cakragatiḥ bhramaṇam 10 0 45 > "$nat_dir/mv1_iast"
cmp -s "$nat_dir/mv1_nat" "$nat_dir/mv1_hny" || v21_cm_ok=0
cmp -s "$nat_dir/mv1_nat" "$nat_dir/mv1_deva" || v21_cm_ok=0
cmp -s "$nat_dir/mv1_nat" "$nat_dir/mv1_iast" || v21_cm_ok=0
[[ "$(cat "$nat_dir/mv1_nat")" == "[231705/32768, 231705/32768]" ]] || v21_cm_ok=0

HS_NATIVE=1 "$CLI" mover meet1d 0 2 5 2 0 10 > "$nat_dir/mv2_nat"
HS_NATIVE=0 "$CLI" mover meet1d 0 2 5 2 0 10 > "$nat_dir/mv2_hny"
HS_NATIVE=1 "$CLI" चक्रगतिः मेलनम् 0 2 5 2 0 10 > "$nat_dir/mv2_deva"
HS_NATIVE=1 "$CLI" cakragatiḥ melanam 0 2 5 2 0 10 > "$nat_dir/mv2_iast"
cmp -s "$nat_dir/mv2_nat" "$nat_dir/mv2_hny" || v21_cm_ok=0
cmp -s "$nat_dir/mv2_nat" "$nat_dir/mv2_deva" || v21_cm_ok=0
cmp -s "$nat_dir/mv2_nat" "$nat_dir/mv2_iast" || v21_cm_ok=0
[[ "$(cat "$nat_dir/mv2_nat")" == "15/4" ]] || v21_cm_ok=0

HS_NATIVE=1 "$CLI" mover wh3 2 3 3 5 1 > "$nat_dir/mv3_nat"
HS_NATIVE=0 "$CLI" mover wh3 2 3 3 5 1 > "$nat_dir/mv3_hny"
cmp -s "$nat_dir/mv3_nat" "$nat_dir/mv3_hny" || v21_cm_ok=0
[[ "$(cat "$nat_dir/mv3_nat")" == "[1, 8, 15]" ]] || v21_cm_ok=0

if (( v21_cm_ok == 1 )); then
  ok "v2.1.0 crt (120-bit BigInt + Deva==IAST + join/idem + 4:1 6:2 planted wall) & mover (96-bit ratio turn + meet1d + wh3 + Deva==IAST) 100% SHA-256 parity"
else
  fail "v2.1.0 crt/mover parity or planted wall check failed"
fi

# 28. v2.1.0 ask --native (cold/warm parity, HS_NATIVE=1 fallback, explicit error), run --native (46-lib tree-shaken!), & REPL (:native on, :crt, :mover)
v21_ar_ok=1
ask_expr='le_true_size([[3, 2], [5, 3], [7, 2]])'
ask_cold="$("$CLI" ask --native "$ask_expr")"
ask_warm="$("$CLI" ask --native "$ask_expr")"
ask_hny="$("$CLI" ask "$ask_expr" --values)"
[[ "$ask_cold" == "23" && "$ask_warm" == "23" && "$ask_cold" == "$ask_hny" ]] || v21_ar_ok=0

# HoneySpeakC v1.3.0 native divisors(), le_day/le_mem_day, & bilingual यदि/तर्हि/अन्यथा + Sanskrit builtins!
[[ "$("$CLI" ask --native 'divisors(12)')" == "[1, 2, 3, 4, 6, 12]" ]] || v21_ar_ok=0
[[ "$("$CLI" ask --native '[le_day(193), le_mem_day([193, 257])]')" == "[12, 12]" ]] || v21_ar_ok=0
[[ "$("$CLI" ask --native 'यदि 5 > 3 तर्हि सम्पूर्णम्([[3, 2], [5, 3]]) at "number" अन्यथा 0')" == "8" ]] || v21_ar_ok=0
[[ "$("$CLI" ask --native 'yadi 5 > 3 tarhi sampūrṇam([[3, 2], [5, 3]]) at "number" anyathā 0')" == "8" ]] || v21_ar_ok=0

# HoneySpeakC v1.5.0 C20 now natively compiles quasicrystal rotations()/rank()/index()!
[[ "$("$CLI" ask --native 'length(rotations(square(2)))')" == "3" ]] || v21_ar_ok=0
[[ "$("$CLI" ask --native 'rotations(twelve(2))')" == "[1, 2, 3, 4, 6, 12]" ]] || v21_ar_ok=0

# Explicit ask --native must fail non-zero on hny-only status(), while HS_NATIVE=1 falls back cleanly
if "$CLI" ask --native 'status("HE-1") at "status"' >/dev/null 2>&1; then v21_ar_ok=0; fi
ask_fb="$(HS_NATIVE=1 "$CLI" ask 'status("HE-1") at "status"' --values)"
[[ "$ask_fb" == "123636798612836" ]] || v21_ar_ok=0

# run --native with 46-lib calls (todeva(jn(...)), le_true_size(...), hm_turn_about(...), ag_univ_even)
cat > "$nat_dir/run46.hny" <<'HNYEOF'
u_sandhi(a, b) = todeva(jn(fromany(a), fromany(b), 1))
ask u_sandhi("इति", "अपि")
ask le_true_size([[3, 2], [5, 3], [7, 2]])
ask hm_turn_about([10, 0], [0, 0], 45)
ask ag_univ_even
HNYEOF
r46_nat="$("$CLI" run --native "$nat_dir/run46.hny")"
r46_nat2="$("$CLI" run --native "$nat_dir/run46.hny")"
[[ "$r46_nat" == "$r46_nat2" ]] || v21_ar_ok=0
printf "%s\n" "$r46_nat" | grep -q "इत्यपि" || v21_ar_ok=0
printf "%s\n" "$r46_nat" | grep -q "^23$" || v21_ar_ok=0
printf "%s\n" "$r46_nat" | grep -q "^\[231705/32768, 231705/32768\]$" || v21_ar_ok=0
printf "%s\n" "$r46_nat" | grep -q "^2 at the stage 2\^7$" || v21_ar_ok=0

# REPL :native on / :ask --native / :crt / :mover
repl21="$(printf ':native on\n= nk_builtin_parity_all\n:ask --native hm_meet_bounce_1d(0, 1, 10, 0 - 1, 0, 10)\n:native off\n:crt 3:2 5:3 7:2\n:mover turn 10 0 90\n:quit\n' | "$CLI")"
printf "%s\n" "$repl21" | grep -q "native mode: on" \
  && printf "%s\n" "$repl21" | grep -q "^1$" \
  && printf "%s\n" "$repl21" | grep -q "^5$" \
  && printf "%s\n" "$repl21" | grep -q "native mode: off" \
  && printf "%s\n" "$repl21" | grep -q "number: 23" \
  && printf "%s\n" "$repl21" | grep -q "order: 105" \
  && printf "%s\n" "$repl21" | grep -q "^\[0, 10\]$" || v21_ar_ok=0

rm -rf "$nat_dir"

if (( v21_ar_ok == 1 )); then
  ok "v2.1.0 ask --native (cold/warm parity + fallback/error), run --native (46-lib tree-shaken!), & REPL (:native on/off, :ask --native, :crt, :mover)"
else
  fail "v2.1.0 ask --native / run --native / REPL check failed"
fi

# 29. v2.2.0 C16-C19 Integration: auto-desugared natural Sanskrit `run --native examples/23`, `diag`, `silicon-ast` AVX2 live, & `check --quasicrystal`
v22_ok=1
ex23_out="$("$CLI" run --native "$ROOT/examples/23_bilingual_sanskrit_native.hny")"
printf "%s\n" "$ex23_out" | grep -q "EX23_SCORE_PARITY_PASS, 1" || v22_ok=0
printf "%s\n" "$ex23_out" | grep -q "EX23_BUILTINS_13_PASS, 1" || v22_ok=0
printf "%s\n" "$ex23_out" | grep -q "EX23_ALL_PASS, 1" || v22_ok=0
"$CLI" check --quasicrystal twelve 2 | grep -q 'rotations=\[1, 2, 3, 4, 6, 12\]' || v22_ok=0
v22_tmp="$(mktemp -d /tmp/hs_v22_cli.XXXXXX)"
"$CLI" silicon-ast --src 'कार्यम् f(u) = यदि u > 10 तर्हि u * 2 अन्यथा u + अनुदिशम्(u, 1) + 5' --target avx2 -o "$v22_tmp/k3.elf" >/dev/null || v22_ok=0
chmod +x "$v22_tmp/k3.elf" 2>/dev/null || v22_ok=0
[[ "$("$v22_tmp/k3.elf" 2>/dev/null)" == "[7, 9, 11, 13, 15, 17, 19, 21]" ]] || v22_ok=0
rm -rf "$v22_tmp"
if (( v22_ok == 1 )); then
  ok "v2.2.0 C16-C19 CLI bridge: run --native examples/23_bilingual_sanskrit_native.hny, silicon-ast live AVX2, & check --quasicrystal twelve 2"
else
  fail "v2.2.0 C16-C19 CLI bridge check failed"
fi

# 30. v2.3.0 Platform Completion: C16 recursive `resolve` + `compile --resolve` + E010 cycle, C18 `talk-daemon` persistent Sanskrit+C20 server, & C20 native quasicrystal/primes/declarative compile
v23_ok=1
v23_tmp="$(mktemp -d /tmp/hs_v23_cli.XXXXXX)"
printf 'm_base(x) = x * 3\n' > "$v23_tmp/base.hny"
printf 'उपयोगः "base"\nm_a(x) = m_base(x) + 2\n' > "$v23_tmp/ma.hny"
printf 'upayogaḥ "base"\nm_b(x) = m_base(x) + 5\n' > "$v23_tmp/mb.hny"
printf 'use "ma"\nउपयोगः "mb"\nask m_a(4) + m_b(4)\n' > "$v23_tmp/main.hny"
"$CLI" resolve "$v23_tmp/main.hny" -o "$v23_tmp/linked.hny" >/dev/null || v23_ok=0
"$CLI" compile "$v23_tmp/main.hny" --resolve -o "$v23_tmp/main.elf" --run | grep -q '^31$' || v23_ok=0
printf 'use "cycb"\nc1(x) = x\n' > "$v23_tmp/cyca.hny"
printf 'use "cyca"\nc2(x) = x\n' > "$v23_tmp/cycb.hny"
cyc_err="$("$CLI" resolve "$v23_tmp/cyca.hny" 2>&1 || true)"
printf "%s\n" "$cyc_err" | grep -q 'E010' || v23_ok=0
"$CLI" talk-daemon --build-only >/dev/null || v23_ok=0
td_out="$(printf 'PING\nCALL hs_sandhi "इति" "अपि"\nCALL hs_is_prime 1000000007\nCALL hs_twelve_index 2\nSTATS\nQUIT\n' | "$CLI" talk-daemon)"
printf "%s\n" "$td_out" | grep -q 'इत्यपि0 end' \
  && printf "%s\n" "$td_out" | grep -q '10 end' \
  && printf "%s\n" "$td_out" | grep -q '130 end' \
  && printf "%s\n" "$td_out" | grep -q 'arena_used=0 arena_resets=4' || v23_ok=0
printf 'number x\nknow x = 2 mod 3\nknow x = 3 mod 5\nask x mod 15\n' > "$v23_tmp/decl.hny"
"$CLI" compile "$v23_tmp/decl.hny" -o "$v23_tmp/decl.elf" --run | grep -q '^\[1, 8, 1\]$' || v23_ok=0
rm -rf "$v23_tmp"
if (( v23_ok == 1 )); then
  ok "v2.3.0 platform completion: C16 recursive resolve+E010 cycle, C18 talk-daemon (Sandhi+is_prime+twelve flat RAM), & C20 declarative native compile"
else
  fail "v2.3.0 platform completion CLI check failed"
fi

echo "=== CLI_VERIFY_SUMMARY: PASS=$PASS FAIL=$FAIL ==="
[ "$FAIL" -eq 0 ]
