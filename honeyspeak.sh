#!/usr/bin/env bash
# HoneySpeak v1.9.0 Interactive CLI Wrapper, Native CLI Execution Engine & REPL
# Pure bash + stock Honey V1 (`~/bin/hny 1.0.0`) + HoneySpeakC (`honeyspeakc.sh`) + bare-metal x86-64 ELFs (`out/hs_*.elf`) + coreutils (+ Node.js for `studio` HTTP).
# Auto-uses pre-compiled bare-metal x86-64 ELFs (`HS_NATIVE=auto|1|0`, built via `build-native`) for 10x-136x faster sandhi/meter/word/parse/export/esfr/stem/mat/next/pour-wav,
# plus HoneySpeakC tree-shaking (`HS_FAST=1`, disable with `HS_FAST=0`) over a content-hashed 46-lib bundle for general expressions.
# Strictly read-only on /home/kingchipo/HoneyDev/; never modifies upstream repos.

set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
HNY="${HNY:-$HOME/bin/hny}"
HS_VERSION="$(tr -d '[:space:]' < "$ROOT/VERSION" 2>/dev/null || echo 'v1.9.0')"
HONEYSPEAKC_ROOT="${HONEYSPEAKC_ROOT:-/home/kingchipo/AGDEV/honeyspeakc}"
HS_FAST="${HS_FAST:-1}"
HS_NATIVE="${HS_NATIVE:-auto}"
HS_NATIVE_DIR="$ROOT/out"
HS_NATIVE_STAMP="$HS_NATIVE_DIR/.src_stamp"
HS_NATIVE_CMDS=(sandhi meter word parse export esfr stem mat next pour_wav)

LIBS_MANIFEST="$ROOT/libs.list"
if [[ ! -f "$LIBS_MANIFEST" ]]; then
  echo "error: missing library manifest $LIBS_MANIFEST" >&2
  exit 1
fi
LIBS45=()
while IFS= read -r _lib_line; do
  [[ -z "$_lib_line" || "$_lib_line" == \#* ]] && continue
  LIBS45+=("$ROOT/$_lib_line")
done < "$LIBS_MANIFEST"

find_honeyspeakc() {
  local p
  for p in \
    "${HONEYSPEAKC_CLI:-}" \
    "$HONEYSPEAKC_ROOT/honeyspeakc.sh" \
    "$HOME/bin/honeyspeakc"; do
    if [[ -n "$p" && -x "$p" ]]; then
      printf '%s\n' "$p"
      return 0
    fi
  done
  return 1
}

ensure_hs_bundle() {
  local cache_dir="/tmp/honeyspeak_cache_${UID}"
  mkdir -p "$cache_dir"
  local sig
  sig="$(sha256sum "$LIBS_MANIFEST" "${LIBS45[@]}" | sha256sum | awk '{print substr($1,1,12)}')"
  local bundle="$cache_dir/hs_${#LIBS45[@]}_${sig}.hny"
  if [[ ! -s "$bundle" ]]; then
    local tmp_b="${bundle}.tmp.$$"
    cat "${LIBS45[@]}" > "$tmp_b"
    mv -f "$tmp_b" "$bundle"
  fi
  printf '%s\n' "$bundle"
}

prepare_shaken_prog() {
  local user_file="$1" out_prog="$2"
  local hsc=""
  if [[ "$HS_FAST" != "0" ]] && hsc="$(find_honeyspeakc 2>/dev/null)"; then
    local bundle seed_expr tmp_libs
    bundle="$(ensure_hs_bundle)"
    seed_expr="$(LC_ALL=C awk '
      function strip_sc(s,    out, q) {
        out = ""
        while (match(s, /"|--/)) {
          if (substr(s, RSTART, 2) == "--") { out = out substr(s, 1, RSTART - 1); s = ""; break }
          out = out substr(s, 1, RSTART - 1) " "
          s = substr(s, RSTART + 1)
          q = index(s, "\"")
          if (q > 0) s = substr(s, q + 1); else { s = ""; break }
        }
        return out s
      }
      {
        c = strip_sc($0)
        gsub(/[^A-Za-z0-9_]+/, " ", c)
        n = split(c, a, " ")
        for (i = 1; i <= n; i++) {
          if (a[i] ~ /^[A-Za-z_]/ && !(a[i] in seen)) {
            seen[a[i]] = 1
            out = (out == "" ? a[i] : out ", " a[i])
          }
        }
      }
      END { print "[" out "]" }
    ' "$user_file")"
    tmp_libs="$(mktemp /tmp/honeyspeak_shaken.XXXXXX.hny)"
    if "$hsc" treeshake "$bundle" "$seed_expr" -o "$tmp_libs" >/dev/null 2>&1; then
      LC_ALL=C awk '!/^[ \t]*ask[ \t]+/' "$tmp_libs" > "$out_prog"
      printf '\n' >> "$out_prog"
      cat "$user_file" >> "$out_prog"
      rm -f "$tmp_libs"
      return 0
    fi
    rm -f "$tmp_libs"
  fi
  "$HNY" merge "${LIBS45[@]}" "$user_file" > "$out_prog"
}

# Encode an arbitrary UTF-8 string into a safe Honey V1 (`hny`) text expression.
# Honey V1 forbids `\` and raw `"`/`\n` inside `"..."` literals; encode them via text(34)/text(92)/text(10).
hny_quote() {
  local s="$1"
  local nl=$'\n'
  if [[ "$s" != *'"'* && "$s" != *'\'* && "$s" != *"$nl"* ]]; then
    printf '"%s"' "$s"
    return 0
  fi
  local out="text(["
  local first=1
  local buf=""
  local i len ch
  len=${#s}
  for ((i = 0; i < len; i++)); do
    ch="${s:i:1}"
    if [[ "$ch" == '"' || "$ch" == '\' || "$ch" == "$nl" ]]; then
      if [[ -n "$buf" ]]; then
        ((first)) || out+=", "
        out+="\"$buf\""
        first=0
        buf=""
      fi
      ((first)) || out+=", "
      if [[ "$ch" == '"' ]]; then
        out+="text(34)"
      elif [[ "$ch" == '\' ]]; then
        out+="text(92)"
      else
        out+="text(10)"
      fi
      first=0
    else
      buf+="$ch"
    fi
  done
  if [[ -n "$buf" ]]; then
    ((first)) || out+=", "
    out+="\"$buf\""
    first=0
  fi
  if ((first)); then
    printf '""'
  else
    printf '%s])' "$out"
  fi
}

# Split a whitespace-delimited Sanskrit sentence into HoneySpeak's 8-slot list W = [w0..w7].
# Refuses > 8 words with a clear error rather than silently truncating.
hny_words8() {
  local sent="$1"
  local -a words=()
  read -r -a words <<< "$sent"
  if (( ${#words[@]} == 0 )); then
    echo "error: empty sentence" >&2
    return 1
  fi
  if (( ${#words[@]} > 8 )); then
    echo "error: sentence has ${#words[@]} words (HoneySpeak line holds at most 8 slots W[0..7]; refusing silent truncation)" >&2
    return 1
  fi
  local out="["
  local i q
  for ((i = 0; i < 8; i++)); do
    (( i > 0 )) && out+=", "
    if (( i < ${#words[@]} )); then
      q="$(hny_quote "${words[$i]}")"
      out+="$q"
    else
      out+='""'
    fi
  done
  out+="]"
  printf '%s' "$out"
}

run_query_code() {
  local code="$1"
  shift
  local tmp prog
  tmp="$(mktemp /tmp/honeyspeak_q.XXXXXX.hny)"
  prog="$(mktemp /tmp/honeyspeak_p.XXXXXX.hny)"
  printf '%s\n' "$code" > "$tmp"
  local rc=0
  prepare_shaken_prog "$tmp" "$prog" && "$HNY" run "$prog" "$@" || rc=$?
  rm -f "$tmp" "$prog"
  return "$rc"
}

run_bytes_to_file() {
  local code="$1"
  local out_path="$2"
  local tmp prog
  tmp="$(mktemp /tmp/honeyspeak_b.XXXXXX.hny)"
  prog="$(mktemp /tmp/honeyspeak_bp.XXXXXX.hny)"
  printf '%s\n' "$code" > "$tmp"
  local rc=0
  prepare_shaken_prog "$tmp" "$prog" && "$HNY" run "$prog" --bytes > "$out_path" || rc=$?
  rm -f "$tmp" "$prog"
  if (( rc != 0 )); then
    rm -f "$out_path"
    return "$rc"
  fi
  local sz sha
  sz="$(wc -c < "$out_path" | tr -d ' ')"
  sha="$(sha256sum "$out_path" | awk '{print $1}')"
  echo "wrote $out_path ($sz bytes, sha256: $sha)"
}

# Execute a pre-compiled native CLI ELF writing raw bytes directly to <out_path>
# with exact `run_bytes_to_file` stdout & cleanup semantics.
run_native_bytes_to_file() {
  local out_path="$1"
  shift
  local rc=0
  "$@" > "$out_path" || rc=$?
  if (( rc != 0 )); then
    rm -f "$out_path"
    return "$rc"
  fi
  local sz sha
  sz="$(wc -c < "$out_path" | tr -d ' ')"
  sha="$(sha256sum "$out_path" | awk '{print $1}')"
  echo "wrote $out_path ($sz bytes, sha256: $sha)"
}

# Cryptographic source stamp of `libs.list` + all 46 unified libraries (eliminates stale ELF cache risk).
hs_src_stamp() {
  local sha
  sha="$(sha256sum "$LIBS_MANIFEST" "${LIBS45[@]}" | sha256sum | awk '{print $1}')"
  printf '%s:%s\n' "$HS_VERSION" "$sha"
}

# Check whether native ELF `out/hs_<name>.elf` exists, is executable, and matches current `src/`.
hs_native_ready() {
  local name="$1"
  local elf="$HS_NATIVE_DIR/hs_${name}.elf"
  [[ -x "$elf" && -s "$HS_NATIVE_STAMP" ]] || return 1
  local recorded cur
  recorded="$(<"$HS_NATIVE_STAMP")"
  cur="${2:-$(hs_src_stamp)}"
  [[ "$recorded" == "$cur" ]]
}

# Decide native vs hny dispatch for <cmd> honoring HS_NATIVE=auto|1|0.
# Returns: 0 = run native ELF, 1 = fall back to ~/bin/hny, 2 = hard error.
hs_use_native() {
  local name="$1"
  case "$HS_NATIVE" in
    0|off|false|no) return 1 ;;
    1|on|true|yes)
      if hs_native_ready "$name"; then
        return 0
      fi
      if cmd_build_native >/dev/null && hs_native_ready "$name"; then
        return 0
      fi
      echo "error: HS_NATIVE=1 requested for '$name', but $HS_NATIVE_DIR/hs_${name}.elf is unavailable (run './honeyspeak.sh build-native')" >&2
      return 2
      ;;
    auto|"")
      hs_native_ready "$name"
      ;;
    *)
      echo "error: invalid HS_NATIVE='$HS_NATIVE' (expected auto|1|0)" >&2
      return 2
      ;;
  esac
}

# Pure integer decimal multiplication: n_samples = round(dur_s * hz) (ZERO Python).
dur_hz_to_samples() {
  local dur_s="$1" hz="$2"
  [[ "$dur_s" =~ ^[0-9]+(\.[0-9]+)?$ ]] || { echo "error: duration must be a non-negative number, got: $dur_s" >&2; return 1; }
  [[ "$hz" =~ ^[1-9][0-9]*$ ]] || { echo "error: sample rate must be a positive integer, got: $hz" >&2; return 1; }
  local int_p="${dur_s%%.*}"
  local frac_p=""
  if [[ "$dur_s" == *.* ]]; then
    frac_p="${dur_s#*.}"
    frac_p="${frac_p:0:6}"
  fi
  local n=$(( 10#${int_p:-0} * hz ))
  if [[ -n "$frac_p" ]]; then
    local scale=1 i
    for ((i = 0; i < ${#frac_p}; i++)); do
      scale=$(( scale * 10 ))
    done
    n=$(( n + (10#$frac_p * hz + scale / 2) / scale ))
  fi
  if (( n <= 0 )); then
    echo "error: duration '$dur_s' at ${hz} Hz yields 0 samples" >&2
    return 1
  fi
  printf '%d\n' "$n"
}

# Locate the native Honey V1 GPU renderer binary (`hny_gpu`).
find_hny_gpu() {
  if [[ -n "${HNY_GPU:-}" && -x "${HNY_GPU}" ]]; then
    printf '%s\n' "$HNY_GPU"
    return 0
  fi
  local p
  for p in \
    "$HOME/bin/hny_gpu" \
    "$HOME/HoneyDev/Honey Lang2/honey/target/release/hny_gpu" \
    "$HOME/HoneyDev/Honey Lang2/honey/target/debug/hny_gpu"; do
    if [[ -x "$p" ]]; then
      printf '%s\n' "$p"
      return 0
    fi
  done
  if p="$(command -v hny_gpu 2>/dev/null)" && [[ -x "$p" ]]; then
    printf '%s\n' "$p"
    return 0
  fi
  cat >&2 <<'EOF'
error: hny_gpu binary not found.
Build it in the Honey V1 (`hny`) runtime crate with:
  cargo build --release --features gpu --bin hny_gpu
Or set HNY_GPU=/path/to/hny_gpu in your environment.
EOF
  return 1
}

# Emit WGSL from a `.hny` scene file (auto-detecting the WGSL symbol) or pass through `.wgsl` directly.
# Usage: emit_wgsl_from_hny <file.hny|shader.wgsl> <out.wgsl> [explicit_sym] [prefer_esfr]
emit_wgsl_from_hny() {
  local in_file="$1"
  local out_wgsl="$2"
  local explicit_sym="${3:-}"
  local prefer_esfr="${4:-0}"

  [[ -f "$in_file" ]] || { echo "error: input file not found: $in_file" >&2; return 1; }

  if [[ "$in_file" == *.wgsl ]]; then
    local wgsl_sz
    wgsl_sz="$(wc -c < "$in_file" | tr -d ' ')"
    if (( wgsl_sz == 0 )); then
      echo "error: WGSL file is empty: $in_file" >&2
      return 1
    fi
    if [[ -n "$out_wgsl" && "$out_wgsl" != "-" && "$in_file" != "$out_wgsl" ]]; then
      mkdir -p "$(dirname "$out_wgsl")"
      cp -- "$in_file" "$out_wgsl"
    fi
    return 0
  fi

  if [[ "$in_file" != *.hny ]]; then
    echo "error: expected a .hny or .wgsl input file, got: $in_file" >&2
    return 1
  fi

  local sym="$explicit_sym"
  local cand
  if [[ -z "$sym" && "$prefer_esfr" == "1" ]]; then
    for cand in dw_esfr_wgsl wp_emit_esfr_wgsl ef_emit_esfr_wgsl; do
      if grep -qE "^[[:space:]]*${cand}[[:space:]]*=" "$in_file"; then
        sym="$cand"
        break
      fi
    done
    if [[ -z "$sym" ]]; then
      sym="$(grep -E '^[[:space:]]*[A-Za-z_][A-Za-z0-9_]*_esfr_wgsl[[:space:]]*=' "$in_file" \
        | head -n 1 \
        | sed -E 's/^[[:space:]]*([A-Za-z_][A-Za-z0-9_]*)[[:space:]]*=.*/\1/' || true)"
    fi
  fi

  if [[ -z "$sym" ]]; then
    for cand in dw_wgsl wp_emit_wgsl vr_emit_wgsl we_emit_wgsl; do
      if grep -qE "^[[:space:]]*${cand}[[:space:]]*=" "$in_file"; then
        sym="$cand"
        break
      fi
    done
    if [[ -z "$sym" ]]; then
      sym="$(grep -E '^[[:space:]]*[A-Za-z_][A-Za-z0-9_]*_wgsl[[:space:]]*=' "$in_file" \
        | grep -vE '_esfr_wgsl[[:space:]]*=' \
        | head -n 1 \
        | sed -E 's/^[[:space:]]*([A-Za-z_][A-Za-z0-9_]*)[[:space:]]*=.*/\1/' || true)"
    fi
    if [[ -z "$sym" ]]; then
      sym="$(grep -E '^[[:space:]]*[A-Za-z_][A-Za-z0-9_]*_wgsl[[:space:]]*=' "$in_file" \
        | head -n 1 \
        | sed -E 's/^[[:space:]]*([A-Za-z_][A-Za-z0-9_]*)[[:space:]]*=.*/\1/' || true)"
    fi
  fi

  if [[ -z "$sym" ]]; then
    echo "error: could not auto-detect a WGSL symbol in '$in_file' (specify --expr <SYM>)" >&2
    return 1
  fi

  mkdir -p "$(dirname "$out_wgsl")"
  local tmp_hny tmp_prog
  tmp_hny="$(mktemp /tmp/honeyspeak_wgsl_src.XXXXXX.hny)"
  tmp_prog="$(mktemp /tmp/honeyspeak_wgsl_prog.XXXXXX.hny)"
  grep -vE '^[[:space:]]*ask[[:space:]]+' "$in_file" > "$tmp_hny" || true
  printf '\nask bytes(%s)\n' "$sym" >> "$tmp_hny"

  local rc=0
  prepare_shaken_prog "$tmp_hny" "$tmp_prog" && "$HNY" run "$tmp_prog" --bytes > "$out_wgsl" || rc=$?
  rm -f "$tmp_hny" "$tmp_prog"
  if (( rc != 0 )); then
    rm -f "$out_wgsl"
    echo "error: Honey V1 (hny) failed to emit WGSL symbol '$sym' from '$in_file' (exit $rc)" >&2
    return "$rc"
  fi

  local sz
  sz="$(wc -c < "$out_wgsl" | tr -d ' ')"
  if (( sz <= 1000 )); then
    rm -f "$out_wgsl"
    echo "error: emitted WGSL from '$in_file' (symbol '$sym') too small ($sz bytes <= 1000)" >&2
    return 1
  fi
  return 0
}

print_help() {
  cat <<EOF
HoneySpeak ${HS_VERSION} Interactive CLI Wrapper & Native Compiler Bridge (${#LIBS45[@]} unified libraries via libs.list, HoneySpeakC + Honey V1 hny)

Usage:
  ./honeyspeak.sh                                          Open interactive REPL (honeyspeak>)
  ./honeyspeak.sh ask <expr> [--values] [--orders N]       Evaluate any HoneySpeak expression (auto tree-shaken when HS_FAST=1)
  ./honeyspeak.sh run [--native] <file.hny> [--values] [--orders N]  Run a .hny file (or compile & run natively on x86-64 via HoneySpeakC)
  ./honeyspeak.sh shake <expr> -o <out.hny> [--verify]     Tree-shake the ${#LIBS45[@]}-lib stack for <expr> via HoneySpeakC
  ./honeyspeak.sh compile <src_or_file> [--target native|ir|classify|jump|spirv|verilog|witness] [-o out] [--verify] [--run]
                                                           Compile general HoneySpeak program to bare-metal x86-64 ELF, IR/SPIR-V/Verilog, or HSX-1.0 witness via HoneySpeakC
  ./honeyspeak.sh build-native [--verify]                  Pre-compile all 10 core CLI commands (sandhi/meter/word/parse/export/esfr/stem/mat/next/pour-wav) to bare-metal x86-64 ELFs in out/ (HS_NATIVE=auto|1|0)
  ./honeyspeak.sh build <honeyspeakc_cmd> [args...]        Direct native silicon/GPU/RTL pass-through to honeyspeakc.sh
  ./honeyspeak.sh audit-stepping [--strict] [--ecosystem] [TARGET...]  C7 zero-slow-stepping audit via HoneySpeakC
  ./honeyspeak.sh doctor                                   Fast health check of HoneySpeak + HoneySpeakC + libs + skills + MCP
  ./honeyspeak.sh word <deva|iast>                         Reverse-analyze a Sanskrit word (paricaya_any)
  ./honeyspeak.sh parse "<sentence>"                       Analyze sentence + scene_check + tour_check
  ./honeyspeak.sh sandhi <w1> <w2>                         External Pāṇinian sandhi (Deva & IAST)
  ./honeyspeak.sh meter "<verse>"                          16-syllable Anuṣṭubh meter & wall check
  ./honeyspeak.sh next <n1> <n2> ...                       4-form modular rule induction (lean/even/none)
  ./honeyspeak.sh stem <name>                              Foreign-name-to-Sanskrit stemmer (in_skt_stem)
  ./honeyspeak.sh mat "<sentence>"                         PBR material & karaṇa/viśeṣaṇa check (Lib #40)
  ./honeyspeak.sh wav "<text>" <out.wav> [N=2000] [Hz=8000] Pure-Honey 16-bit PCM WAV export
  ./honeyspeak.sh pour-wav <out.wav> [dur_s=10] [hz=16000] [hits=1]  Pure-Honey physics-coupled water-pour WAV (Lib #45)
  ./honeyspeak.sh world-wav <mode> <out.wav> [dur_s=2] [hz=8000] [p0..p3]  8-mode bilingual Sanskrit world WAV (Lib #45)
  ./honeyspeak.sh film "<sent>" <out.ppm> [--480p|--hd|--1080p] [frame=36]  2D Sanskrit film frame P6 PPM
  ./honeyspeak.sh shape <word> <out.ppm> [tick=0]          3D CSG solid or O(1) wave P6 PPM (गोलः/golaḥ/...)
  ./honeyspeak.sh world <shape> <material> <out.ppm> [t=0] Unified physics+PBR+shadow+reflection 3D P6 PPM
  ./honeyspeak.sh cam <preset> <out.ppm> [tick=0] [--dof]  Cinema camera preset render (मध्यमः/चित्रपटः/गोलनेत्रम्/...)
  ./honeyspeak.sh export <wgsl|glsl|usda|sanskrit> <out> [shape] [mat] [preset] [tick=0]  Export GPU shader/USD
  ./honeyspeak.sh esfr <out.wgsl> [shape] [mat] [preset] [tick=0]  Export 3-pass indirect ESFR WebGPU WGSL
  ./honeyspeak.sh render <scene.hny|shader.wgsl> <out.png|out.ppm> [flags]
      GPU still render via hny_gpu: --hd|--1080p|--4k|--8k|--16k|--32k | --w W --h H
      --aa N (default 4 <=4K, 1 >=16K) --t T --expr SYM --eye X,Y,Z --look X,Y,Z --focal F --ev E --crop SPEC
  ./honeyspeak.sh video <scene.hny|shader.wgsl> <out.mp4> [flags]
      4D Temporal-ESFR GPU video via hny_gpu: --720p|--1080p|--4k|--8k|--16k | --w W --h H
      --fps F (default 60 <=4K, 24 >=8K) --dur S --frames N --aa N --t0 T --no-temporal
      --audio WAV | --with-pour-audio --expr SYM --eye ... --look ...
  ./honeyspeak.sh play <scene.hny|shader.wgsl> [flags]
      Native Vulkan/X11 live GPU player via hny_gpu play: [--esfr] [--expr SYM]
      --w W --h H --dur S --speed F --stages N --eye ... --look ... --smoke-frames N
  ./honeyspeak.sh validate-esfr <scene.hny|shader_esfr.wgsl> [--expr SYM] [flags]
      Validate 4D-ESFR WGSL shader via hny_gpu validate
  ./honeyspeak.sh studio [scene.hny|shader_esfr.wgsl] [--port P] [--no-open] [--check]
      Launch local Node.js static server for the live WebGPU 4D-ESFR Studio (viewer/index.html)
  ./honeyspeak.sh libs                                     List all ${#LIBS45[@]} unified libraries in merge order
  ./honeyspeak.sh help                                     Show this help

REPL colon commands:
  :ask <expr> | = <expr> | :shake <expr> -o <out> | :compile <src> [flags] | :build-native [--verify] | :build <cmd> [args]
  :audit-stepping [flags] | :doctor | :word <w> | :parse <sent> | :sandhi <w1> <w2> | :meter <verse>
  :next <n1 n2 ...> | :stem <name> | :mat <sent> | :wav <out.wav> <text>
  :pour-wav <out.wav> [dur_s] [hz] [hits] | :world-wav <mode> <out.wav> [dur_s] [hz] [p0..p3]
  :film <out.ppm> <sent> | :shape <word> <out.ppm> [tick] | :world <shape> <mat> <out.ppm> [tick]
  :cam <preset> <out.ppm> [tick] [--dof] | :export <fmt> <out> [shape] [mat] [preset] [tick]
  :esfr <out.wgsl> [shape] [mat] [preset] [tick] | :render <in> <out> [flags] | :video <in> <out.mp4> [flags]
  :play <in> [flags] | :validate-esfr <in> [flags] | :studio [in] [flags]
  :values on|off | :libs | :help | :quit
EOF
}

print_libs() {
  local i=0 f
  for f in "${LIBS45[@]}"; do
    i=$((i + 1))
    printf '%2d. %s\n' "$i" "${f#$ROOT/}"
  done
}

cmd_ask() {
  (( $# >= 1 )) || { echo "usage: honeyspeak.sh ask <expr> [--values] [--orders N]" >&2; return 1; }
  local expr="$1"
  shift
  run_query_code "ask ($expr)" "$@"
}

cmd_run() {
  (( $# >= 1 )) || { echo "usage: honeyspeak.sh run [--native] <file.hny> [--values] [--orders N]" >&2; return 1; }
  if [[ "$1" == "--native" ]]; then
    shift
    (( $# >= 1 )) || { echo "usage: honeyspeak.sh run --native <file.hny> [-- args...]" >&2; return 1; }
    local prog="$1"
    shift
    [ -f "$prog" ] || { echo "error: file not found: $prog" >&2; return 1; }
    local hsc
    hsc="$(find_honeyspeakc)" || { echo "error: honeyspeakc.sh not found (set HONEYSPEAKC_ROOT)" >&2; return 1; }
    local cache_dir="/tmp/honeyspeak_cache_${UID}"
    mkdir -p "$cache_dir"
    local sig elf
    sig="$(sha256sum "$prog" | awk '{print substr($1,1,16)}')"
    elf="$cache_dir/native_${sig}.elf"
    if [[ ! -x "$elf" ]]; then
      "$hsc" compile "$prog" -o "$elf" >/dev/null || return $?
    fi
    [[ "${1:-}" == "--" ]] && shift
    "$elf" "$@"
    return $?
  fi
  local prog="$1"
  shift
  [ -f "$prog" ] || { echo "error: file not found: $prog" >&2; return 1; }
  local merged
  merged="$(mktemp /tmp/honeyspeak_run.XXXXXX.hny)"
  local rc=0
  prepare_shaken_prog "$prog" "$merged" && "$HNY" run "$merged" "$@" || rc=$?
  rm -f "$merged"
  return "$rc"
}

cmd_shake() {
  local hsc
  hsc="$(find_honeyspeakc)" || { echo "error: honeyspeakc.sh not found (set HONEYSPEAKC_ROOT)" >&2; return 1; }
  (( $# >= 1 )) || { echo "usage: honeyspeak.sh shake <expr> -o <out.hny> [--verify]" >&2; return 1; }
  local expr="$1"
  shift
  local bundle
  bundle="$(ensure_hs_bundle)"
  "$hsc" treeshake "$bundle" "$expr" "$@"
}

cmd_compile() {
  local hsc
  hsc="$(find_honeyspeakc)" || { echo "error: honeyspeakc.sh not found (set HONEYSPEAKC_ROOT)" >&2; return 1; }
  (( $# >= 1 )) || { echo "usage: honeyspeak.sh compile <src_or_file> [--target native|ir|classify|jump|spirv|verilog|witness] [-o out] [--allow-until] [--verify] [--run]" >&2; return 1; }
  local src="$1"
  shift
  local target="auto" out="" verify=0 do_run=0 allow_until=0 emit_hsk=""
  local -a run_args=()
  while (( $# > 0 )); do
    case "$1" in
      --target|-t)   target="${2:?missing target}"; shift 2 ;;
      -o|--out)      out="${2:?missing out path}"; shift 2 ;;
      --emit-hsk)    emit_hsk="${2:?missing hsk path}"; shift 2 ;;
      --allow-until) allow_until=1; shift ;;
      --verify)      verify=1; shift ;;
      --run)         do_run=1; shift ;;
      --)            shift; run_args=("$@"); break ;;
      *) echo "error: compile: unknown option $1" >&2; return 1 ;;
    esac
  done
  if [[ "$target" == "auto" ]]; then
    if [[ "$src" == *.hsk || "$src" == *"प्रमेयम्"* || "$src" == *"खण्डनम्"* || "$src" == *"prameyam"* || "$src" == *"khaṇḍanam"* ]]; then
      target="witness"
    elif [[ -f "$src" ]] && grep -qE '^[[:space:]]*(ask|पृच्छ|pṛccha)[[:space:]]+' "$src"; then
      target="native"
    elif [[ "$src" == *"ask "* || "$src" == *"पृच्छ "* || "$src" == *"pṛccha "* ]]; then
      target="native"
    else
      target="ir"
    fi
  fi
  case "$target" in
    native|elf|x86|शिला|śilā|यन्त्रसंकलकः|yantrasaṃkalakaḥ)
      local -a cmd=("$hsc" compile "$src")
      [[ -n "$out" ]] && cmd+=(-o "$out")
      (( allow_until )) && cmd+=(--allow-until)
      (( verify )) && cmd+=(--verify)
      (( do_run )) && cmd+=(--run)
      if (( ${#run_args[@]} > 0 )); then cmd+=(-- "${run_args[@]}"); fi
      "${cmd[@]}"
      ;;
    witness|साक्ष्यसंकलकः|sākṣyasaṃkalakaḥ)
      local -a cmd=("$hsc" compile-witness "$src")
      [[ -n "$out" ]] && cmd+=(-o "$out")
      [[ -n "$emit_hsk" ]] && cmd+=(--emit-hsk "$emit_hsk")
      (( verify )) && cmd+=(--verify)
      "${cmd[@]}"
      ;;
    ir|classify|jump|spirv|verilog|लङ्घनम्|laṅghanam|कणकूटः|kaṇakūṭaḥ|परिपथजालम्|paripathajālam)
      local emit="$target"
      case "$target" in
        लङ्घनम्|laṅghanam) emit="jump" ;;
        कणकूटः|kaṇakūṭaḥ) emit="spirv" ;;
        परिपथजालम्|paripathajālam) emit="verilog" ;;
      esac
      local src_txt="$src"
      if [[ -f "$src" ]]; then
        src_txt="$(grep -m 1 -E 'hsc-ir:|लङ्घनम्|कणकूटः|परिपथजालम्|along\(|after ' "$src" | sed -E 's/^[[:space:]]*--[[:space:]]*hsc-ir:[[:space:]]*//' || true)"
        [[ -n "$src_txt" ]] || { echo "error: compile: no HoneySpeakC IR directive found in $src" >&2; return 1; }
      fi
      local -a cmd=("$hsc" parse "$src_txt" --emit "$emit")
      [[ -n "$out" ]] && cmd+=(-o "$out")
      "${cmd[@]}"
      ;;
    *) echo "error: compile: unknown --target '$target' (expected native|ir|classify|jump|spirv|verilog|witness)" >&2; return 1 ;;
  esac
}

cmd_build() {
  local hsc
  hsc="$(find_honeyspeakc)" || { echo "error: honeyspeakc.sh not found (set HONEYSPEAKC_ROOT)" >&2; return 1; }
  (( $# >= 1 )) || { "$hsc" --help || true; return 1; }
  "$hsc" "$@"
}

cmd_build_native() {
  local verify=0
  while (( $# > 0 )); do
    case "$1" in
      --verify) verify=1; shift ;;
      -h|--help)
        cat <<'EOF'
usage: honeyspeak.sh build-native [--verify]
Pre-compile all 10 core HoneySpeak CLI commands into standalone bare-metal Linux x86-64 ELFs under out/:
  out/hs_sandhi.elf  out/hs_meter.elf  out/hs_word.elf  out/hs_parse.elf  out/hs_export.elf
  out/hs_esfr.elf    out/hs_stem.elf   out/hs_mat.elf   out/hs_next.elf   out/hs_pour_wav.elf
Honors HS_NATIVE=auto|1|0 (default: auto), HSC_COMPILE_BIN, HSC_TREESHAKE_BIN, and HONEYSPEAKC_ROOT.
With --verify, cross-checks all 10 native ELFs byte-for-byte (cmp -s) against stock ~/bin/hny (HS_NATIVE=0).
EOF
        return 0 ;;
      *) echo "error: build-native: unknown option $1" >&2; return 1 ;;
    esac
  done

  local hsc=""
  hsc="$(find_honeyspeakc 2>/dev/null || true)"
  local ts_bin="${HSC_TREESHAKE_BIN:-$HONEYSPEAKC_ROOT/out/hsc_treeshake.elf}"
  local cc_bin="${HSC_COMPILE_BIN:-$HONEYSPEAKC_ROOT/out/hsc_compile.elf}"

  if [[ ! -x "$ts_bin" && -z "$hsc" ]]; then
    echo "error: build-native: HoneySpeakC tree-shaker not found (set HONEYSPEAKC_ROOT or HSC_TREESHAKE_BIN)" >&2
    return 1
  fi
  if [[ ! -x "$cc_bin" && -z "$hsc" ]]; then
    echo "error: build-native: HoneySpeakC native compiler not found (set HONEYSPEAKC_ROOT or HSC_COMPILE_BIN)" >&2
    return 1
  fi

  mkdir -p "$HS_NATIVE_DIR"
  local tmpd
  tmpd="$(mktemp -d /tmp/honeyspeak_build_native.XXXXXX)"
  local rc=0

  hs_bn_shake() {
    local bundle="$1" entry="$2" out_hny="$3"
    if [[ -x "$ts_bin" ]]; then
      "$ts_bin" "$bundle" "$entry" "$out_hny" "$tmpd/st.txt" >/dev/null
    else
      "$hsc" treeshake "$bundle" "$entry" -o "$out_hny" >/dev/null
    fi
  }

  hs_bn_compile() {
    local src_hny="$1" out_elf="$2" allow_until="$3"
    local tmp_elf="${out_elf}.tmp.$$"
    if [[ -x "$cc_bin" ]]; then
      "$cc_bin" "$src_hny" "$tmp_elf" "$allow_until" >/dev/null
    else
      local -a cargs=("$hsc" compile "$src_hny" -o "$tmp_elf")
      (( allow_until == 1 )) && cargs+=(--allow-until)
      "${cargs[@]}" >/dev/null
    fi
    chmod +x "$tmp_elf"
    mv -f "$tmp_elf" "$out_elf"
  }

  local t_all0 t_all1 t0 t1 sz total_bytes=0
  t_all0="$(date +%s%3N)"

  local bundle46
  bundle46="$(ensure_hs_bundle)" || { rm -rf "$tmpd"; return 1; }

  # 1. hs_sandhi.elf (core.hny, allow_until=0)
  t0="$(date +%s%3N)"
  hs_bn_shake "$ROOT/src/unified/core.hny" \
    'bytes(text(["Deva: ", todeva(jn(fromany(arg_str(1)), fromany(arg_str(2)), 1)), text(10), "IAST: ", toiast(jn(fromany(arg_str(1)), fromany(arg_str(2)), 1)), text(10)]))' \
    "$tmpd/sandhi_shk.hny" || { rm -rf "$tmpd"; return 1; }
  LC_ALL=C awk '!/^[ \t]*ask[ \t]+/' "$tmpd/sandhi_shk.hny" > "$tmpd/sandhi.hny"
  cat >> "$tmpd/sandhi.hny" <<'HS_EOF'
hs_nat_sandhi_fmt(s) = text(["Deva: ", todeva(s), text(10), "IAST: ", toiast(s), text(10)])
ask bytes(hs_nat_sandhi_fmt(jn(fromany(arg_str(1)), fromany(arg_str(2)), 1)))
HS_EOF
  hs_bn_compile "$tmpd/sandhi.hny" "$HS_NATIVE_DIR/hs_sandhi.elf" 0 || { rm -rf "$tmpd"; return 1; }
  t1="$(date +%s%3N)"
  sz="$(stat -c '%s' "$HS_NATIVE_DIR/hs_sandhi.elf")"
  total_bytes=$((total_bytes + sz))
  printf '  built out/hs_sandhi.elf (%s B, %s ms)\n' "$sz" "$((t1 - t0))"

  # 2. hs_meter.elf (core + native_sound_agent + snd_pcm_dict, allow_until=1)
  t0="$(date +%s%3N)"
  {
    cat "$ROOT/src/unified/core.hny"; printf '\n'
    cat "$ROOT/src/unified/native_sound_agent.hny"; printf '\n'
    cat "$ROOT/src/unified/snd_pcm_dict.hny"; printf '\n'
  } > "$tmpd/meter_bundle.hny"
  hs_bn_shake "$tmpd/meter_bundle.hny" \
    '[sd_anustubh_count(arg_str(1)), sd_anustubh_ok(arg_str(1)), sd_anustubh_wall(arg_str(1)), sd_anustubh_weights(arg_str(1))]' \
    "$tmpd/meter_shk.hny" || { rm -rf "$tmpd"; return 1; }
  LC_ALL=C awk '!/^[ \t]*ask[ \t]+/' "$tmpd/meter_shk.hny" > "$tmpd/meter.hny"
  cat >> "$tmpd/meter.hny" <<'HS_EOF'
ask [427071729268, sd_anustubh_count(arg_str(1))]
ask [28523, sd_anustubh_ok(arg_str(1))]
ask [2002873452, sd_anustubh_wall(arg_str(1))]
ask [33607025609438323, sd_anustubh_weights(arg_str(1))]
HS_EOF
  hs_bn_compile "$tmpd/meter.hny" "$HS_NATIVE_DIR/hs_meter.elf" 1 || { rm -rf "$tmpd"; return 1; }
  t1="$(date +%s%3N)"
  sz="$(stat -c '%s' "$HS_NATIVE_DIR/hs_meter.elf")"
  total_bytes=$((total_bytes + sz))
  printf '  built out/hs_meter.elf (%s B, %s ms)\n' "$sz" "$((t1 - t0))"

  # 3. hs_word.elf (46-lib bundle, allow_until=1)
  t0="$(date +%s%3N)"
  hs_bn_shake "$bundle46" \
    'bytes(text([paricaya_any(arg_str(1)), text(10)]))' \
    "$tmpd/word.hny" || { rm -rf "$tmpd"; return 1; }
  hs_bn_compile "$tmpd/word.hny" "$HS_NATIVE_DIR/hs_word.elf" 1 || { rm -rf "$tmpd"; return 1; }
  t1="$(date +%s%3N)"
  sz="$(stat -c '%s' "$HS_NATIVE_DIR/hs_word.elf")"
  total_bytes=$((total_bytes + sz))
  printf '  built out/hs_word.elf (%s B, %s ms)\n' "$sz" "$((t1 - t0))"

  # 4. hs_parse.elf (46-lib bundle, allow_until=1)
  t0="$(date +%s%3N)"
  hs_bn_shake "$bundle46" \
    'bytes(paricaya_vakya([arg_str(1), arg_str(2), arg_str(3), arg_str(4), arg_str(5), arg_str(6), arg_str(7), arg_str(8)]))' \
    "$tmpd/parse.hny" || { rm -rf "$tmpd"; return 1; }
  hs_bn_compile "$tmpd/parse.hny" "$HS_NATIVE_DIR/hs_parse.elf" 1 || { rm -rf "$tmpd"; return 1; }
  t1="$(date +%s%3N)"
  sz="$(stat -c '%s' "$HS_NATIVE_DIR/hs_parse.elf")"
  total_bytes=$((total_bytes + sz))
  printf '  built out/hs_parse.elf (%s B, %s ms)\n' "$sz" "$((t1 - t0))"

  # 5. hs_export.elf (46-lib bundle, allow_until=1)
  t0="$(date +%s%3N)"
  hs_bn_shake "$bundle46" \
    'bytes(we_export_word(arg_str(1), sg_add_op_sanskrit(sg_add_op_sanskrit(sg_add_inst_sanskrit(sg_add_prim(sg_empty, sg_prim_sanskrit(arg_str(2), arg_str(3), 14, 14, 14)), 0, "काचेन", 28, 18, 0), "न्यासः", 0, 0 - 1, 0 - 16, 18, 0), "सन्धिः", 1, 2, 6, 0, 0), 3, cm_lens_preset(arg_str(4), [0, 38, 0 - 104], [6, 18, 0]), [120, 190, 0 - 110], [255, 244, 224], [1, 36, 40, 0 - 30, 255, 190, 110, 220], arg(5)))' \
    "$tmpd/export.hny" || { rm -rf "$tmpd"; return 1; }
  hs_bn_compile "$tmpd/export.hny" "$HS_NATIVE_DIR/hs_export.elf" 1 || { rm -rf "$tmpd"; return 1; }
  t1="$(date +%s%3N)"
  sz="$(stat -c '%s' "$HS_NATIVE_DIR/hs_export.elf")"
  total_bytes=$((total_bytes + sz))
  printf '  built out/hs_export.elf (%s B, %s ms)\n' "$sz" "$((t1 - t0))"

  # 6. hs_esfr.elf (46-lib bundle, allow_until=1)
  t0="$(date +%s%3N)"
  hs_bn_shake "$bundle46" \
    'bytes(ef_emit_esfr_wgsl(sg_add_op_sanskrit(sg_add_op_sanskrit(sg_add_inst_sanskrit(sg_add_op_sanskrit(sg_add_op_sanskrit(sg_add_prim(sg_add_op_sanskrit(sg_add_prim(sg_add_prim(sg_empty, sg_prim_sanskrit("तलम्", "शिलया", 0, 0, 0)), sg_prim_sanskrit(arg_str(1), arg_str(2), 16, 5, 14)), "न्यासः", 1, 0, 0 - 18, 18, 0), sg_prim_sanskrit("गोलः", "रजतेन", 12, 0, 0)), "न्यासः", 3, 0, 20, 14, 0), "सन्धिः", 2, 4, 8, 0, 0), 3, "काचेन", 0, 26, 70), "योगः", 0, 5, 0, 0, 0), "योगः", 7, 6, 0, 0, 0), 8, cm_lens_preset(arg_str(3), [0, 26, 0 - 108], [0, 26, 0]), [120, 190, 0 - 110], [255, 244, 224], [1, 36, 42, 0 - 30, 255, 190, 110, 220], arg(4)))' \
    "$tmpd/esfr.hny" || { rm -rf "$tmpd"; return 1; }
  hs_bn_compile "$tmpd/esfr.hny" "$HS_NATIVE_DIR/hs_esfr.elf" 1 || { rm -rf "$tmpd"; return 1; }
  t1="$(date +%s%3N)"
  sz="$(stat -c '%s' "$HS_NATIVE_DIR/hs_esfr.elf")"
  total_bytes=$((total_bytes + sz))
  printf '  built out/hs_esfr.elf (%s B, %s ms)\n' "$sz" "$((t1 - t0))"

  # 7. hs_stem.elf (46-lib bundle, allow_until=1)
  t0="$(date +%s%3N)"
  hs_bn_shake "$bundle46" \
    'bytes(text([in_skt_stem(arg_str(1)), text(10)]))' \
    "$tmpd/stem.hny" || { rm -rf "$tmpd"; return 1; }
  hs_bn_compile "$tmpd/stem.hny" "$HS_NATIVE_DIR/hs_stem.elf" 1 || { rm -rf "$tmpd"; return 1; }
  t1="$(date +%s%3N)"
  sz="$(stat -c '%s' "$HS_NATIVE_DIR/hs_stem.elf")"
  total_bytes=$((total_bytes + sz))
  printf '  built out/hs_stem.elf (%s B, %s ms)\n' "$sz" "$((t1 - t0))"

  # 8. hs_mat.elf (46-lib bundle, allow_until=1)
  t0="$(date +%s%3N)"
  hs_bn_shake "$bundle46" \
    '[pm_mat_check([arg_str(1), arg_str(2), arg_str(3), arg_str(4), arg_str(5), arg_str(6), arg_str(7), arg_str(8)]), pm_sentence_mat([arg_str(1), arg_str(2), arg_str(3), arg_str(4), arg_str(5), arg_str(6), arg_str(7), arg_str(8)])]' \
    "$tmpd/mat_shk.hny" || { rm -rf "$tmpd"; return 1; }
  LC_ALL=C awk '!/^[ \t]*ask[ \t]+/' "$tmpd/mat_shk.hny" > "$tmpd/mat.hny"
  cat >> "$tmpd/mat.hny" <<'HS_EOF'
hs_nat_mat_st(s) = [["796543039734948683202017988776773087965024781151051263038100106718309988", "207461631783769098010567480971803026209875388938650027224522419959390431726449547560299312695570021"] at [s == "a wall: conflicting materials on one line"], "28258975315420516"] at [s == "decided"]
hs_nat_mat_m(m) = text(["[7881708801935106412, [", text(m at [0], 10), ", ", text(m at [1], 10), ", ", text(m at [2], 10), ", ", text(m at [3], 10), ", ", text(m at [4], 10), ", ", text(m at [5], 10), ", ", text(m at [6], 10), ", ", text(m at [7], 10), ", ", text(m at [8], 10), ", ", text(m at [9], 10), "]]", text(10)])
hs_nat_mat_go(w) = text(["[8319381538419076711, ", hs_nat_mat_st(pm_mat_check(w)), "]", text(10), hs_nat_mat_m(pm_sentence_mat(w))])
ask bytes(hs_nat_mat_go([arg_str(1), arg_str(2), arg_str(3), arg_str(4), arg_str(5), arg_str(6), arg_str(7), arg_str(8)]))
HS_EOF
  hs_bn_compile "$tmpd/mat.hny" "$HS_NATIVE_DIR/hs_mat.elf" 1 || { rm -rf "$tmpd"; return 1; }
  t1="$(date +%s%3N)"
  sz="$(stat -c '%s' "$HS_NATIVE_DIR/hs_mat.elf")"
  total_bytes=$((total_bytes + sz))
  printf '  built out/hs_mat.elf (%s B, %s ms)\n' "$sz" "$((t1 - t0))"

  # 9. hs_next.elf (46-lib bundle, allow_until=1)
  t0="$(date +%s%3N)"
  hs_bn_shake "$bundle46" \
    'ir_adjudicate([1, 2, 3])' \
    "$tmpd/next_shk.hny" || { rm -rf "$tmpd"; return 1; }
  LC_ALL=C awk '!/^[ \t]*ask[ \t]+/' "$tmpd/next_shk.hny" > "$tmpd/next.hny"
  cat >> "$tmpd/next.hny" <<'HS_EOF'
hs_nat_nx_s(b, i, n) = [b, i + 1 + 0 * buf_set(b, i, arg(i + 1)), n]
hs_nat_nx_d(b, i, n) = i >= n
-- choice hs_nat_next_argv: bounded CLI argv integer list load (1..argc)
hs_nat_nx_argv(n) = until(hs_nat_nx_s(buf_new(n), 0, n), hs_nat_nx_d) at 0
hs_nat_nx_st(s) = [[1852796517, 1702258030] at [s == "even"], 1818583406] at [s == "lean"]
hs_nat_nx_fmt(r) = [hs_nat_nx_st(r at [0]), r at [1], r at [2], r at [3]]
ask hs_nat_nx_fmt(ir_adjudicate(hs_nat_nx_argv(argc())))
HS_EOF
  hs_bn_compile "$tmpd/next.hny" "$HS_NATIVE_DIR/hs_next.elf" 1 || { rm -rf "$tmpd"; return 1; }
  t1="$(date +%s%3N)"
  sz="$(stat -c '%s' "$HS_NATIVE_DIR/hs_next.elf")"
  total_bytes=$((total_bytes + sz))
  printf '  built out/hs_next.elf (%s B, %s ms)\n' "$sz" "$((t1 - t0))"

  # 10. hs_pour_wav.elf (46-lib bundle, allow_until=1; physics-coupled 16-bit PCM RIFF/WAVE)
  t0="$(date +%s%3N)"
  hs_bn_shake "$bundle46" \
    'wa_pour_sample_i16(0, 100, 16000, 232, 38, 28, 1)' \
    "$tmpd/pour_shk.hny" || { rm -rf "$tmpd"; return 1; }
  LC_ALL=C awk '!/^[ \t]*ask[ \t]+/' "$tmpd/pour_shk.hny" > "$tmpd/pour.hny"
  cat >> "$tmpd/pour.hny" <<'HS_EOF'
hs_nat_pw_u16(bc, v) = bcat_byte(bcat_byte(bc, v mod 256), (v div 256) mod 256)
hs_nat_pw_u32(bc, v) = hs_nat_pw_u16(hs_nat_pw_u16(bc, v mod 65536), (v div 65536) mod 65536)
hs_nat_pw_hdr(bc, n, hz) = hs_nat_pw_u32(bcat_push(hs_nat_pw_u16(hs_nat_pw_u16(hs_nat_pw_u32(hs_nat_pw_u32(hs_nat_pw_u16(hs_nat_pw_u16(hs_nat_pw_u32(bcat_push(hs_nat_pw_u32(bcat_push(bc, "RIFF", 0, 4), 36 + 2 * n), "WAVEfmt ", 0, 8), 16), 1), 1), hz), 2 * hz), 2), 16), "data", 0, 4), 2 * n)
hs_nat_pw_smp(bc, s) = hs_nat_pw_u16(bc, s + 65536 * (s < 0))
hs_nat_pw_env(i, n, fn) = g_low(g_low(256, (256 * i) div fn), g_low(256, (256 * (n - 1 - i)) div fn))
hs_nat_pw_fill2(val, sq_l0, sq_h0) = [[(320 * sq_l0 * g_pos(sq_h0 - wa_isqrt_s(g_top(68719476736, 1065151889408 - val)))) div 58720256, (320 * sq_l0 * g_pos(sq_h0 - 262144)) div 58720256] at [val >= 996432412672], 0] at [val <= 163208757248]
hs_nat_pw_ph(i, hz, sq_l0, sq_h0, fov, i_ov) = hs_nat_pw_fill2((163208757248 + 120259084288 * i) div hz, sq_l0, sq_h0) + [0, (fov * 1024 * (i - i_ov)) div hz] at [i > i_ov]
hs_nat_pw_hit2(i, hz, ov, ph) = [wa_helm_wave(ph) * 46 + wa_bubbles(i, hz) + wa_rush(i) * 20 + wa_fizz(i) * 10, wa_helm_wave(ph) * 26 + wa_bubbles(i, hz) + wa_rush(i) * 38 + wa_fizz(i) * 22 + wa_patter(i, hz) * 18] at [ov > 0]
hs_nat_pw_hit(i, n, hz, fn, sq_l0, sq_h0, fov, i_ov, tf) = g_clamp((hs_nat_pw_hit2(i, hz, ((i * 16) div hz) > tf, hs_nat_pw_ph(i, hz, sq_l0, sq_h0, fov, i_ov)) * hs_nat_pw_env(i, n, fn)) div 256, 0 - 32767, 32767)
hs_nat_pw_miss(i, n, hz, fn) = g_clamp((((wa_bubbles(i, hz) div 2) + wa_rush(i) * 42 + wa_fizz(i) * 24 + wa_patter(i, hz) * 28) * hs_nat_pw_env(i, n, fn)) div 256, 0 - 32767, 32767)
hs_nat_pw_sh(bc, i, n, hz, fn, sq_l0, sq_h0, fov, i_ov, tf) = [hs_nat_pw_smp(bc, hs_nat_pw_hit(i, n, hz, fn, sq_l0, sq_h0, fov, i_ov, tf)), i + 1, n, hz, fn, sq_l0, sq_h0, fov, i_ov, tf]
hs_nat_pw_dh(bc, i, n, hz, fn, sq_l0, sq_h0, fov, i_ov, tf) = i >= n
hs_nat_pw_sm(bc, i, n, hz, fn) = [hs_nat_pw_smp(bc, hs_nat_pw_miss(i, n, hz, fn)), i + 1, n, hz, fn]
hs_nat_pw_dm(bc, i, n, hz, fn) = i >= n
-- choice hs_nat_pour_wav_hit: bounded 16-bit PCM WAV sample synthesis loop (hits=1)
hs_nat_pw_run_h(n, hz, fn) = until(hs_nat_pw_sh(hs_nat_pw_hdr(bcat_new(44 + 2 * n), n, hz), 0, n, hz, fn, wa_isqrt_s(1065151889408), wa_isqrt_s(901943132160), wa_helmholtz_hz(232, 232, WA_BASE_HZ), (194 * hz) div 28, ph_cp_tfull_q4(38, 232, 28)), hs_nat_pw_dh) at 0
-- choice hs_nat_pour_wav_miss: bounded 16-bit PCM WAV sample synthesis loop (hits=0)
hs_nat_pw_run_m(n, hz, fn) = until(hs_nat_pw_sm(hs_nat_pw_hdr(bcat_new(44 + 2 * n), n, hz), 0, n, hz, fn), hs_nat_pw_dm) at 0
hs_nat_pw_go(n, hz, hits) = [hs_nat_pw_run_m(n, hz, wa_fade_n(n, hz)), hs_nat_pw_run_h(n, hz, wa_fade_n(n, hz))] at [hits == 1]
ask bytes(hs_nat_pw_go(g_top(1, arg(1)), g_top(1, arg(2)), arg(3)))
HS_EOF
  hs_bn_compile "$tmpd/pour.hny" "$HS_NATIVE_DIR/hs_pour_wav.elf" 1 || { rm -rf "$tmpd"; return 1; }
  t1="$(date +%s%3N)"
  sz="$(stat -c '%s' "$HS_NATIVE_DIR/hs_pour_wav.elf")"
  total_bytes=$((total_bytes + sz))
  printf '  built out/hs_pour_wav.elf (%s B, %s ms)\n' "$sz" "$((t1 - t0))"

  # Write atomic source stamp only after all 10 ELFs succeed
  local tmp_st="${HS_NATIVE_STAMP}.tmp.$$"
  hs_src_stamp > "$tmp_st"
  mv -f "$tmp_st" "$HS_NATIVE_STAMP"

  t_all1="$(date +%s%3N)"
  printf 'HS_BUILD_NATIVE_OK: elfs=10/10 total_bytes=%s total_ms=%s out=%s\n' \
    "$total_bytes" "$((t_all1 - t_all0))" "$HS_NATIVE_DIR"

  if (( verify == 1 )); then
    local tot_nat=0 tot_hny=0 v_fail=0
    hs_bn_verify_one() {
      local label="$1" mode="$2"
      shift 2
      local f_nat="$tmpd/v_${label}_nat" f_hny="$tmpd/v_${label}_hny"
      local n0 n1 h0 h1 n_ms h_ms sp sha
      if [[ "$mode" == "stdout" ]]; then
        n0="$(date +%s%3N)"
        HS_NATIVE=1 "$ROOT/honeyspeak.sh" "$@" > "$f_nat" || { echo "error: verify native failed for $label" >&2; return 1; }
        n1="$(date +%s%3N)"
        h0="$(date +%s%3N)"
        HS_NATIVE=0 "$ROOT/honeyspeak.sh" "$@" > "$f_hny" || { echo "error: verify hny failed for $label" >&2; return 1; }
        h1="$(date +%s%3N)"
      else
        local cmd_name="$1"
        shift
        n0="$(date +%s%3N)"
        HS_NATIVE=1 "$ROOT/honeyspeak.sh" "$cmd_name" "$f_nat" "$@" >/dev/null || { echo "error: verify native failed for $label" >&2; return 1; }
        n1="$(date +%s%3N)"
        h0="$(date +%s%3N)"
        HS_NATIVE=0 "$ROOT/honeyspeak.sh" "$cmd_name" "$f_hny" "$@" >/dev/null || { echo "error: verify hny failed for $label" >&2; return 1; }
        h1="$(date +%s%3N)"
      fi
      if ! cmp -s "$f_nat" "$f_hny"; then
        echo "HS_BUILD_NATIVE_VERIFY_FAIL: $label native output differs from HS_NATIVE=0!" >&2
        diff -u "$f_hny" "$f_nat" | head -n 30 >&2 || true
        return 1
      fi
      n_ms=$((n1 - n0))
      h_ms=$((h1 - h0))
      tot_nat=$((tot_nat + n_ms))
      tot_hny=$((tot_hny + h_ms))
      sp="$(LC_ALL=C awk -v a="$h_ms" -v b="$n_ms" 'BEGIN{ if (b < 1) b = 1; printf "%.1f", a / b }')"
      sha="$(sha256sum "$f_nat" | awk '{print substr($1,1,16)}')"
      printf '  [EXACT] %-8s native_ms=%-4s hny_ms=%-5s speedup=%sx sha256=%s...\n' \
        "$label" "$n_ms" "$h_ms" "$sp" "$sha"
    }

    # Verify export with fmt before out path using a dedicated helper call
    hs_bn_verify_export() {
      local f_nat="$tmpd/v_export_nat.wgsl" f_hny="$tmpd/v_export_hny.wgsl"
      local n0 n1 h0 h1 n_ms h_ms sp sha
      n0="$(date +%s%3N)"
      HS_NATIVE=1 "$ROOT/honeyspeak.sh" export wgsl "$f_nat" "गोलः" "सुवर्णेन" "चित्रपटः" 0 >/dev/null || return 1
      n1="$(date +%s%3N)"
      h0="$(date +%s%3N)"
      HS_NATIVE=0 "$ROOT/honeyspeak.sh" export wgsl "$f_hny" "गोलः" "सुवर्णेन" "चित्रपटः" 0 >/dev/null || return 1
      h1="$(date +%s%3N)"
      if ! cmp -s "$f_nat" "$f_hny"; then
        echo "HS_BUILD_NATIVE_VERIFY_FAIL: export native output differs from HS_NATIVE=0!" >&2
        return 1
      fi
      n_ms=$((n1 - n0))
      h_ms=$((h1 - h0))
      tot_nat=$((tot_nat + n_ms))
      tot_hny=$((tot_hny + h_ms))
      sp="$(LC_ALL=C awk -v a="$h_ms" -v b="$n_ms" 'BEGIN{ if (b < 1) b = 1; printf "%.1f", a / b }')"
      sha="$(sha256sum "$f_nat" | awk '{print substr($1,1,16)}')"
      printf '  [EXACT] %-8s native_ms=%-4s hny_ms=%-5s speedup=%sx sha256=%s...\n' \
        "export" "$n_ms" "$h_ms" "$sp" "$sha"
    }

    hs_bn_verify_one sandhi   stdout sandhi "इति" "अपि" || v_fail=1
    hs_bn_verify_one meter    stdout meter "धर्मक्षेत्रे कुरुक्षेत्रे समवेता युयुत्सवः" --values || v_fail=1
    hs_bn_verify_one word     stdout word "गच्छति" || v_fail=1
    hs_bn_verify_one parse    stdout parse "रामः वनम् गच्छति" || v_fail=1
    hs_bn_verify_export || v_fail=1
    hs_bn_verify_one esfr     file   esfr "कङ्कणम्" "सुवर्णेन" "मध्यमः" 0 || v_fail=1
    hs_bn_verify_one stem     stdout stem "Isaac" || v_fail=1
    hs_bn_verify_one mat      stdout mat "गोलः स्निग्धम् सुवर्णेन भवति" --values || v_fail=1
    hs_bn_verify_one next     stdout next 1 1 2 3 5 --values || v_fail=1
    hs_bn_verify_one pour_wav file   pour-wav 0.2 16000 1 || v_fail=1

    if (( v_fail != 0 )); then
      rm -rf "$tmpd"
      return 1
    fi
    local tot_sp
    tot_sp="$(LC_ALL=C awk -v a="$tot_hny" -v b="$tot_nat" 'BEGIN{ if (b < 1) b = 1; printf "%.1f", a / b }')"
    printf 'HS_BUILD_NATIVE_VERIFY_OK: elfs=10/10 bit_exact=1 total_native_ms=%s total_hny_ms=%s speedup=%sx\n' \
      "$tot_nat" "$tot_hny" "$tot_sp"
  fi

  rm -rf "$tmpd"
  return "$rc"
}

cmd_audit_stepping() {
  local hsc
  hsc="$(find_honeyspeakc)" || { echo "error: honeyspeakc.sh not found (set HONEYSPEAKC_ROOT)" >&2; return 1; }
  if (( $# == 0 )); then
    "$hsc" audit-stepping --c7-check "$ROOT/src/unified/native_compiler.hny"
  else
    "$hsc" audit-stepping "$@"
  fi
}

cmd_doctor() {
  local hsc="" hsc_ver="missing" cols=0 skills_ok=0 nat_cnt=0 nat_active=0 cur_stamp c
  hsc="$(find_honeyspeakc 2>/dev/null || true)"
  if [[ -n "$hsc" ]]; then
    hsc_ver="$("$hsc" version 2>/dev/null | head -n 1 || echo 'unknown')"
  fi
  cols=$(grep -hE '^[A-Za-z_][A-Za-z0-9_]*[[:space:]]*(\(|=)' "${LIBS45[@]}" \
    | sed -E 's/^([A-Za-z_][A-Za-z0-9_]*).*/\1/' | sort | uniq -d | wc -l)
  if "$ROOT/skills/verify_skills.sh" >/dev/null 2>&1; then
    skills_ok=1
  fi
  cur_stamp="$(hs_src_stamp)"
  for c in "${HS_NATIVE_CMDS[@]}"; do
    if hs_native_ready "$c" "$cur_stamp"; then
      nat_cnt=$((nat_cnt + 1))
    fi
  done
  if [[ "$HS_NATIVE" != "0" && "$HS_NATIVE" != "off" && "$HS_NATIVE" != "false" && "$HS_NATIVE" != "no" ]] && (( nat_cnt == ${#HS_NATIVE_CMDS[@]} )); then
    nat_active=1
  fi
  printf 'HONEYSPEAK_DOCTOR: version=%s libs=%d collisions=%d hs_fast=%s hs_native=%d native_elfs=%d/%d hny=%s honeyspeakc="%s" skills_ok=%d\n' \
    "$HS_VERSION" "${#LIBS45[@]}" "$cols" "$HS_FAST" "$nat_active" "$nat_cnt" "${#HS_NATIVE_CMDS[@]}" "$("$HNY" version 2>&1 | head -n 1)" "$hsc_ver" "$skills_ok"
  (( cols == 0 )) && [[ -n "$hsc" ]] && (( skills_ok == 1 ))
}

cmd_word() {
  (( $# >= 1 )) || { echo "usage: honeyspeak.sh word <deva|iast>" >&2; return 1; }
  local nat_rc=0
  hs_use_native word || nat_rc=$?
  if (( nat_rc == 0 )); then
    "$HS_NATIVE_DIR/hs_word.elf" "$1"
    return $?
  elif (( nat_rc == 2 )); then
    return 1
  fi
  local qw
  qw="$(hny_quote "$1")"
  run_query_code "ask bytes(text([paricaya_any($qw), text(10)]))" --bytes
}

cmd_parse() {
  (( $# >= 1 )) || { echo "usage: honeyspeak.sh parse \"<sentence>\"" >&2; return 1; }
  local -a words=()
  read -r -a words <<< "$1"
  if (( ${#words[@]} == 0 )); then
    echo "error: empty sentence" >&2
    return 1
  fi
  if (( ${#words[@]} > 8 )); then
    echo "error: sentence has ${#words[@]} words (HoneySpeak line holds at most 8 slots W[0..7]; refusing silent truncation)" >&2
    return 1
  fi
  local nat_rc=0
  hs_use_native parse || nat_rc=$?
  if (( nat_rc == 0 )); then
    "$HS_NATIVE_DIR/hs_parse.elf" \
      "${words[0]:-}" "${words[1]:-}" "${words[2]:-}" "${words[3]:-}" \
      "${words[4]:-}" "${words[5]:-}" "${words[6]:-}" "${words[7]:-}"
    return $?
  elif (( nat_rc == 2 )); then
    return 1
  fi
  local w8
  w8="$(hny_words8 "$1")" || return 1
  run_query_code "ask bytes(paricaya_vakya($w8))" --bytes
}

cmd_sandhi() {
  (( $# >= 2 )) || { echo "usage: honeyspeak.sh sandhi <w1> <w2>" >&2; return 1; }
  local nat_rc=0
  hs_use_native sandhi || nat_rc=$?
  if (( nat_rc == 0 )); then
    "$HS_NATIVE_DIR/hs_sandhi.elf" "$1" "$2"
    return $?
  elif (( nat_rc == 2 )); then
    return 1
  fi
  local q1 q2
  q1="$(hny_quote "$1")"
  q2="$(hny_quote "$2")"
  run_query_code "hs_cli_s = jn(fromany($q1), fromany($q2), 1)
ask bytes(text([\"Deva: \", todeva(hs_cli_s), text(10), \"IAST: \", toiast(hs_cli_s), text(10)]))" --bytes
}

cmd_meter() {
  (( $# >= 1 )) || { echo "usage: honeyspeak.sh meter \"<verse>\"" >&2; return 1; }
  local v="$1"
  shift
  if (( $# == 1 )) && [[ "$1" == "--values" ]]; then
    local nat_rc=0
    hs_use_native meter || nat_rc=$?
    if (( nat_rc == 0 )); then
      "$HS_NATIVE_DIR/hs_meter.elf" "$v"
      return $?
    elif (( nat_rc == 2 )); then
      return 1
    fi
  fi
  local qv
  qv="$(hny_quote "$v")"
  run_query_code "hs_cli_v = $qv
ask [\"count\", sd_anustubh_count(hs_cli_v)]
ask [\"ok\", sd_anustubh_ok(hs_cli_v)]
ask [\"wall\", sd_anustubh_wall(hs_cli_v)]
ask [\"weights\", sd_anustubh_weights(hs_cli_v)]" "$@"
}

cmd_next() {
  (( $# >= 2 )) || { echo "usage: honeyspeak.sh next <n1> <n2> ..." >&2; return 1; }
  local arr="[" first=1 x want_values=0 big_int=0 digits
  local -a extra=() nums=()
  for x in "$@"; do
    if [[ "$x" == "--values" ]]; then
      extra+=("--values")
      want_values=1
    elif [[ "$x" =~ ^-?[0-9]+$ ]]; then
      nums+=("$x")
      digits="${x#-}"
      (( ${#digits} > 17 )) && big_int=1
      ((first)) || arr+=", "
      if [[ "$x" == -* ]]; then
        arr+="(0 - ${x#-})"
      else
        arr+="$x"
      fi
      first=0
    else
      echo "error: expected integer in 'next', got: $x" >&2
      return 1
    fi
  done
  if (( want_values == 1 && big_int == 0 && ${#nums[@]} >= 1 )); then
    local nat_rc=0
    hs_use_native next || nat_rc=$?
    if (( nat_rc == 0 )); then
      "$HS_NATIVE_DIR/hs_next.elf" "${nums[@]}"
      return $?
    elif (( nat_rc == 2 )); then
      return 1
    fi
  fi
  arr+="]"
  run_query_code "ask ir_adjudicate($arr)" "${extra[@]}"
}

cmd_stem() {
  (( $# >= 1 )) || { echo "usage: honeyspeak.sh stem <name>" >&2; return 1; }
  local nat_rc=0
  hs_use_native stem || nat_rc=$?
  if (( nat_rc == 0 )); then
    "$HS_NATIVE_DIR/hs_stem.elf" "$1"
    return $?
  elif (( nat_rc == 2 )); then
    return 1
  fi
  local qw
  qw="$(hny_quote "$1")"
  run_query_code "ask bytes(text([in_skt_stem($qw), text(10)]))" --bytes
}

cmd_wav() {
  (( $# >= 2 )) || { echo "usage: honeyspeak.sh wav \"<text>\" <out.wav> [samples=2000] [rate=8000]" >&2; return 1; }
  local txt="$1" out="$2" n="${3:-2000}" rate="${4:-8000}"
  [[ "$n" =~ ^[0-9]+$ && "$rate" =~ ^[0-9]+$ ]] || { echo "error: samples and rate must be positive integers" >&2; return 1; }
  local qt
  qt="$(hny_quote "$txt")"
  run_bytes_to_file "ask bytes(sd_sanskrit_tone_wav($qt, $n, $rate))" "$out"
}

cmd_pour_wav() {
  if (( $# >= 1 )) && [[ "$1" == "--help" || "$1" == "-h" ]]; then
    cat <<'EOF'
usage: honeyspeak.sh pour-wav <out.wav> [dur_s=10] [hz=16000] [hits=1]
Synthesize pure-Honey physics-coupled water-pour 16-bit PCM WAV (Lib #45 `wa_pour_wav`):
  rim_h_q4=232 (14.5 cm), h_start_q4=38 (2.4 cm), rate_q4=28 (1.75 cm/s -> reaches rim at t~6.9s).
  hits=1 (hits vessel: rising Helmholtz chirp + overflow) | hits=0 (misses vessel: direct splash).
EOF
    return 0
  fi
  (( $# >= 1 )) || { echo "usage: honeyspeak.sh pour-wav <out.wav> [dur_s=10] [hz=16000] [hits=1]" >&2; return 1; }
  local out="$1" dur_s="${2:-10}" hz="${3:-16000}" hits="${4:-1}"
  [[ "$hits" == "0" || "$hits" == "1" ]] || { echo "error: hits must be 0 or 1, got: $hits" >&2; return 1; }
  local n_samples
  n_samples="$(dur_hz_to_samples "$dur_s" "$hz")" || return 1
  mkdir -p "$(dirname "$out")"
  local nat_rc=0
  hs_use_native pour_wav || nat_rc=$?
  if (( nat_rc == 0 )); then
    run_native_bytes_to_file "$out" "$HS_NATIVE_DIR/hs_pour_wav.elf" "$n_samples" "$hz" "$hits"
    return $?
  elif (( nat_rc == 2 )); then
    return 1
  fi
  run_bytes_to_file "ask bytes(wa_pour_wav($n_samples, $hz, 232, 38, 28, $hits))" "$out"
}

cmd_world_wav() {
  if (( $# >= 1 )) && [[ "$1" == "--help" || "$1" == "-h" ]]; then
    cat <<'EOF'
usage: honeyspeak.sh world-wav <sanskrit_mode> <out.wav> [dur_s=2] [hz=8000] [p0=128] [p1=160] [p2=440] [p3=1]
Synthesize pure-Honey physics-coupled 16-bit PCM WAV across all 8 bilingual Sanskrit modes (Lib #45 `wa_world_wav`):
  1: जलनादः/jalanādaḥ      2: पूरणस्वरः/pūraṇasvaraḥ    3: प्रवाहध्वनिः/pravāhadhvaniḥ  4: स्थिरमौनम्/sthiramaunam
  5: आघातः/āghātaḥ         6: पवननादः/pavananādaḥ      7: दोलननादः/dolananādaḥ         8: समवायः/samavāyaḥ
EOF
    return 0
  fi
  (( $# >= 2 )) || { echo "usage: honeyspeak.sh world-wav <sanskrit_mode> <out.wav> [dur_s=2] [hz=8000] [p0=128] [p1=160] [p2=440] [p3=1]" >&2; return 1; }
  local mode="$1" out="$2" dur_s="${3:-2}" hz="${4:-8000}" p0="${5:-128}" p1="${6:-160}" p2="${7:-440}" p3="${8:-1}"
  local n_samples qm
  n_samples="$(dur_hz_to_samples "$dur_s" "$hz")" || return 1
  qm="$(hny_quote "$mode")"
  mkdir -p "$(dirname "$out")"
  run_bytes_to_file "ask bytes(wa_world_wav($qm, $n_samples, $hz, $p0, $p1, $p2, $p3))" "$out"
}

cmd_film() {
  (( $# >= 2 )) || { echo "usage: honeyspeak.sh film \"<sent>\" <out.ppm> [--480p|--hd|--1080p] [frame=36]" >&2; return 1; }
  local sent="$1" out="$2"
  shift 2
  local res="480p" frame="36" a
  for a in "$@"; do
    case "$a" in
      --480p) res="480p" ;;
      --hd) res="hd" ;;
      --1080p) res="1080p" ;;
      *[!0-9]*) echo "error: unknown film option: $a" >&2; return 1 ;;
      *) frame="$a" ;;
    esac
  done
  local w8 fn
  w8="$(hny_words8 "$sent")" || return 1
  case "$res" in
    480p)  fn="nm_film_ppm" ;;
    hd)    fn="nm_film_ppm_hd" ;;
    1080p) fn="nf_film_ppm_1080p" ;;
  esac
  run_bytes_to_file "hs_cli_st = film_state([scene($w8)], 1, $frame)
ask bytes($fn(hs_cli_st, $frame))" "$out"
}

cmd_shape() {
  (( $# >= 2 )) || { echo "usage: honeyspeak.sh shape <word> <out.ppm> [tick=0]" >&2; return 1; }
  local w="$1" out="$2" tick="${3:-0}"
  [[ "$tick" =~ ^[0-9]+$ ]] || { echo "error: tick must be a non-negative integer" >&2; return 1; }
  local qw
  qw="$(hny_quote "$w")"
  run_bytes_to_file "ask bytes(hs_render_word_ppm($qw, $tick))" "$out"
}

cmd_mat() {
  (( $# >= 1 )) || { echo "usage: honeyspeak.sh mat \"<sentence>\" [--values]" >&2; return 1; }
  local sent="$1"
  shift
  local -a words=()
  read -r -a words <<< "$sent"
  if (( ${#words[@]} == 0 )); then
    echo "error: empty sentence" >&2
    return 1
  fi
  if (( ${#words[@]} > 8 )); then
    echo "error: sentence has ${#words[@]} words (HoneySpeak line holds at most 8 slots W[0..7]; refusing silent truncation)" >&2
    return 1
  fi
  if (( $# == 1 )) && [[ "$1" == "--values" ]]; then
    local nat_rc=0
    hs_use_native mat || nat_rc=$?
    if (( nat_rc == 0 )); then
      "$HS_NATIVE_DIR/hs_mat.elf" \
        "${words[0]:-}" "${words[1]:-}" "${words[2]:-}" "${words[3]:-}" \
        "${words[4]:-}" "${words[5]:-}" "${words[6]:-}" "${words[7]:-}"
      return $?
    elif (( nat_rc == 2 )); then
      return 1
    fi
  fi
  local w8
  w8="$(hny_words8 "$sent")" || return 1
  run_query_code "hs_cli_mw = $w8
ask [\"standing\", pm_mat_check(hs_cli_mw)]
ask [\"material\", pm_sentence_mat(hs_cli_mw)]" "$@"
}

cmd_world() {
  (( $# >= 3 )) || { echo "usage: honeyspeak.sh world <shape> <material> <out.ppm> [tick=0]" >&2; return 1; }
  local shw="$1" matw="$2" out="$3" tick="${4:-0}"
  [[ "$tick" =~ ^[0-9]+$ ]] || { echo "error: tick must be a non-negative integer" >&2; return 1; }
  local qsh qmat
  qsh="$(hny_quote "$shw")"
  qmat="$(hny_quote "$matw")"
  run_bytes_to_file "hs_cli_b1 = wp_body_sanskrit($qsh, [8, pm_mat_id($qmat)] at (pm_mat_id($qmat) > 0), 0 - 18, 22, 0, 2, 0, 0, \"प्रत्यावर्तनम्\", 16, 16, 14, 0 - 40, 10, 0 - 20, 40, 40, 20)
hs_cli_b2 = wp_body_sanskrit(\"गोलः\", pm_mat_id(\"अग्निना\"), 28, 28, 0 - 12, 3, 0, 0, \"भ्रमणम्\", 10, 10, 10, 0, 28, 0, 0, 28, 0)
hs_cli_b3 = wp_body(0, 8, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0)
hs_cli_sc = pm_world_cfg(0, [0, 0, 0, 0, 0, 0, 0, 0, 0], hs_cli_b1, hs_cli_b2, hs_cli_b3, [0, 44, 0 - 110], [0, 18, 0], [120, 190, 0 - 110], [255, 244, 224], [1, 36, 42, 0 - 30, 255, 190, 110, 220], [1, 0 - 42, 30, 0 - 24, 120, 190, 255, 180])
ask bytes(pm_render_world_ppm(hs_cli_sc, $tick))" "$out"
}

cmd_cam() {
  (( $# >= 2 )) || { echo "usage: honeyspeak.sh cam <preset> <out.ppm> [tick=0] [--dof]" >&2; return 1; }
  local preset="$1" out="$2"
  shift 2
  local tick="0" dof=0 a
  for a in "$@"; do
    case "$a" in
      --dof) dof=1 ;;
      *[!0-9]*) echo "error: unknown cam option: $a" >&2; return 1 ;;
      *) tick="$a" ;;
    esac
  done
  local qp fn
  qp="$(hny_quote "$preset")"
  if (( dof )); then fn="cm_render_dof_ppm"; else fn="cm_render_world_ppm"; fi
  run_bytes_to_file "hs_cli_cb1 = wp_body_sanskrit(\"गोलः\", pm_mat_id(\"सुवर्णेन\"), 0 - 18, 22, 0, 2, 0, 0, \"प्रत्यावर्तनम्\", 16, 16, 14, 0 - 40, 10, 0 - 20, 40, 40, 20)
hs_cli_cb2 = wp_body_sanskrit(\"गोलः\", pm_mat_id(\"अग्निना\"), 28, 28, 0 - 12, 3, 0, 0, \"भ्रमणम्\", 10, 10, 10, 0, 28, 0, 0, 28, 0)
hs_cli_cb3 = wp_body(0, 8, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0)
hs_cli_csc = pm_world_cfg(0, [0, 0, 0, 0, 0, 0, 0, 0, 0], hs_cli_cb1, hs_cli_cb2, hs_cli_cb3, [0, 44, 0 - 110], [0, 18, 0], [120, 190, 0 - 110], [255, 244, 224], [1, 36, 42, 0 - 30, 255, 190, 110, 220], [1, 0 - 42, 30, 0 - 24, 120, 190, 255, 180])
hs_cli_cam = cm_lens_preset($qp, [0, 44, 0 - 110], [0, 18, 0])
ask bytes($fn(hs_cli_csc, hs_cli_cam, $tick))" "$out"
}

cmd_export() {
  (( $# >= 2 )) || { echo "usage: honeyspeak.sh export <wgsl|glsl|usda|sanskrit> <out> [shape=गोलः] [mat=सुवर्णेन] [preset=चित्रपटः] [tick=0]" >&2; return 1; }
  local fmt="$1" out="$2" shw="${3:-गोलः}" matw="${4:-सुवर्णेन}" preset="${5:-चित्रपटः}" tick="${6:-0}"
  [[ "$tick" =~ ^[0-9]+$ ]] || { echo "error: tick must be a non-negative integer" >&2; return 1; }
  local fmt_w
  case "$fmt" in
    wgsl|WGSL) fmt_w="जालचित्रम्" ;;
    glsl|GLSL) fmt_w="तेजःसूत्रम्" ;;
    usda|usd|USDA|USD) fmt_w="विश्वलेखः" ;;
    *) fmt_w="$fmt" ;;
  esac
  local nat_rc=0
  hs_use_native export || nat_rc=$?
  if (( nat_rc == 0 )); then
    run_native_bytes_to_file "$out" "$HS_NATIVE_DIR/hs_export.elf" "$fmt_w" "$shw" "$matw" "$preset" "$tick"
    return $?
  elif (( nat_rc == 2 )); then
    return 1
  fi
  local qfmt qsh qmat qpre
  qfmt="$(hny_quote "$fmt_w")"
  qsh="$(hny_quote "$shw")"
  qmat="$(hny_quote "$matw")"
  qpre="$(hny_quote "$preset")"
  run_bytes_to_file "hs_ex_g0 = sg_add_prim(sg_empty, sg_prim_sanskrit($qsh, $qmat, 14, 14, 14))
hs_ex_g1 = sg_add_inst_sanskrit(hs_ex_g0, 0, \"काचेन\", 28, 18, 0)
hs_ex_g2 = sg_add_op_sanskrit(hs_ex_g1, \"न्यासः\", 0, 0 - 1, 0 - 16, 18, 0)
hs_ex_g3 = sg_add_op_sanskrit(hs_ex_g2, \"सन्धिः\", 1, 2, 6, 0, 0)
hs_ex_cam = cm_lens_preset($qpre, [0, 38, 0 - 104], [6, 18, 0])
ask bytes(we_export_word($qfmt, hs_ex_g3, 3, hs_ex_cam, [120, 190, 0 - 110], [255, 244, 224], [1, 36, 40, 0 - 30, 255, 190, 110, 220], $tick))" "$out"
}

cmd_esfr() {
  (( $# >= 1 )) || { echo "usage: honeyspeak.sh esfr <out.wgsl> [shape=कङ्कणम्] [mat=सुवर्णेन] [preset=मध्यमः] [tick=0]" >&2; return 1; }
  local out="$1" shw="${2:-कङ्कणम्}" matw="${3:-सुवर्णेन}" preset="${4:-मध्यमः}" tick="${5:-0}"
  [[ "$tick" =~ ^[0-9]+$ ]] || { echo "error: tick must be a non-negative integer" >&2; return 1; }
  local nat_rc=0
  hs_use_native esfr || nat_rc=$?
  if (( nat_rc == 0 )); then
    run_native_bytes_to_file "$out" "$HS_NATIVE_DIR/hs_esfr.elf" "$shw" "$matw" "$preset" "$tick"
    return $?
  elif (( nat_rc == 2 )); then
    return 1
  fi
  local qsh qmat qpre
  qsh="$(hny_quote "$shw")"
  qmat="$(hny_quote "$matw")"
  qpre="$(hny_quote "$preset")"
  run_bytes_to_file "hs_ef_g0 = sg_add_prim(sg_empty, sg_prim_sanskrit(\"तलम्\", \"शिलया\", 0, 0, 0))
hs_ef_g1 = sg_add_prim(hs_ef_g0, sg_prim_sanskrit($qsh, $qmat, 16, 5, 14))
hs_ef_g2 = sg_add_op_sanskrit(hs_ef_g1, \"न्यासः\", 1, 0, 0 - 18, 18, 0)
hs_ef_g3 = sg_add_prim(hs_ef_g2, sg_prim_sanskrit(\"गोलः\", \"रजतेन\", 12, 0, 0))
hs_ef_g4 = sg_add_op_sanskrit(hs_ef_g3, \"न्यासः\", 3, 0, 20, 14, 0)
hs_ef_g5 = sg_add_op_sanskrit(hs_ef_g4, \"सन्धिः\", 2, 4, 8, 0, 0)
hs_ef_g6 = sg_add_inst_sanskrit(hs_ef_g5, 3, \"काचेन\", 0, 26, 70)
hs_ef_g7 = sg_add_op_sanskrit(hs_ef_g6, \"योगः\", 0, 5, 0, 0, 0)
hs_ef_g8 = sg_add_op_sanskrit(hs_ef_g7, \"योगः\", 7, 6, 0, 0, 0)
hs_ef_cam = cm_lens_preset($qpre, [0, 26, 0 - 108], [0, 26, 0])
ask bytes(ef_emit_esfr_wgsl(hs_ef_g8, 8, hs_ef_cam, [120, 190, 0 - 110], [255, 244, 224], [1, 36, 42, 0 - 30, 255, 190, 110, 220], $tick))" "$out"
}

cmd_render() {
  (( $# >= 2 )) || {
    echo "usage: honeyspeak.sh render <scene.hny|shader.wgsl> <out.png|out.ppm> [--hd|--1080p|--4k|--8k|--16k|--32k|--w W --h H] [--aa N] [--t T] [--expr SYM] [--eye X,Y,Z] [--look X,Y,Z] [--focal F] [--ev E] [--crop SPEC]" >&2
    return 1
  }
  local src="$1" out="$2"
  shift 2
  [[ -f "$src" ]] || { echo "error: input file not found: $src" >&2; return 1; }

  local w=1920 h=1080 aa="" t="0.0" expr_sym=""
  local eye="" look="" focal="" ev=""
  local -a crops=() extra=()

  while (( $# > 0 )); do
    case "$1" in
      --hd|--720p) w=1280; h=720; shift ;;
      --1080p)     w=1920; h=1080; shift ;;
      --4k|--4K)   w=3840; h=2160; shift ;;
      --8k|--8K)   w=7680; h=4320; shift ;;
      --16k|--16K) w=15360; h=8640; shift ;;
      --32k|--32K) w=30720; h=17280; shift ;;
      --w)
        (( $# >= 2 )) || { echo "error: --w requires an integer" >&2; return 1; }
        [[ "$2" =~ ^[1-9][0-9]*$ ]] || { echo "error: --w must be a positive integer, got: $2" >&2; return 1; }
        w="$2"; shift 2 ;;
      --h)
        (( $# >= 2 )) || { echo "error: --h requires an integer" >&2; return 1; }
        [[ "$2" =~ ^[1-9][0-9]*$ ]] || { echo "error: --h must be a positive integer, got: $2" >&2; return 1; }
        h="$2"; shift 2 ;;
      --aa)
        (( $# >= 2 )) || { echo "error: --aa requires an integer" >&2; return 1; }
        [[ "$2" =~ ^[1-9][0-9]*$ ]] || { echo "error: --aa must be a positive integer, got: $2" >&2; return 1; }
        aa="$2"; shift 2 ;;
      --t)
        (( $# >= 2 )) || { echo "error: --t requires a number" >&2; return 1; }
        [[ "$2" =~ ^-?[0-9]+(\.[0-9]+)?$ ]] || { echo "error: --t must be numeric, got: $2" >&2; return 1; }
        t="$2"; shift 2 ;;
      --expr)
        (( $# >= 2 )) || { echo "error: --expr requires a symbol name" >&2; return 1; }
        expr_sym="$2"; shift 2 ;;
      --eye)
        (( $# >= 2 )) || { echo "error: --eye requires X,Y,Z" >&2; return 1; }
        eye="$2"; shift 2 ;;
      --look)
        (( $# >= 2 )) || { echo "error: --look requires X,Y,Z" >&2; return 1; }
        look="$2"; shift 2 ;;
      --focal)
        (( $# >= 2 )) || { echo "error: --focal requires a number" >&2; return 1; }
        focal="$2"; shift 2 ;;
      --ev)
        (( $# >= 2 )) || { echo "error: --ev requires a number" >&2; return 1; }
        ev="$2"; shift 2 ;;
      --no-gate)
        extra+=(--no-gate); shift ;;
      --crop)
        (( $# >= 2 )) || { echo "error: --crop requires a crop spec" >&2; return 1; }
        crops+=(--crop "$2"); shift 2 ;;
      --)
        shift
        extra+=("$@")
        break ;;
      *)
        echo "error: unknown render option: $1" >&2
        return 1 ;;
    esac
  done

  if [[ -z "$aa" ]]; then
    if (( w <= 3840 )); then
      aa=4
    else
      aa=1
    fi
  fi

  local gpu_bin
  gpu_bin="$(find_hny_gpu)" || return 1

  local wgsl_path="" tmp_wgsl=""
  if [[ "$src" == *.wgsl ]]; then
    emit_wgsl_from_hny "$src" "-" "" 0 || return 1
    wgsl_path="$src"
  else
    tmp_wgsl="$(mktemp /tmp/honeyspeak_render.XXXXXX.wgsl)"
    if ! emit_wgsl_from_hny "$src" "$tmp_wgsl" "$expr_sym" 0; then
      rm -f "$tmp_wgsl"
      return 1
    fi
    wgsl_path="$tmp_wgsl"
  fi

  mkdir -p "$(dirname "$out")"
  local -a gpu_args=(render "$wgsl_path" "$out" --w "$w" --h "$h" --aa "$aa" --t "$t")
  [[ -n "$eye" ]]   && gpu_args+=(--eye "$eye")
  [[ -n "$look" ]]  && gpu_args+=(--look "$look")
  [[ -n "$focal" ]] && gpu_args+=(--focal "$focal")
  [[ -n "$ev" ]]    && gpu_args+=(--ev "$ev")
  (( ${#crops[@]} > 0 )) && gpu_args+=("${crops[@]}")
  (( ${#extra[@]} > 0 )) && gpu_args+=("${extra[@]}")

  local rc=0
  "$gpu_bin" "${gpu_args[@]}" || rc=$?
  [[ -n "$tmp_wgsl" ]] && rm -f "$tmp_wgsl"
  return "$rc"
}

cmd_video() {
  (( $# >= 2 )) || {
    echo "usage: honeyspeak.sh video <scene.hny|shader.wgsl> <out.mp4> [--720p|--1080p|--4k|--8k|--16k|--w W --h H] [--fps F] [--dur S|--frames N] [--aa N] [--t0 T] [--no-temporal] [--audio WAV|--with-pour-audio] [--expr SYM] [--eye X,Y,Z] [--look X,Y,Z]" >&2
    return 1
  }
  local src="$1" out="$2"
  shift 2
  [[ -f "$src" ]] || { echo "error: input file not found: $src" >&2; return 1; }

  local w=1920 h=1080 fps="" dur="10.0" dur_set=0 frames="" aa=1 t0=""
  local temporal="" audio="" with_pour_audio=0 expr_sym="" eye="" look="" focal="" ev=""
  local -a extra=()

  while (( $# > 0 )); do
    case "$1" in
      --720p|--hd) w=1280; h=720; shift ;;
      --1080p)     w=1920; h=1080; shift ;;
      --4k|--4K)   w=3840; h=2160; shift ;;
      --8k|--8K)   w=7680; h=4320; shift ;;
      --16k|--16K) w=15360; h=8640; shift ;;
      --w)
        (( $# >= 2 )) || { echo "error: --w requires an integer" >&2; return 1; }
        [[ "$2" =~ ^[1-9][0-9]*$ ]] || { echo "error: --w must be a positive integer, got: $2" >&2; return 1; }
        w="$2"; shift 2 ;;
      --h)
        (( $# >= 2 )) || { echo "error: --h requires an integer" >&2; return 1; }
        [[ "$2" =~ ^[1-9][0-9]*$ ]] || { echo "error: --h must be a positive integer, got: $2" >&2; return 1; }
        h="$2"; shift 2 ;;
      --fps)
        (( $# >= 2 )) || { echo "error: --fps requires a positive integer" >&2; return 1; }
        [[ "$2" =~ ^[1-9][0-9]*$ ]] || { echo "error: --fps must be a positive integer, got: $2" >&2; return 1; }
        fps="$2"; shift 2 ;;
      --dur)
        (( $# >= 2 )) || { echo "error: --dur requires a number" >&2; return 1; }
        [[ "$2" =~ ^[0-9]+(\.[0-9]+)?$ ]] || { echo "error: --dur must be a non-negative number, got: $2" >&2; return 1; }
        dur="$2"; dur_set=1; shift 2 ;;
      --frames)
        (( $# >= 2 )) || { echo "error: --frames requires a positive integer" >&2; return 1; }
        [[ "$2" =~ ^[1-9][0-9]*$ ]] || { echo "error: --frames must be a positive integer, got: $2" >&2; return 1; }
        frames="$2"; shift 2 ;;
      --aa)
        (( $# >= 2 )) || { echo "error: --aa requires a positive integer" >&2; return 1; }
        [[ "$2" =~ ^[1-9][0-9]*$ ]] || { echo "error: --aa must be a positive integer, got: $2" >&2; return 1; }
        aa="$2"; shift 2 ;;
      --t0)
        (( $# >= 2 )) || { echo "error: --t0 requires a number" >&2; return 1; }
        [[ "$2" =~ ^-?[0-9]+(\.[0-9]+)?$ ]] || { echo "error: --t0 must be numeric, got: $2" >&2; return 1; }
        t0="$2"; shift 2 ;;
      --no-temporal)
        temporal="0"; shift ;;
      --temporal)
        (( $# >= 2 )) || { echo "error: --temporal requires 0 or 1" >&2; return 1; }
        temporal="$2"; shift 2 ;;
      --audio)
        (( $# >= 2 )) || { echo "error: --audio requires a WAV path" >&2; return 1; }
        [[ -f "$2" ]] || { echo "error: audio file not found: $2" >&2; return 1; }
        audio="$2"; shift 2 ;;
      --with-pour-audio)
        with_pour_audio=1; shift ;;
      --expr)
        (( $# >= 2 )) || { echo "error: --expr requires a symbol name" >&2; return 1; }
        expr_sym="$2"; shift 2 ;;
      --eye)
        (( $# >= 2 )) || { echo "error: --eye requires X,Y,Z" >&2; return 1; }
        eye="$2"; shift 2 ;;
      --look)
        (( $# >= 2 )) || { echo "error: --look requires X,Y,Z" >&2; return 1; }
        look="$2"; shift 2 ;;
      --focal)
        (( $# >= 2 )) || { echo "error: --focal requires a number" >&2; return 1; }
        focal="$2"; shift 2 ;;
      --ev)
        (( $# >= 2 )) || { echo "error: --ev requires a number" >&2; return 1; }
        ev="$2"; shift 2 ;;
      --no-gate)
        extra+=(--no-gate); shift ;;
      --)
        shift
        extra+=("$@")
        break ;;
      *)
        echo "error: unknown video option: $1" >&2
        return 1 ;;
    esac
  done

  if (( with_pour_audio )) && [[ -n "$audio" ]]; then
    echo "error: --audio and --with-pour-audio are mutually exclusive" >&2
    return 1
  fi

  if [[ -z "$fps" ]]; then
    if (( w <= 3840 )); then
      fps=60
    else
      fps=24
    fi
  fi

  local gpu_bin
  gpu_bin="$(find_hny_gpu)" || return 1

  local wgsl_path="" tmp_wgsl=""
  if [[ "$src" == *.wgsl ]]; then
    emit_wgsl_from_hny "$src" "-" "" 0 || return 1
    wgsl_path="$src"
  else
    tmp_wgsl="$(mktemp /tmp/honeyspeak_video.XXXXXX.wgsl)"
    if ! emit_wgsl_from_hny "$src" "$tmp_wgsl" "$expr_sym" 0; then
      rm -f "$tmp_wgsl"
      return 1
    fi
    wgsl_path="$tmp_wgsl"
  fi

  local tmp_wav=""
  if (( with_pour_audio )); then
    local pour_hz=16000 pour_n
    if [[ -n "$frames" ]]; then
      pour_n=$(( (frames * pour_hz + fps / 2) / fps ))
      (( pour_n < 1 )) && pour_n=1
    else
      pour_n="$(dur_hz_to_samples "$dur" "$pour_hz")" || { [[ -n "$tmp_wgsl" ]] && rm -f "$tmp_wgsl"; return 1; }
    fi
    tmp_wav="$(mktemp /tmp/honeyspeak_pour_audio.XXXXXX.wav)"
    local pw_nat_rc=0
    hs_use_native pour_wav || pw_nat_rc=$?
    if (( pw_nat_rc == 0 )); then
      if ! run_native_bytes_to_file "$tmp_wav" "$HS_NATIVE_DIR/hs_pour_wav.elf" "$pour_n" "$pour_hz" 1; then
        rm -f "$tmp_wav"
        [[ -n "$tmp_wgsl" ]] && rm -f "$tmp_wgsl"
        return 1
      fi
    elif (( pw_nat_rc == 2 )); then
      rm -f "$tmp_wav"
      [[ -n "$tmp_wgsl" ]] && rm -f "$tmp_wgsl"
      return 1
    elif ! run_bytes_to_file "ask bytes(wa_pour_wav($pour_n, $pour_hz, 232, 38, 28, 1))" "$tmp_wav"; then
      rm -f "$tmp_wav"
      [[ -n "$tmp_wgsl" ]] && rm -f "$tmp_wgsl"
      return 1
    fi
    audio="$tmp_wav"
  fi

  mkdir -p "$(dirname "$out")"
  local -a gpu_args=(video "$wgsl_path" "$out" --w "$w" --h "$h" --fps "$fps" --aa "$aa")
  if [[ -n "$frames" ]]; then
    gpu_args+=(--frames "$frames")
    (( dur_set )) && gpu_args+=(--dur "$dur")
  else
    gpu_args+=(--dur "$dur")
  fi
  [[ -n "$t0" ]]       && gpu_args+=(--t0 "$t0")
  [[ -n "$temporal" ]] && gpu_args+=(--temporal "$temporal")
  [[ -n "$audio" ]]    && gpu_args+=(--audio "$audio")
  [[ -n "$eye" ]]      && gpu_args+=(--eye "$eye")
  [[ -n "$look" ]]     && gpu_args+=(--look "$look")
  [[ -n "$focal" ]]    && gpu_args+=(--focal "$focal")
  [[ -n "$ev" ]]       && gpu_args+=(--ev "$ev")
  (( ${#extra[@]} > 0 )) && gpu_args+=("${extra[@]}")

  local rc=0
  "$gpu_bin" "${gpu_args[@]}" || rc=$?
  [[ -n "$tmp_wgsl" ]] && rm -f "$tmp_wgsl"
  [[ -n "$tmp_wav" ]]  && rm -f "$tmp_wav"
  return "$rc"
}

cmd_play() {
  if (( $# == 0 )); then
    echo "usage: honeyspeak.sh play <scene.hny|shader.wgsl> [--esfr] [--expr SYM] [--w W] [--h H] [--dur S] [--speed F] [--stages N] [--eye X,Y,Z] [--look X,Y,Z] [--focal F] [--ev E] [--smoke-frames N]" >&2
    return 1
  fi
  local arg
  for arg in "$@"; do
    if [[ "$arg" == "--help" || "$arg" == "-h" ]]; then
      cat <<'EOF'
usage: honeyspeak.sh play <scene.hny|shader.wgsl> [flags]
Launch native Vulkan/X11 interactive GPU player via hny_gpu play:
  --esfr                   Prefer 4D-ESFR WGSL when auto-emitting from .hny (default: 96-byte uniform for 50+ FPS)
  --expr SYM               Explicit WGSL symbol name when emitting from .hny
  --w W --h H              Viewport dimensions (default: 1280x720)
  --dur S                  Loop duration in seconds (default: 10.0)
  --speed F                Playback speed multiplier (default: 1.0)
  --stages N               ESFR refinement stages (default: 5; ESFR shaders only)
  --eye/--look/--focal/--ev  Camera overrides
  --smoke-frames N         Render N frames cleanly and exit 0 (works headless or with X11)
EOF
      return 0
    fi
  done

  local src="" expr_sym="" prefer_esfr=0
  local -a fwd=()
  while (( $# > 0 )); do
    case "$1" in
      --esfr)
        prefer_esfr=1; shift ;;
      --expr)
        (( $# >= 2 )) || { echo "error: --expr requires a symbol name" >&2; return 1; }
        expr_sym="$2"; shift 2 ;;
      --w|--h|--stages|--dur|--speed|--eye|--look|--focal|--ev|--smoke-frames)
        (( $# >= 2 )) || { echo "error: $1 requires a value" >&2; return 1; }
        fwd+=("$1" "$2"); shift 2 ;;
      -*)
        fwd+=("$1"); shift ;;
      *)
        if [[ -z "$src" ]]; then
          src="$1"; shift
        else
          fwd+=("$1"); shift
        fi ;;
    esac
  done

  [[ -n "$src" ]] || { echo "error: play requires <scene.hny|shader.wgsl>" >&2; return 1; }
  [[ -f "$src" ]] || { echo "error: input file not found: $src" >&2; return 1; }

  local gpu_bin
  gpu_bin="$(find_hny_gpu)" || return 1

  local wgsl_path="" tmp_wgsl=""
  if [[ "$src" == *.wgsl ]]; then
    emit_wgsl_from_hny "$src" "-" "" "$prefer_esfr" || return 1
    wgsl_path="$src"
  else
    tmp_wgsl="$(mktemp /tmp/honeyspeak_play.XXXXXX.wgsl)"
    if ! emit_wgsl_from_hny "$src" "$tmp_wgsl" "$expr_sym" "$prefer_esfr"; then
      rm -f "$tmp_wgsl"
      return 1
    fi
    wgsl_path="$tmp_wgsl"
  fi

  local rc=0
  "$gpu_bin" play "$wgsl_path" "${fwd[@]}" || rc=$?
  [[ -n "$tmp_wgsl" ]] && rm -f "$tmp_wgsl"
  return "$rc"
}

cmd_validate_esfr() {
  (( $# >= 1 )) || {
    echo "usage: honeyspeak.sh validate-esfr <scene.hny|shader_esfr.wgsl> [--expr SYM] [flags]" >&2
    return 1
  }
  local src="$1"
  shift
  [[ -f "$src" ]] || { echo "error: input file not found: $src" >&2; return 1; }

  local expr_sym=""
  local -a fwd=()
  while (( $# > 0 )); do
    case "$1" in
      --expr)
        (( $# >= 2 )) || { echo "error: --expr requires a symbol name" >&2; return 1; }
        expr_sym="$2"; shift 2 ;;
      *)
        fwd+=("$1"); shift ;;
    esac
  done

  local gpu_bin
  gpu_bin="$(find_hny_gpu)" || return 1

  local wgsl_path="" tmp_wgsl=""
  if [[ "$src" == *.wgsl ]]; then
    emit_wgsl_from_hny "$src" "-" "" 1 || return 1
    wgsl_path="$src"
  else
    tmp_wgsl="$(mktemp /tmp/honeyspeak_esfr.XXXXXX.wgsl)"
    if ! emit_wgsl_from_hny "$src" "$tmp_wgsl" "$expr_sym" 1; then
      rm -f "$tmp_wgsl"
      return 1
    fi
    wgsl_path="$tmp_wgsl"
  fi

  local rc=0
  "$gpu_bin" validate "$wgsl_path" "${fwd[@]}" || rc=$?
  [[ -n "$tmp_wgsl" ]] && rm -f "$tmp_wgsl"
  return "$rc"
}

cmd_studio() {
  local src="" port="8080" no_open=0 check_only=0 expr_sym=""

  while (( $# > 0 )); do
    case "$1" in
      --port)
        (( $# >= 2 )) || { echo "error: --port requires a port number" >&2; return 1; }
        [[ "$2" =~ ^[1-9][0-9]*$ ]] && (( $2 >= 1 && $2 <= 65535 )) || {
          echo "error: --port must be an integer in 1..65535, got: $2" >&2
          return 1
        }
        port="$2"; shift 2 ;;
      --no-open)
        no_open=1; shift ;;
      --check)
        check_only=1; shift ;;
      --expr)
        (( $# >= 2 )) || { echo "error: --expr requires a symbol name" >&2; return 1; }
        expr_sym="$2"; shift 2 ;;
      --*)
        echo "error: unknown studio option: $1" >&2
        return 1 ;;
      *)
        if [[ -z "$src" ]]; then
          src="$1"; shift
        else
          echo "error: unexpected extra argument for studio: $1" >&2
          return 1
        fi ;;
    esac
  done

  if ! command -v node >/dev/null 2>&1; then
    echo "error: 'node' is required for './honeyspeak.sh studio' local HTTP serving" >&2
    return 1
  fi

  if [[ -n "$src" ]]; then
    local live_wgsl="$ROOT/fuzz/out/studio_live_esfr.wgsl"
    emit_wgsl_from_hny "$src" "$live_wgsl" "$expr_sym" 1 || return 1
    local live_sz
    live_sz="$(wc -c < "$live_wgsl" | tr -d ' ')"
    echo "studio live WGSL: $live_wgsl ($live_sz bytes)"
  fi

  local url="http://127.0.0.1:${port}/viewer/index.html"
  local server_js
  server_js="$(cat <<'NODEJS'
const http = require('http');
const fs = require('fs');
const path = require('path');

const rootDir = path.resolve(process.env.HS_STUDIO_ROOT || process.cwd());
const rootPrefix = rootDir.endsWith(path.sep) ? rootDir : rootDir + path.sep;
const port = Number(process.env.HS_STUDIO_PORT || '8080');

const MIME = {
  '.html': 'text/html; charset=utf-8',
  '.wgsl': 'text/plain; charset=utf-8',
  '.js': 'application/javascript; charset=utf-8',
  '.mjs': 'application/javascript; charset=utf-8',
  '.css': 'text/css; charset=utf-8',
  '.json': 'application/json; charset=utf-8',
  '.svg': 'image/svg+xml',
  '.png': 'image/png',
  '.jpg': 'image/jpeg',
  '.jpeg': 'image/jpeg',
  '.ppm': 'image/x-portable-pixmap',
  '.mp4': 'video/mp4',
  '.wav': 'audio/wav',
  '.txt': 'text/plain; charset=utf-8',
  '.md': 'text/markdown; charset=utf-8',
};

const server = http.createServer((req, res) => {
  if (req.method !== 'GET' && req.method !== 'HEAD') {
    res.writeHead(405, { 'Content-Type': 'text/plain; charset=utf-8' });
    res.end('Method Not Allowed\n');
    return;
  }
  let pathname = '/';
  try {
    const parsed = new URL(req.url || '/', 'http://127.0.0.1');
    pathname = decodeURIComponent(parsed.pathname);
  } catch {
    res.writeHead(400, { 'Content-Type': 'text/plain; charset=utf-8' });
    res.end('Bad Request\n');
    return;
  }
  if (pathname === '/' || pathname === '/viewer' || pathname === '/viewer/') {
    res.writeHead(302, { Location: '/viewer/index.html' });
    res.end();
    return;
  }
  const rel = pathname.replace(/^\/+/, '');
  const resolved = path.resolve(rootDir, rel);
  if (resolved !== rootDir && !resolved.startsWith(rootPrefix)) {
    res.writeHead(403, { 'Content-Type': 'text/plain; charset=utf-8' });
    res.end('Forbidden\n');
    return;
  }
  fs.stat(resolved, (err, st) => {
    if (err || !st.isFile()) {
      res.writeHead(404, { 'Content-Type': 'text/plain; charset=utf-8' });
      res.end('Not Found\n');
      return;
    }
    const ext = path.extname(resolved).toLowerCase();
    const ct = MIME[ext] || 'application/octet-stream';
    const range = req.headers.range;
    if (range) {
      const m = /^bytes=(\d*)-(\d*)$/.exec(range);
      if (m) {
        const start = m[1] === '' ? 0 : parseInt(m[1], 10);
        const end = m[2] === '' ? st.size - 1 : Math.min(parseInt(m[2], 10), st.size - 1);
        if (start <= end && start < st.size) {
          res.writeHead(206, {
            'Content-Type': ct,
            'Content-Length': end - start + 1,
            'Content-Range': `bytes ${start}-${end}/${st.size}`,
            'Accept-Ranges': 'bytes',
            'Cache-Control': 'no-store',
          });
          if (req.method === 'HEAD') { res.end(); return; }
          fs.createReadStream(resolved, { start, end }).pipe(res);
          return;
        }
      }
    }
    res.writeHead(200, {
      'Content-Type': ct,
      'Content-Length': st.size,
      'Accept-Ranges': 'bytes',
      'Cache-Control': 'no-store',
    });
    if (req.method === 'HEAD') { res.end(); return; }
    fs.createReadStream(resolved).pipe(res);
  });
});

process.on('SIGINT', () => server.close(() => process.exit(0)));
process.on('SIGTERM', () => server.close(() => process.exit(0)));

server.listen(port, '127.0.0.1', () => {
  console.log(`HoneySpeak 4D-ESFR Studio ready: http://127.0.0.1:${port}/viewer/index.html`);
  console.log(`Serving root: ${rootDir} (Ctrl+C to stop)`);
});
NODEJS
)"

  if (( check_only )); then
    local tmp_js
    tmp_js="$(mktemp /tmp/honeyspeak_studio_chk.XXXXXX.js)"
    printf '%s\n' "$server_js" > "$tmp_js"
    local rc=0
    node --check "$tmp_js" || rc=$?
    rm -f "$tmp_js"
    if (( rc != 0 )); then
      echo "error: studio node server syntax check failed" >&2
      return "$rc"
    fi
    echo "HoneySpeak 4D-ESFR Studio ready (check-only): $url"
    return 0
  fi

  if (( ! no_open )); then
    local opener=""
    if command -v google-chrome >/dev/null 2>&1; then
      opener="google-chrome"
    elif command -v chromium >/dev/null 2>&1; then
      opener="chromium"
    elif command -v xdg-open >/dev/null 2>&1; then
      opener="xdg-open"
    fi
    if [[ -n "$opener" ]]; then
      (sleep 0.3 && "$opener" "$url" >/dev/null 2>&1) &
    fi
  fi

  HS_STUDIO_ROOT="$ROOT" HS_STUDIO_PORT="$port" node -e "$server_js"
}

run_repl() {
  local val_mode=0
  local interactive=0
  [[ -t 0 ]] && interactive=1
  if ((interactive)); then
    echo "HoneySpeak ${HS_VERSION} REPL (${#LIBS45[@]} unified libraries + HoneySpeakC native compiler, stock hny 1.0.0) — type :help or :quit"
  fi
  local line
  while true; do
    if ((interactive)); then
      IFS= read -r -e -p "honeyspeak> " line || break
      [[ -n "$line" ]] && history -s "$line"
    else
      IFS= read -r line || break
    fi
    # Trim leading/trailing whitespace
    line="${line#"${line%%[![:space:]]*}"}"
    line="${line%"${line##*[![:space:]]}"}"
    [[ -z "$line" ]] && continue
    local -a vflag=()
    ((val_mode)) && vflag=("--values")

    case "$line" in
      :quit|:q|:exit) break ;;
      :help|:h) print_help ;;
      :libs) print_libs ;;
      ":values on") val_mode=1; echo "values mode: on" ;;
      ":values off") val_mode=0; echo "values mode: off" ;;
      "= "*) cmd_ask "${line#= }" "${vflag[@]}" || true ;;
      ":ask "*) cmd_ask "${line#:ask }" "${vflag[@]}" || true ;;
      ":shake "*)
        local -a shparts=()
        read -r -a shparts <<< "${line#:shake }"
        cmd_shake "${shparts[@]}" || true
        ;;
      ":compile "*)
        local -a cpparts=()
        read -r -a cpparts <<< "${line#:compile }"
        cmd_compile "${cpparts[@]}" || true
        ;;
      ":build-native"|":build-native "*)
        local -a bnparts=()
        [[ "$line" == ":build-native "* ]] && read -r -a bnparts <<< "${line#:build-native }"
        cmd_build_native "${bnparts[@]}" || true
        ;;
      ":build "*)
        local -a bdparts=()
        read -r -a bdparts <<< "${line#:build }"
        cmd_build "${bdparts[@]}" || true
        ;;
      ":audit-stepping"|":audit-stepping "*)
        local -a asparts=()
        [[ "$line" == ":audit-stepping "* ]] && read -r -a asparts <<< "${line#:audit-stepping }"
        cmd_audit_stepping "${asparts[@]}" || true
        ;;
      ":doctor") cmd_doctor || true ;;
      ":word "*) cmd_word "${line#:word }" || true ;;
      ":parse "*) cmd_parse "${line#:parse }" || true ;;
      ":sandhi "*)
        local rest="${line#:sandhi }"
        local w1="${rest%% *}"
        local w2="${rest#* }"
        cmd_sandhi "$w1" "$w2" || true
        ;;
      ":meter "*) cmd_meter "${line#:meter }" "${vflag[@]}" || true ;;
      ":next "*)
        local -a nums=()
        read -r -a nums <<< "${line#:next }"
        cmd_next "${nums[@]}" "${vflag[@]}" || true
        ;;
      ":stem "*) cmd_stem "${line#:stem }" || true ;;
      ":mat "*) cmd_mat "${line#:mat }" "${vflag[@]}" || true ;;
      ":wav "*)
        local rest="${line#:wav }"
        local out="${rest%% *}"
        local txt="${rest#* }"
        cmd_wav "$txt" "$out" || true
        ;;
      ":pour-wav "*)
        local -a pwparts=()
        read -r -a pwparts <<< "${line#:pour-wav }"
        cmd_pour_wav "${pwparts[@]}" || true
        ;;
      ":world-wav "*)
        local -a wwparts=()
        read -r -a wwparts <<< "${line#:world-wav }"
        cmd_world_wav "${wwparts[@]}" || true
        ;;
      ":film "*)
        local rest="${line#:film }"
        local out="${rest%% *}"
        local sent="${rest#* }"
        cmd_film "$sent" "$out" || true
        ;;
      ":shape "*)
        local -a parts=()
        read -r -a parts <<< "${line#:shape }"
        cmd_shape "${parts[0]:-}" "${parts[1]:-}" "${parts[2]:-0}" || true
        ;;
      ":world "*)
        local -a wparts=()
        read -r -a wparts <<< "${line#:world }"
        cmd_world "${wparts[0]:-}" "${wparts[1]:-}" "${wparts[2]:-}" "${wparts[3]:-0}" || true
        ;;
      ":cam "*)
        local -a cparts=()
        read -r -a cparts <<< "${line#:cam }"
        cmd_cam "${cparts[@]}" || true
        ;;
      ":export "*)
        local -a eparts=()
        read -r -a eparts <<< "${line#:export }"
        cmd_export "${eparts[@]}" || true
        ;;
      ":esfr "*)
        local -a efparts=()
        read -r -a efparts <<< "${line#:esfr }"
        cmd_esfr "${efparts[@]}" || true
        ;;
      ":render "*)
        local -a rparts=()
        read -r -a rparts <<< "${line#:render }"
        cmd_render "${rparts[@]}" || true
        ;;
      ":video "*)
        local -a vparts=()
        read -r -a vparts <<< "${line#:video }"
        cmd_video "${vparts[@]}" || true
        ;;
      ":play "*)
        local -a pparts=()
        read -r -a pparts <<< "${line#:play }"
        cmd_play "${pparts[@]}" || true
        ;;
      ":validate-esfr "*)
        local -a veparts=()
        read -r -a veparts <<< "${line#:validate-esfr }"
        cmd_validate_esfr "${veparts[@]}" || true
        ;;
      ":studio"|":studio "*)
        local -a sparts=()
        if [[ "$line" == ":studio "* ]]; then
          read -r -a sparts <<< "${line#:studio }"
        fi
        cmd_studio "${sparts[@]}" || true
        ;;
      :*) echo "unknown command: $line (try :help)" >&2 ;;
      *) cmd_parse "$line" || true ;;
    esac
  done
}

if (( $# == 0 )); then
  run_repl
  exit 0
fi

sub="$1"
shift
case "$sub" in
  ask)    cmd_ask "$@" ;;
  run)    cmd_run "$@" ;;
  shake)  cmd_shake "$@" ;;
  compile) cmd_compile "$@" ;;
  build-native) cmd_build_native "$@" ;;
  build)  cmd_build "$@" ;;
  audit-stepping) cmd_audit_stepping "$@" ;;
  doctor) cmd_doctor "$@" ;;
  word)   cmd_word "$@" ;;
  parse)  cmd_parse "$@" ;;
  sandhi) cmd_sandhi "$@" ;;
  meter)  cmd_meter "$@" ;;
  next)   cmd_next "$@" ;;
  stem)   cmd_stem "$@" ;;
  mat)      cmd_mat "$@" ;;
  wav)       cmd_wav "$@" ;;
  pour-wav)  cmd_pour_wav "$@" ;;
  world-wav) cmd_world_wav "$@" ;;
  film)     cmd_film "$@" ;;
  shape)    cmd_shape "$@" ;;
  world)    cmd_world "$@" ;;
  cam)      cmd_cam "$@" ;;
  export)        cmd_export "$@" ;;
  esfr)          cmd_esfr "$@" ;;
  render)        cmd_render "$@" ;;
  video)         cmd_video "$@" ;;
  play)          cmd_play "$@" ;;
  validate-esfr) cmd_validate_esfr "$@" ;;
  studio)        cmd_studio "$@" ;;
  libs)          print_libs ;;
  help|-h|--help) print_help ;;
  *) echo "error: unknown subcommand '$sub' (run './honeyspeak.sh help')" >&2; exit 1 ;;
esac
