#!/usr/bin/env bash
# HoneySpeak v2.1.0 Interactive CLI Wrapper, 18/18 Native CLI Execution Engine & REPL
# Pure bash + stock Honey V1 (`~/bin/hny 1.0.0`) + HoneySpeakC (`honeyspeakc.sh`) + bare-metal x86-64 ELFs (`out/hs_*.elf`) + coreutils (+ Node.js for `studio` HTTP).
# Auto-uses pre-compiled bare-metal x86-64 ELFs (`HS_NATIVE=auto|1|0`, built via `build-native`) for ALL 18 core CLI commands (sandhi/meter/word/parse/export/esfr/stem/mat/next/pour-wav/wav/world-wav/shape/world/cam/film/crt/mover),
# native-accelerated cached `ask --native` / `run --native` (standalone + full 46-lib tree-shaken),
# plus HoneySpeakC tree-shaking (`HS_FAST=1`, disable with `HS_FAST=0`) over a content-hashed 46-lib bundle for general expressions.
# Strictly read-only on /home/kingchipo/HoneyDev/; never modifies upstream repos.

set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
HNY="${HNY:-$HOME/bin/hny}"
HS_VERSION="$(tr -d '[:space:]' < "$ROOT/VERSION" 2>/dev/null || echo 'v2.1.0')"
HONEYSPEAKC_ROOT="${HONEYSPEAKC_ROOT:-/home/kingchipo/AGDEV/honeyspeakc}"
HS_FAST="${HS_FAST:-1}"
HS_NATIVE="${HS_NATIVE:-auto}"
HS_NATIVE_DIR="$ROOT/out"
HS_NATIVE_STAMP="$HS_NATIVE_DIR/.src_stamp"
HS_NATIVE_CMDS=(sandhi meter word parse export esfr stem mat next pour_wav wav world_wav shape world cam film crt mover)
_HS_SRC_STAMP_CACHE=""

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

# Cached sorted list of all top-level symbols defined across the 46 unified libraries.
ensure_hs_syms() {
  local cache_dir="/tmp/honeyspeak_cache_${UID}"
  mkdir -p "$cache_dir"
  local sig
  sig="$(sha256sum "$LIBS_MANIFEST" "${LIBS45[@]}" | sha256sum | awk '{print substr($1,1,12)}')"
  local syms_file="$cache_dir/hs_syms_${#LIBS45[@]}_${sig}.txt"
  if [[ ! -s "$syms_file" ]]; then
    local tmp_s="${syms_file}.tmp.$$"
    grep -hE '^[A-Za-z_][A-Za-z0-9_]*[[:space:]]*(\(|=)' "${LIBS45[@]}" \
      | sed -E 's/^([A-Za-z_][A-Za-z0-9_]*).*/\1/' | sort -u > "$tmp_s"
    mv -f "$tmp_s" "$syms_file"
  fi
  printf '%s\n' "$syms_file"
}

# Extract comma-separated unified-library symbols referenced by <user_file> (excluding user top-level defs, strings & comments).
# Prints empty line if <user_file> is standalone (references 0 unified-library symbols).
hs_extract_lib_refs() {
  local user_file="$1"
  local syms_file
  syms_file="$(ensure_hs_syms)"
  LC_ALL=C awk '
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
    FNR == NR {
      lib[$1] = 1
      next
    }
    {
      c = strip_sc($0)
      lines[++nlines] = c
      d = c
      sub(/^[ \t]*(कार्यम्|kāryam)[ \t]+/, "", d)
      if (match(d, /^[ \t]*[A-Za-z_][A-Za-z0-9_]*[ \t]*(\([^)]*\))?[ \t]*=([^=]|$)/)) {
        sub(/^[ \t]*/, "", d)
        sub(/[ \t]*(\(|=).*/, "", d)
        if (d != "") udef[d] = 1
      }
    }
    END {
      out = ""
      for (ln = 1; ln <= nlines; ln++) {
        s = lines[ln]
        gsub(/[^A-Za-z0-9_]+/, " ", s)
        n = split(s, a, " ")
        for (i = 1; i <= n; i++) {
          id = a[i]
          if ((id in lib) && !(id in udef) && !(id in seen)) {
            seen[id] = 1
            out = (out == "" ? id : out ", " id)
          }
        }
      }
      print out
    }
  ' "$syms_file" "$user_file"
}

# Compile a HoneySpeak .hny program to a bare-metal x86-64 ELF at <out_elf>.
# If <prog_file> references unified-library symbols, merges with tree-shaken deps from the 46-lib bundle via out/hsc_treeshake.elf
# while keeping ALL definitions & asks from <prog_file>; standalone files compile directly with zero tree-shaking overhead.
hs_compile_hny_to_elf() {
  local prog_file="$1" out_elf="$2" standalone_allow_until="${3:-0}"
  local ts_bin="${HSC_TREESHAKE_BIN:-$HONEYSPEAKC_ROOT/out/hsc_treeshake.elf}"
  local cc_bin="${HSC_COMPILE_BIN:-$HONEYSPEAKC_ROOT/out/hsc_compile.elf}"
  local hsc=""
  hsc="$(find_honeyspeakc 2>/dev/null || true)"
  if [[ ! -x "$cc_bin" && -z "$hsc" ]]; then
    echo "error: HoneySpeakC native compiler not found (set HONEYSPEAKC_ROOT or HSC_COMPILE_BIN)" >&2
    return 1
  fi

  local lib_refs tmp_elf compile_src allow_u rc=0
  local tmp_shk="" tmp_st="" tmp_mrg=""
  lib_refs="$(hs_extract_lib_refs "$prog_file")"
  tmp_elf="${out_elf}.tmp.$$"

  if [[ -n "$lib_refs" ]]; then
    if [[ ! -x "$ts_bin" && -z "$hsc" ]]; then
      echo "error: HoneySpeakC tree-shaker not found (set HONEYSPEAKC_ROOT or HSC_TREESHAKE_BIN)" >&2
      return 1
    fi
    local bundle
    bundle="$(ensure_hs_bundle)"
    tmp_shk="$(mktemp /tmp/honeyspeak_nat_shk.XXXXXX.hny)"
    tmp_st="$(mktemp /tmp/honeyspeak_nat_st.XXXXXX.txt)"
    tmp_mrg="$(mktemp /tmp/honeyspeak_nat_mrg.XXXXXX.hny)"
    if [[ -x "$ts_bin" ]]; then
      "$ts_bin" "$bundle" "[$lib_refs]" "$tmp_shk" "$tmp_st" >/dev/null || rc=$?
    else
      "$hsc" treeshake "$bundle" "[$lib_refs]" -o "$tmp_shk" >/dev/null || rc=$?
    fi
    if (( rc != 0 )); then
      rm -f "$tmp_shk" "$tmp_st" "$tmp_mrg" "$tmp_elf"
      return "$rc"
    fi
    LC_ALL=C awk '!/^[ \t]*ask[ \t]+/' "$tmp_shk" > "$tmp_mrg"
    printf '\n' >> "$tmp_mrg"
    cat "$prog_file" >> "$tmp_mrg"
    compile_src="$tmp_mrg"
    allow_u=1
  else
    compile_src="$prog_file"
    allow_u="$standalone_allow_until"
  fi

  local cc_out=""
  if [[ -x "$cc_bin" ]]; then
    cc_out="$("$cc_bin" "$compile_src" "$tmp_elf" "$allow_u" 2>&1)" || rc=$?
  else
    local -a cargs=("$hsc" compile "$compile_src" -o "$tmp_elf")
    (( allow_u == 1 )) && cargs+=(--allow-until)
    cc_out="$("${cargs[@]}" 2>&1)" || rc=$?
  fi
  rm -f "$tmp_shk" "$tmp_st" "$tmp_mrg"
  if (( rc != 0 )) || [[ ! -s "$tmp_elf" ]]; then
    [[ -n "$cc_out" ]] && printf '%s\n' "$cc_out" >&2
    rm -f "$tmp_elf"
    return "${rc:-1}"
  fi
  chmod +x "$tmp_elf"
  mv -f "$tmp_elf" "$out_elf"
  return 0
}

# Format a signed decimal integer string for Honey V1 syntax (Rule #4: `(0 - N)` instead of `-N`).
hny_int() {
  local v="$1"
  if [[ "$v" == -* ]]; then
    printf '(0 - %s)' "${v#-}"
  else
    printf '%s' "$v"
  fi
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
# Populates `_HS_SRC_STAMP_CACHE` in the current shell so REPL / multi-step runs hash only once.
hs_ensure_src_stamp() {
  if [[ -z "$_HS_SRC_STAMP_CACHE" ]]; then
    local sha
    sha="$(sha256sum "$LIBS_MANIFEST" "${LIBS45[@]}" | sha256sum | awk '{print $1}')"
    _HS_SRC_STAMP_CACHE="${HS_VERSION}:${sha}"
  fi
}

hs_src_stamp() {
  hs_ensure_src_stamp
  printf '%s\n' "$_HS_SRC_STAMP_CACHE"
}

# Check whether native ELF `out/hs_<name>.elf` exists, is executable, and matches current `src/`.
hs_native_ready() {
  local name="$1"
  local elf="$HS_NATIVE_DIR/hs_${name}.elf"
  [[ -x "$elf" && -s "$HS_NATIVE_STAMP" ]] || return 1
  local recorded cur
  recorded="$(<"$HS_NATIVE_STAMP")"
  if [[ -n "${2:-}" ]]; then
    cur="$2"
  else
    hs_ensure_src_stamp
    cur="$_HS_SRC_STAMP_CACHE"
  fi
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
  ./honeyspeak.sh ask [--native] <expr> [--values] [--orders N] [--standing]
                                                           Evaluate any HoneySpeak expression (cached bare-metal ELF with --native / HS_NATIVE=1; --orders always uses ~/bin/hny)
  ./honeyspeak.sh run [--native] <file.hny> [--values] [--orders N] [-- args...]
                                                           Run a .hny file (with --native: standalone or full 46-lib tree-shaken bare-metal x86-64 via HoneySpeakC)
  ./honeyspeak.sh shake <expr> -o <out.hny> [--verify]     Tree-shake the ${#LIBS45[@]}-lib stack for <expr> via HoneySpeakC
  ./honeyspeak.sh compile <src_or_file> [--target native|ir|classify|jump|spirv|verilog|witness] [-o out] [--verify] [--run]
  ./honeyspeak.sh desugar <in.hny> [-o out.hny]            Lower bilingual Sanskrit / let / multi-line -> canonical Honey V1 (C16)
  ./honeyspeak.sh diag <in.hny> [name]                     Run bilingual file:line:col syntax & stepping diagnostics (C16)
  ./honeyspeak.sh silicon-ast <in.hny|--src '...'> --target <ir|spirv|avx2|verilog|all> [-o out]
                                                           Compile general HoneySpeak holding AST to SPIR-V/AVX2/Verilog (C17)
  ./honeyspeak.sh check <file.hny|--orders N|--quasicrystal|--primes|--check-know|--check-crystal> ...
                                                           Run sovereign bare-metal epistemic & --orders N verifier (C19)
                                                           Compile general HoneySpeak program to bare-metal x86-64 ELF, IR/SPIR-V/Verilog, or HSX-1.0 witness via HoneySpeakC
  ./honeyspeak.sh build-native [--verify]                  Pre-compile ALL 18 core CLI commands (sandhi/meter/word/parse/export/esfr/stem/mat/next/pour-wav/wav/world-wav/shape/world/cam/film/crt/mover) to bare-metal x86-64 ELFs in out/ (HS_NATIVE=auto|1|0)
  ./honeyspeak.sh build <honeyspeakc_cmd> [args...]        Direct native silicon/GPU/RTL pass-through to honeyspeakc.sh
  ./honeyspeak.sh audit-stepping [--strict] [--ecosystem] [TARGET...]  C7 zero-slow-stepping audit via HoneySpeakC
  ./honeyspeak.sh doctor                                   Fast health check of HoneySpeak + HoneySpeakC + libs + skills + MCP
  ./honeyspeak.sh crt|घटिकाचक्रम्|ghaṭikācakram <m1:r1> <m2:r2> ... | "[[m1, r1], ...]" | join <pa> <a> <pb> <b> | idem <pa> <pb>
                                                           Arbitrary-precision CRT solver via Lib #30 (le_true_size/le_reach) & Lib #26 (mg_join/mg_idem)
  ./honeyspeak.sh mover|चक्रगतिः|cakragatiḥ turn <x> <y> <deg> [cx cy] | meet1d <x1> <v1> <x2> <v2> <lo> <hi> | wh3 <r> <m> <s> <n> [k]
                                                           Exact 96-bit rational rotation & analytic bounce collision via Lib #23 (hm_turn_about/hm_meet_bounce_1d/hm_wh3)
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
  :ask [--native] <expr> | = <expr> | :native on|off | :shake <expr> -o <out> | :compile <src> [flags]
  :build-native [--verify] | :build <cmd> [args] | :audit-stepping [flags] | :doctor
  :crt <m1:r1 ...|[[m,r],...]> | :mover <turn|meet1d|wh3 ...> | :word <w> | :parse <sent>
  :sandhi <w1> <w2> | :meter <verse> | :next <n1 n2 ...> | :stem <name> | :mat <sent>
  :wav <out.wav> <text> | :pour-wav <out.wav> [dur_s] [hz] [hits] | :world-wav <mode> <out.wav> [dur_s] [hz] [p0..p3]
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
  (( $# >= 1 )) || { echo "usage: honeyspeak.sh ask [--native] <expr> [--values] [--orders N] [--standing]" >&2; return 1; }
  local expr="" want_native=0 has_orders=0 has_standing=0 has_bytes=0 has_other=0
  local -a hny_flags=()
  while (( $# > 0 )); do
    case "$1" in
      --native)
        want_native=1; shift ;;
      --standing)
        has_standing=1; shift ;;
      --orders)
        (( $# >= 2 )) || { echo "error: --orders requires an integer" >&2; return 1; }
        has_orders=1; hny_flags+=("$1" "$2"); shift 2 ;;
      --values)
        hny_flags+=("$1"); shift ;;
      --bytes)
        has_bytes=1; hny_flags+=("$1"); shift ;;
      -*)
        has_other=1; hny_flags+=("$1"); shift ;;
      *)
        if [[ -z "$expr" ]]; then
          expr="$1"; shift
        else
          echo "error: ask: unexpected extra argument '$1'" >&2; return 1
        fi ;;
    esac
  done
  [[ -n "$expr" ]] || { echo "usage: honeyspeak.sh ask [--native] <expr> [--values] [--orders N] [--standing]" >&2; return 1; }

  # Independent Law L1 referee guard: --orders, --standing, or HS_NATIVE=0 ALWAYS routes to ~/bin/hny.
  local nat_mode=0 # 0=hny, 1=HS_NATIVE=1 auto (fallback on compile error), 2=explicit --native (strict error)
  if (( has_orders == 0 && has_standing == 0 )); then
    case "$HS_NATIVE" in
      0|off|false|no)
        nat_mode=0 ;;
      *)
        if (( want_native == 1 )); then
          nat_mode=2
        elif [[ "$HS_NATIVE" == "1" || "$HS_NATIVE" == "on" || "$HS_NATIVE" == "true" || "$HS_NATIVE" == "yes" ]] \
          && (( has_bytes == 0 && has_other == 0 )); then
          nat_mode=1
        fi ;;
    esac
  fi

  if (( nat_mode > 0 )); then
    local cache_dir="/tmp/honeyspeak_cache_${UID}"
    mkdir -p "$cache_dir"
    local stamp sig elf
    hs_ensure_src_stamp
    stamp="$_HS_SRC_STAMP_CACHE"
    sig="$(printf '%s\n%s\n' "$stamp" "$expr" | sha256sum | awk '{print substr($1,1,16)}')"
    elf="$cache_dir/ask_${sig}.elf"
    if [[ ! -x "$elf" ]]; then
      local tmp_q compile_err="" compile_rc=0
      tmp_q="$(mktemp /tmp/honeyspeak_ask_nat.XXXXXX.hny)"
      printf 'ask (%s)\n' "$expr" > "$tmp_q"
      compile_err="$(hs_compile_hny_to_elf "$tmp_q" "$elf" 1 2>&1)" || compile_rc=$?
      rm -f "$tmp_q"
      if (( compile_rc != 0 )); then
        if (( nat_mode == 2 )); then
          echo "error: ask --native: native compilation failed for expression: $expr" >&2
          [[ -n "$compile_err" ]] && printf '%s\n' "$compile_err" >&2
          return "$compile_rc"
        fi
        # HS_NATIVE=1 auto-acceleration: clean fallback to ~/bin/hny for hny-only primitives (e.g. divisors)
        run_query_code "ask ($expr)" "${hny_flags[@]}"
        return $?
      fi
    fi
    local run_rc=0
    "$elf" || run_rc=$?
    if (( run_rc != 0 )); then
      if (( nat_mode == 1 )); then
        # HS_NATIVE=1 auto-acceleration: fall back cleanly to ~/bin/hny (handles hny-only model ops or emits full wall certificate)
        run_query_code "ask ($expr)" "${hny_flags[@]}"
        return $?
      fi
      echo "error: ask --native: native execution returned exit $run_rc for expression: $expr" >&2
      return "$run_rc"
    fi
    return 0
  fi

  run_query_code "ask ($expr)" "${hny_flags[@]}"
}

cmd_run() {
  (( $# >= 1 )) || { echo "usage: honeyspeak.sh run [--native] <file.hny> [--values] [--orders N]" >&2; return 1; }
  if [[ "$1" == "--native" ]]; then
    shift
    local allow_u=0
    if [[ "${1:-}" == "--allow-until" ]]; then
      allow_u=1; shift
    fi
    (( $# >= 1 )) || { echo "usage: honeyspeak.sh run --native [--allow-until] <file.hny> [-- args...]" >&2; return 1; }
    local prog="$1"
    shift
    [ -f "$prog" ] || { echo "error: file not found: $prog" >&2; return 1; }
    local run_src="$prog" tmp_ds=""
    local dbin="${HSC_DESUGAR_BIN:-$HONEYSPEAKC_ROOT/out/hsc_desugar.elf}"
    if [[ -x "$dbin" ]] && grep -qE '(^[[:space:]]*(कार्यम्|kāryam|पृच्छ|pṛccha|उपयोगः|upayogaḥ|use[[:space:]]+")|स्थापय|sthāpaya|\blet[[:space:]]+|यदि[[:space:]]+|\byadi[[:space:]]+)' "$prog"; then
      tmp_ds="$(mktemp /tmp/honeyspeak_desug.XXXXXX.hny)"
      if "$dbin" --desugar "$prog" "$tmp_ds" >/dev/null 2>&1; then
        run_src="$tmp_ds"
      else
        "$dbin" --diag "$prog" "$prog" >&2 || true
        rm -f "$tmp_ds"
        return 1
      fi
    fi
    local cache_dir="/tmp/honeyspeak_cache_${UID}"
    mkdir -p "$cache_dir"
    local stamp prog_sha sig elf
    hs_ensure_src_stamp
    stamp="$_HS_SRC_STAMP_CACHE"
    prog_sha="$(sha256sum "$run_src" | awk '{print $1}')"
    sig="$(printf '%s\n%s\n%s\n' "$stamp" "$prog_sha" "$allow_u" | sha256sum | awk '{print substr($1,1,16)}')"
    elf="$cache_dir/native_${sig}.elf"
    if [[ ! -x "$elf" ]]; then
      if ! hs_compile_hny_to_elf "$run_src" "$elf" "$allow_u"; then
        [[ -x "$dbin" ]] && "$dbin" --diag "$prog" "$prog" >&2 || true
        [[ -n "$tmp_ds" ]] && rm -f "$tmp_ds"
        return 1
      fi
    fi
    [[ -n "$tmp_ds" ]] && rm -f "$tmp_ds"
    [[ "${1:-}" == "--" ]] && shift
    "$elf" "$@"
    return $?
  fi
  local prog="$1"
  shift
  [ -f "$prog" ] || { echo "error: file not found: $prog" >&2; return 1; }
  local run_src="$prog" tmp_ds=""
  local dbin="${HSC_DESUGAR_BIN:-$HONEYSPEAKC_ROOT/out/hsc_desugar.elf}"
  if [[ -x "$dbin" ]] && grep -qE '(^[[:space:]]*(कार्यम्|kāryam|पृच्छ|pṛccha|उपयोगः|upayogaḥ|use[[:space:]]+")|स्थापय|sthāpaya|\blet[[:space:]]+|यदि[[:space:]]+|\byadi[[:space:]]+)' "$prog"; then
    tmp_ds="$(mktemp /tmp/honeyspeak_desug.XXXXXX.hny)"
    if "$dbin" --desugar "$prog" "$tmp_ds" >/dev/null 2>&1; then
      run_src="$tmp_ds"
    else
      "$dbin" --diag "$prog" "$prog" >&2 || true
      rm -f "$tmp_ds"
      return 1
    fi
  fi
  local merged
  merged="$(mktemp /tmp/honeyspeak_run.XXXXXX.hny)"
  local rc=0
  prepare_shaken_prog "$run_src" "$merged" && "$HNY" run "$merged" "$@" || rc=$?
  rm -f "$merged"
  [[ -n "$tmp_ds" ]] && rm -f "$tmp_ds"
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
  local target="auto" out="" verify=0 do_run=0 allow_until=0 emit_hsk="" do_resolve=0 talk_mode=0 prim_kb=""
  local -a lib_args=()
  local -a run_args=()
  while (( $# > 0 )); do
    case "$1" in
      --target|-t)   target="${2:?missing target}"; shift 2 ;;
      -o|--out)      out="${2:?missing out path}"; shift 2 ;;
      --emit-hsk)    emit_hsk="${2:?missing hsk path}"; shift 2 ;;
      --resolve)     do_resolve=1; shift ;;
      --lib-dir|-I)  lib_args+=(--lib-dir "${2:?missing dir}"); shift 2 ;;
      --talk)        talk_mode=1; shift ;;
      --prim-kb)     prim_kb="${2:?missing KB}"; shift 2 ;;
      --allow-until) allow_until=1; shift ;;
      --verify)      verify=1; shift ;;
      --run)         do_run=1; shift ;;
      --)            shift; run_args=("$@"); break ;;
      *) echo "error: compile: unknown option $1" >&2; return 1 ;;
    esac
  done
  if [[ "$target" == "auto" ]]; then
    if (( talk_mode == 1 || do_resolve == 1 )); then
      target="native"
    elif [[ "$src" == *.hsk || "$src" == *"प्रमेयम्"* || "$src" == *"खण्डनम्"* || "$src" == *"prameyam"* || "$src" == *"khaṇḍanam"* ]]; then
      target="witness"
    elif [[ -f "$src" ]] && grep -qE '^[[:space:]]*(ask|पृच्छ|pṛccha|number|crystal)[[:space:]]+' "$src"; then
      target="native"
    elif [[ "$src" == *"ask "* || "$src" == *"पृच्छ "* || "$src" == *"pṛccha "* || "$src" == *"number "* ]]; then
      target="native"
    else
      target="ir"
    fi
  fi
  case "$target" in
    native|elf|x86|शिला|śilā|यन्त्रसंकलकः|yantrasaṃkalakaḥ)
      local -a cmd=("$hsc" compile "$src")
      [[ -n "$out" ]] && cmd+=(-o "$out")
      (( do_resolve )) && cmd+=(--resolve)
      (( ${#lib_args[@]} > 0 )) && cmd+=("${lib_args[@]}")
      (( talk_mode )) && cmd+=(--talk)
      [[ -n "$prim_kb" ]] && cmd+=(--prim-kb "$prim_kb")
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

cmd_desugar() {
  local hsc
  hsc="$(find_honeyspeakc)" || { echo "error: honeyspeakc.sh not found (set HONEYSPEAKC_ROOT)" >&2; return 1; }
  "$hsc" desugar "$@"
}

cmd_resolve() {
  local hsc
  hsc="$(find_honeyspeakc)" || { echo "error: honeyspeakc.sh not found (set HONEYSPEAKC_ROOT)" >&2; return 1; }
  "$hsc" resolve "$@"
}

cmd_talk_daemon() {
  local hsc
  hsc="$(find_honeyspeakc)" || { echo "error: honeyspeakc.sh not found (set HONEYSPEAKC_ROOT)" >&2; return 1; }
  local out_bin="$ROOT/out/hs_talk_daemon.elf" build_only=0 rebuild=0
  while (( $# > 0 )); do
    case "$1" in
      -o|--out)     out_bin="${2:?missing path}"; build_only=1; rebuild=1; shift 2 ;;
      --build-only) build_only=1; rebuild=1; shift ;;
      --rebuild)    rebuild=1; shift ;;
      -h|--help)
        echo "usage: honeyspeak.sh talk-daemon [--build-only] [--rebuild] [-o out.elf]"
        echo "Builds/runs a persistent bare-metal flat-RAM Sanskrit+Epistemic --talk server (hs_sandhi, hs_sandhi_iast, hs_is_prime, hs_twelve_index)."
        return 0
        ;;
      *) echo "error: talk-daemon: unknown option $1" >&2; return 1 ;;
    esac
  done
  local stamp cur_stamp
  cur_stamp="$(hs_src_stamp)"
  stamp="${out_bin}.stamp"
  if (( rebuild == 1 )) || [[ ! -x "$out_bin" ]] || [[ "$(cat "$stamp" 2>/dev/null || true)" != "$cur_stamp" ]]; then
    local tmpd
    tmpd="$(mktemp -d /tmp/hs_talk_daemon.XXXXXX)"
    local entry='[todeva(jn(fromany("इति"), fromany("अपि"), 1)), toiast(jn(fromany("इति"), fromany("अपि"), 1))]'
    "$hsc" treeshake "$ROOT/src/unified/core.hny" "$entry" -o "$tmpd/core_min.hny" >/dev/null
    sed -i '/^ask /d' "$tmpd/core_min.hny"
    cat >> "$tmpd/core_min.hny" <<'HNYEOF'
hs_sandhi(a, b)      = todeva(jn(fromany(a), fromany(b), 1))
hs_sandhi_iast(a, b) = toiast(jn(fromany(a), fromany(b), 1))
hs_is_prime(n)       = is_prime(n)
hs_twelve_index(c)   = index(twelve(c))
HNYEOF
    mkdir -p "$(dirname "$out_bin")"
    "$hsc" compile "$tmpd/core_min.hny" --talk --allow-until -o "$out_bin" >/dev/null
    printf '%s\n' "$cur_stamp" > "$stamp"
    rm -rf "$tmpd"
  fi
  if (( build_only == 1 )); then
    printf 'HS_TALK_DAEMON_OK: out=%s bytes=%s\n' "$out_bin" "$(stat -c '%s' "$out_bin")"
    return 0
  fi
  exec "$out_bin"
}

cmd_diag() {
  local hsc
  hsc="$(find_honeyspeakc)" || { echo "error: honeyspeakc.sh not found (set HONEYSPEAKC_ROOT)" >&2; return 1; }
  "$hsc" diag "$@"
}

cmd_silicon_ast() {
  local hsc
  hsc="$(find_honeyspeakc)" || { echo "error: honeyspeakc.sh not found (set HONEYSPEAKC_ROOT)" >&2; return 1; }
  "$hsc" silicon-ast "$@"
}

cmd_check_epistemic() {
  local hsc
  hsc="$(find_honeyspeakc)" || { echo "error: honeyspeakc.sh not found (set HONEYSPEAKC_ROOT)" >&2; return 1; }
  "$hsc" check "$@"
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
Pre-compile ALL 18 core HoneySpeak CLI commands into standalone bare-metal Linux x86-64 ELFs under out/:
  out/hs_sandhi.elf    out/hs_meter.elf     out/hs_word.elf      out/hs_parse.elf
  out/hs_export.elf    out/hs_esfr.elf      out/hs_stem.elf      out/hs_mat.elf
  out/hs_next.elf      out/hs_pour_wav.elf  out/hs_wav.elf       out/hs_world_wav.elf
  out/hs_shape.elf     out/hs_world.elf     out/hs_cam.elf       out/hs_film.elf
  out/hs_crt.elf       out/hs_mover.elf
Honors HS_NATIVE=auto|1|0 (default: auto), HSC_COMPILE_BIN, HSC_TREESHAKE_BIN, and HONEYSPEAKC_ROOT.
With --verify, cross-checks all 18 native ELFs byte-for-byte (cmp -s) against stock ~/bin/hny (HS_NATIVE=0).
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

  # 11. hs_wav.elf (Sanskrit 5-sthana harmonic 16-bit PCM RIFF/WAVE, exact 2-pass peak norm)
  t0="$(date +%s%3N)"
  hs_bn_shake "$tmpd/meter_bundle.hny" \
    '[sd_wheel(0, 16), sd_pos(1), sd_sanskrit_period_c(nsa_sthana_counts(arg_str(1))), SD_MAX_AMP]' \
    "$tmpd/wav_shk.hny" || { rm -rf "$tmpd"; return 1; }
  LC_ALL=C awk '!/^[ \t]*ask[ \t]+/' "$tmpd/wav_shk.hny" > "$tmpd/wav.hny"
  cat >> "$tmpd/wav.hny" <<'HS_EOF'
hs_nat_wv_u16(bc, v) = bcat_byte(bcat_byte(bc, v mod 256), (v div 256) mod 256)
hs_nat_wv_u32(bc, v) = hs_nat_wv_u16(hs_nat_wv_u16(bc, v mod 65536), (v div 65536) mod 65536)
hs_nat_wv_hdr(bc, n, hz) = hs_nat_wv_u32(bcat_push(hs_nat_wv_u16(hs_nat_wv_u16(hs_nat_wv_u32(hs_nat_wv_u32(hs_nat_wv_u16(hs_nat_wv_u16(hs_nat_wv_u32(bcat_push(hs_nat_wv_u32(bcat_push(bc, "RIFF", 0, 4), 36 + 2 * n), "WAVEfmt ", 0, 8), 16), 1), 1), hz), 2 * hz), 2), 16), "data", 0, 4), 2 * n)
hs_nat_wv_abs(u) = u * (u > 0) - u * (u < 0)
hs_nat_wv_raw(i, c0, c1, c2, c3, c4, p0, fb) = c0 * sd_wheel(i, p0) + c1 * sd_wheel(2 * i, p0) + c2 * sd_wheel(3 * i, p0) + c3 * sd_wheel(4 * i, p0) + c4 * sd_wheel(5 * i, p0) + fb * sd_wheel(i, p0)
hs_nat_wv_p1v(buf, i, n, pk, P, v) = [buf, i + 1 + 0 * buf_set(buf, i, v), n, [pk, hs_nat_wv_abs(v)] at [hs_nat_wv_abs(v) > pk], P]
hs_nat_wv_p1s(buf, i, n, pk, P) = hs_nat_wv_p1v(buf, i, n, pk, P, hs_nat_wv_raw(i, P at [0], P at [1], P at [2], P at [3], P at [4], P at [5], P at [6]))
hs_nat_wv_p1d(buf, i, n, pk, P) = i >= n
-- choice hs_nat_wav_p1: bounded 16-bit PCM Sanskrit harmonic synthesis pass 1 (samples + peak)
hs_nat_wv_p1(n, P) = until(hs_nat_wv_p1s(buf_new(n), 0, n, 0, P), hs_nat_wv_p1d)
hs_nat_wv_scl(u, pk2) = (u > 0) * ((u * SD_MAX_AMP) div pk2) - (u < 0) * (((0 - u) * SD_MAX_AMP) div pk2)
hs_nat_wv_smp(bc, s) = hs_nat_wv_u16(bc, s + 65536 * (s < 0))
hs_nat_wv_p2s(bc, buf, i, n, pk2) = [hs_nat_wv_smp(bc, hs_nat_wv_scl(buf at [i], pk2)), buf, i + 1, n, pk2]
hs_nat_wv_p2d(bc, buf, i, n, pk2) = i >= n
-- choice hs_nat_wav_p2: bounded 16-bit PCM peak-normalization & RIFF/WAVE encode pass 2
hs_nat_wv_p2(buf, n, hz, pk) = until(hs_nat_wv_p2s(hs_nat_wv_hdr(bcat_new(44 + 2 * n), n, hz), buf, 0, n, pk + (pk == 0)), hs_nat_wv_p2d) at 0
hs_nat_wv_run(r, n, hz) = hs_nat_wv_p2(r at 0, n, hz, r at 3)
hs_nat_wv_c(c, n, hz) = hs_nat_wv_run(hs_nat_wv_p1(n, [c at [0], c at [1], c at [2], c at [3], c at [4], sd_sanskrit_period_c(c), ((c at [0]) + (c at [1]) + (c at [2]) + (c at [3]) + (c at [4])) == 0]), n, hz)
ask bytes(hs_nat_wv_c(nsa_sthana_counts(arg_str(1)), sd_pos(arg(2)), sd_pos(arg(3))))
HS_EOF
  hs_bn_compile "$tmpd/wav.hny" "$HS_NATIVE_DIR/hs_wav.elf" 1 || { rm -rf "$tmpd"; return 1; }
  t1="$(date +%s%3N)"
  sz="$(stat -c '%s' "$HS_NATIVE_DIR/hs_wav.elf")"
  total_bytes=$((total_bytes + sz))
  printf '  built out/hs_wav.elf (%s B, %s ms)\n' "$sz" "$((t1 - t0))"

  # 12. hs_world_wav.elf (all 8 bilingual Sanskrit physics-coupled world audio modes + silence fallback)
  t0="$(date +%s%3N)"
  hs_bn_shake "$bundle46" \
    '[wa_sound_id(arg_str(1)), wa_world_sample_i16(1, 0, 100, 8000, 128, 160, 440, 1)]' \
    "$tmpd/wwav_shk.hny" || { rm -rf "$tmpd"; return 1; }
  LC_ALL=C awk '!/^[ \t]*ask[ \t]+/' "$tmpd/wwav_shk.hny" > "$tmpd/wwav.hny"
  cat >> "$tmpd/wwav.hny" <<'HS_EOF'
hs_nat_ww_u16(bc, v) = bcat_byte(bcat_byte(bc, v mod 256), (v div 256) mod 256)
hs_nat_ww_u32(bc, v) = hs_nat_ww_u16(hs_nat_ww_u16(bc, v mod 65536), (v div 65536) mod 65536)
hs_nat_ww_hdr(bc, n, hz) = hs_nat_ww_u32(bcat_push(hs_nat_ww_u16(hs_nat_ww_u16(hs_nat_ww_u32(hs_nat_ww_u32(hs_nat_ww_u16(hs_nat_ww_u16(hs_nat_ww_u32(bcat_push(hs_nat_ww_u32(bcat_push(bc, "RIFF", 0, 4), 36 + 2 * n), "WAVEfmt ", 0, 8), 16), 1), 1), hz), 2 * hz), 2), 16), "data", 0, 4), 2 * n)
hs_nat_ww_smp(bc, s) = hs_nat_ww_u16(bc, s + 65536 * (s < 0))
hs_nat_ww_s1(bc, i, lim, P) = [hs_nat_ww_smp(bc, wa_pour_sample_i16(i, P at [0], P at [1], P at [2], P at [3], P at [4], P at [5])), i + 1, lim, P]
hs_nat_ww_s2(bc, i, lim, P) = [hs_nat_ww_smp(bc, g_clamp((wa_helm_wave(wa_helm_phase(i, P at [1], g_top(16, P at [2]), g_clamp(P at [3], 0, g_top(16, P at [2])), g_pos(P at [4]))) * 64 * wa_env(i, P at [0], P at [1])) div 256, 0 - WA_MAX_AMP, WA_MAX_AMP)), i + 1, lim, P]
hs_nat_ww_s3(bc, i, lim, P) = [hs_nat_ww_smp(bc, g_clamp(((wa_rush(i) * 44 + wa_fizz(i) * 26 + wa_patter(i, P at [1]) * 28) * wa_env(i, P at [0], P at [1])) div 256, 0 - WA_MAX_AMP, WA_MAX_AMP)), i + 1, lim, P]
hs_nat_ww_s4(bc, i, lim, P) = [bcat_byte(bcat_byte(bc, 0), 0), i + 1, lim, P]
hs_nat_ww_s5(bc, i, lim, P) = [hs_nat_ww_smp(bc, wa_impact_sample_i16(i, P at [0], P at [1], P at [2], P at [3], P at [4])), i + 1, lim, P]
hs_nat_ww_s6(bc, i, lim, P) = [hs_nat_ww_smp(bc, wa_wind_sample_i16(i, P at [0], P at [1], P at [2])), i + 1, lim, P]
hs_nat_ww_s7(bc, i, lim, P) = [hs_nat_ww_smp(bc, wa_osc_sample_i16(i, P at [0], P at [1], P at [2], P at [3])), i + 1, lim, P]
hs_nat_ww_s8(bc, i, lim, P) = [hs_nat_ww_smp(bc, wa_samavaya_sample_i16(i, P at [0], P at [1], P at [2], P at [3], P at [4])), i + 1, lim, P]
hs_nat_ww_d(bc, i, lim, P) = i >= lim
-- choice hs_nat_ww_m1: bounded 16-bit PCM synthesis loop for world-wav mode 1 (jalanada)
hs_nat_ww_m1(bc, lim, P) = until(hs_nat_ww_s1(bc, 0, lim, P), hs_nat_ww_d) at 0
-- choice hs_nat_ww_m2: bounded 16-bit PCM synthesis loop for world-wav mode 2 (puranasvara)
hs_nat_ww_m2(bc, lim, P) = until(hs_nat_ww_s2(bc, 0, lim, P), hs_nat_ww_d) at 0
-- choice hs_nat_ww_m3: bounded 16-bit PCM synthesis loop for world-wav mode 3 (pravahadhvani)
hs_nat_ww_m3(bc, lim, P) = until(hs_nat_ww_s3(bc, 0, lim, P), hs_nat_ww_d) at 0
-- choice hs_nat_ww_m4: bounded 16-bit PCM silence loop for world-wav mode 4 / unknown
hs_nat_ww_m4(bc, lim, P) = until(hs_nat_ww_s4(bc, 0, lim, P), hs_nat_ww_d) at 0
-- choice hs_nat_ww_m5: bounded 16-bit PCM synthesis loop for world-wav mode 5 (aghata)
hs_nat_ww_m5(bc, lim, P) = until(hs_nat_ww_s5(bc, 0, lim, P), hs_nat_ww_d) at 0
-- choice hs_nat_ww_m6: bounded 16-bit PCM synthesis loop for world-wav mode 6 (pavananada)
hs_nat_ww_m6(bc, lim, P) = until(hs_nat_ww_s6(bc, 0, lim, P), hs_nat_ww_d) at 0
-- choice hs_nat_ww_m7: bounded 16-bit PCM synthesis loop for world-wav mode 7 (dolananada)
hs_nat_ww_m7(bc, lim, P) = until(hs_nat_ww_s7(bc, 0, lim, P), hs_nat_ww_d) at 0
-- choice hs_nat_ww_m8: bounded 16-bit PCM synthesis loop for world-wav mode 8 (samavaya)
hs_nat_ww_m8(bc, lim, P) = until(hs_nat_ww_s8(bc, 0, lim, P), hs_nat_ww_d) at 0
hs_nat_ww_go(mid, n, hz, P) = hs_nat_ww_m8(hs_nat_ww_m7(hs_nat_ww_m6(hs_nat_ww_m5(hs_nat_ww_m4(hs_nat_ww_m3(hs_nat_ww_m2(hs_nat_ww_m1(hs_nat_ww_hdr(bcat_new(44 + 2 * n), n, hz), n * (mid == 1), P), n * (mid == 2), P), n * (mid == 3), P), n * (((mid == 4) + (mid == 0)) > 0), P), n * (mid == 5), P), n * (mid == 6), P), n * (mid == 7), P), n * (mid == 8), P)
hs_nat_ww_main(mid, n, hz) = hs_nat_ww_go(mid, n, hz, [n, hz, arg(4), arg(5), arg(6), arg(7)])
ask bytes(hs_nat_ww_main(wa_sound_id(arg_str(1)), g_top(1, arg(2)), g_top(1, arg(3))))
HS_EOF
  hs_bn_compile "$tmpd/wwav.hny" "$HS_NATIVE_DIR/hs_world_wav.elf" 1 || { rm -rf "$tmpd"; return 1; }
  t1="$(date +%s%3N)"
  sz="$(stat -c '%s' "$HS_NATIVE_DIR/hs_world_wav.elf")"
  total_bytes=$((total_bytes + sz))
  printf '  built out/hs_world_wav.elf (%s B, %s ms)\n' "$sz" "$((t1 - t0))"

  # 13. hs_shape.elf (3D CSG solids & O(1) clock-turn ocean waves, 240x180 P6 PPM 129,615 B + 0 B unknown)
  t0="$(date +%s%3N)"
  hs_bn_shake "$bundle46" \
    '[hs_shape_id(arg_str(1)), hs_rot_ca(0), hs_rot_sa(0), hs_rot_h(0), hs_rot_x(0, 0, 1, 0, 1), hs_rot_z(0, 0, 1, 0, 1), hs_tmod(0, 120), hs_hit1(0, 0, 0), hs_hit2(0, 0, 0), hs_hit3(0, 0, 0), hs_ptx(0, 0, 0), hs_pty(0, 0, 0), hs_ptz(0, 0, 0), hs_bg(0), hs_sh_nrm(1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0), hs_wsky(0, 0), hs_wsea_at(0, 1, 0, 0, 0, 0), HS_SEA_HZ, HS_HDR]' \
    "$tmpd/shape_shk.hny" || { rm -rf "$tmpd"; return 1; }
  LC_ALL=C awk '!/^[ \t]*ask[ \t]+/' "$tmpd/shape_shk.hny" > "$tmpd/shape.hny"
  cat >> "$tmpd/shape.hny" <<'HS_EOF'
hs_nat_sh_rgb(bc, c) = bcat_byte(bcat_byte(bcat_byte(bc, (c div 65536) mod 256), (c div 256) mod 256), c mod 256)
hs_nat_sh_hit(k, x, y, z) = [0, hs_hit1(x, y, z), hs_hit2(x, y, z), hs_hit3(x, y, z)] at [k]
hs_nat_sh_cs(acc, tp, tc, k, oex, oey, oez, odx, ody, odz) = [[0, tp + 1024 * tc + 1048576] at [hs_nat_sh_hit(k, hs_ptx(oex, odx, tc), hs_pty(oey, ody, tc), hs_ptz(oez, odz, tc))], acc] at [acc > 0]
hs_nat_sh_ma(k, oex, oey, oez, odx, ody, odz) = hs_nat_sh_cs(hs_nat_sh_cs(hs_nat_sh_cs(hs_nat_sh_cs(hs_nat_sh_cs(hs_nat_sh_cs(hs_nat_sh_cs(hs_nat_sh_cs(0, 200, 216, k, oex, oey, oez, odx, ody, odz), 216, 232, k, oex, oey, oez, odx, ody, odz), 232, 248, k, oex, oey, oez, odx, ody, odz), 248, 264, k, oex, oey, oez, odx, ody, odz), 264, 280, k, oex, oey, oez, odx, ody, odz), 280, 296, k, oex, oey, oez, odx, ody, odz), 296, 312, k, oex, oey, oez, odx, ody, odz), 312, 328, k, oex, oey, oez, odx, ody, odz)
hs_nat_sh_mb(acc, k, oex, oey, oez, odx, ody, odz) = [hs_nat_sh_cs(hs_nat_sh_cs(hs_nat_sh_cs(hs_nat_sh_cs(hs_nat_sh_cs(hs_nat_sh_cs(hs_nat_sh_cs(hs_nat_sh_cs(0, 328, 344, k, oex, oey, oez, odx, ody, odz), 344, 360, k, oex, oey, oez, odx, ody, odz), 360, 376, k, oex, oey, oez, odx, ody, odz), 376, 392, k, oex, oey, oez, odx, ody, odz), 392, 408, k, oex, oey, oez, odx, ody, odz), 408, 424, k, oex, oey, oez, odx, ody, odz), 424, 440, k, oex, oey, oez, odx, ody, odz), 440, 456, k, oex, oey, oez, odx, ody, odz), acc] at [acc > 0]
hs_nat_sh_bs3(t0, t1, tm, k, oex, oey, oez, odx, ody, odz) = [tm + 1024 * t1 + 1048576, t0 + 1024 * tm + 1048576] at [hs_nat_sh_hit(k, hs_ptx(oex, odx, tm), hs_pty(oey, ody, tm), hs_ptz(oez, odz, tm))]
hs_nat_sh_bs2(t0, t1, k, oex, oey, oez, odx, ody, odz) = hs_nat_sh_bs3(t0, t1, (t0 + t1) div 2, k, oex, oey, oez, odx, ody, odz)
hs_nat_sh_bs(acc, k, oex, oey, oez, odx, ody, odz) = hs_nat_sh_bs2(acc mod 1024, (acc div 1024) mod 1024, k, oex, oey, oez, odx, ody, odz)
hs_nat_sh_shd2(k, hx, hy, hz, olx, oly, olz, thit) = hs_sh_nrm(k, hx, hy, hz, olx, oly, olz, thit, hs_nat_sh_hit(k, hx - 3, hy - 3, hz - 3), hs_nat_sh_hit(k, hx - 3, hy - 3, hz + 3), hs_nat_sh_hit(k, hx - 3, hy + 3, hz - 3), hs_nat_sh_hit(k, hx - 3, hy + 3, hz + 3), hs_nat_sh_hit(k, hx + 3, hy - 3, hz - 3), hs_nat_sh_hit(k, hx + 3, hy - 3, hz + 3), hs_nat_sh_hit(k, hx + 3, hy + 3, hz - 3), hs_nat_sh_hit(k, hx + 3, hy + 3, hz + 3))
hs_nat_sh_shd1(thit, k, oex, oey, oez, odx, ody, odz, olx, oly, olz) = hs_nat_sh_shd2(k, hs_ptx(oex, odx, thit), hs_pty(oey, ody, thit), hs_ptz(oez, odz, thit), olx, oly, olz, thit)
hs_nat_sh_hsh(acc, k, oex, oey, oez, odx, ody, odz, olx, oly, olz) = hs_nat_sh_shd1((hs_nat_sh_bs(hs_nat_sh_bs(hs_nat_sh_bs(hs_nat_sh_bs(acc, k, oex, oey, oez, odx, ody, odz), k, oex, oey, oez, odx, ody, odz), k, oex, oey, oez, odx, ody, odz), k, oex, oey, oez, odx, ody, odz) div 1024) mod 1024, k, oex, oey, oez, odx, ody, odz, olx, oly, olz)
hs_nat_sh_ev(acc, k, oex, oey, oez, odx, ody, odz, olx, oly, olz, bgy) = [bgy, hs_nat_sh_hsh(acc, k, oex, oey, oez, odx, ody, odz, olx, oly, olz)] at [acc > 0]
hs_nat_sh_ray(k, oex, oey, oez, odx, ody, odz, olx, oly, olz, bgy) = hs_nat_sh_ev(hs_nat_sh_mb(hs_nat_sh_ma(k, oex, oey, oez, odx, ody, odz), k, oex, oey, oez, odx, ody, odz), k, oex, oey, oez, odx, ody, odz, olx, oly, olz, bgy)
hs_nat_sh_cpx(x, k, oex, oey, oez, olx, oly, olz, ca, sa, h, rz0, ody, bgy) = hs_nat_sh_ray(k, oex, oey, oez, ((13 * (x - 120)) * ca - rz0 * sa) div h, ody, ((13 * (x - 120)) * sa + rz0 * ca) div h, olx, oly, olz, bgy)
hs_nat_sh_cxs(bc, x, k, oex, oey, oez, olx, oly, olz, ca, sa, h, rz0, ody, bgy) = [hs_nat_sh_rgb(bc, hs_nat_sh_cpx(x, k, oex, oey, oez, olx, oly, olz, ca, sa, h, rz0, ody, bgy)), x + 1, k, oex, oey, oez, olx, oly, olz, ca, sa, h, rz0, ody, bgy]
hs_nat_sh_cxd(bc, x, k, oex, oey, oez, olx, oly, olz, ca, sa, h, rz0, ody, bgy) = x >= 240
-- choice hs_nat_sh_crow: bounded 240-pixel CSG scanline loop
hs_nat_sh_crow(bc, y, k, oex, oey, oez, olx, oly, olz, ca, sa, h) = until(hs_nat_sh_cxs(bc, 0, k, oex, oey, oez, olx, oly, olz, ca, sa, h, 3120 + 5 * (90 - y), 12 * (90 - y) - 1300, hs_bg(y)), hs_nat_sh_cxd) at 0
hs_nat_sh_cys(bc, y, lim, k, oex, oey, oez, olx, oly, olz, ca, sa, h) = [hs_nat_sh_crow(bc, y, k, oex, oey, oez, olx, oly, olz, ca, sa, h), y + 1, lim, k, oex, oey, oez, olx, oly, olz, ca, sa, h]
hs_nat_sh_cyd(bc, y, lim, k, oex, oey, oez, olx, oly, olz, ca, sa, h) = y >= lim
-- choice hs_nat_sh_csg: bounded 180-row CSG image loop
hs_nat_sh_csg(bc, lim, k, oex, oey, oez, olx, oly, olz, ca, sa, h) = until(hs_nat_sh_cys(bc, 0, lim, k, oex, oey, oez, olx, oly, olz, ca, sa, h), hs_nat_sh_cyd) at 0
hs_nat_sh_sks(bc, x, y) = [hs_nat_sh_rgb(bc, hs_wsky(x, y)), x + 1, y]
hs_nat_sh_skd(bc, x, y) = x >= 240
-- choice hs_nat_sh_wsky: bounded 240-pixel wave-sky scanline loop
hs_nat_sh_wsky_r(bc, y) = until(hs_nat_sh_sks(bc, 0, y), hs_nat_sh_skd) at 0
hs_nat_sh_ses(bc, x, wz, t1, t2, t3) = [hs_nat_sh_rgb(bc, hs_wsea_at(((x - 120) * wz) div 160, wz, t1, t2, t3, x)), x + 1, wz, t1, t2, t3]
hs_nat_sh_sed(bc, x, wz, t1, t2, t3) = x >= 240
-- choice hs_nat_sh_wsea: bounded 240-pixel ocean-wave scanline loop
hs_nat_sh_wsea_r(bc, wz, t1, t2, t3) = until(hs_nat_sh_ses(bc, 0, wz, t1, t2, t3), hs_nat_sh_sed) at 0
hs_nat_sh_wys(bc, y, lim, t1, t2, t3) = [[hs_nat_sh_wsea_r(bc, 3600 div (y - 64), t1, t2, t3), hs_nat_sh_wsky_r(bc, y)] at [y < HS_SEA_HZ], y + 1, lim, t1, t2, t3]
hs_nat_sh_wyd(bc, y, lim, t1, t2, t3) = y >= lim
-- choice hs_nat_sh_wav: bounded 180-row ocean-wave image loop
hs_nat_sh_wav(bc, lim, t1, t2, t3) = until(hs_nat_sh_wys(bc, 0, lim, t1, t2, t3), hs_nat_sh_wyd) at 0
hs_nat_sh_go(k, ca, sa, h, t) = [bcat_new(0), [hs_nat_sh_csg(bcat_push(bcat_new(129615), HS_HDR, 0, 15), 180, k, hs_rot_x(0, 0 - 156, ca, sa, h), 65, hs_rot_z(0, 0 - 156, ca, sa, h), hs_rot_x(160, 0 - 160, ca, sa, h), 220, hs_rot_z(160, 0 - 160, ca, sa, h), ca, sa, g_top(1, h)), hs_nat_sh_wav(bcat_push(bcat_new(129615), HS_HDR, 0, 15), 180, hs_tmod(t, 120), hs_tmod(t, 84), hs_tmod(t, 60))] at [k == 4]] at [k > 0]
ask bytes(hs_nat_sh_go(hs_shape_id(arg_str(1)), hs_rot_ca(arg(2)), hs_rot_sa(arg(2)), hs_rot_h(arg(2)), arg(2)))
HS_EOF
  hs_bn_compile "$tmpd/shape.hny" "$HS_NATIVE_DIR/hs_shape.elf" 1 || { rm -rf "$tmpd"; return 1; }
  t1="$(date +%s%3N)"
  sz="$(stat -c '%s' "$HS_NATIVE_DIR/hs_shape.elf")"
  total_bytes=$((total_bytes + sz))
  printf '  built out/hs_shape.elf (%s B, %s ms)\n' "$sz" "$((t1 - t0))"

  # 14. hs_world.elf (unified physics+PBR+shadow+reflection 3D 240x180 P6 PPM, 129,615 B; short-circuit studio PBR kernel)
  t0="$(date +%s%3N)"
  hs_bn_shake "$bundle46" \
    '[wp_shape_id(arg_str(1)), wp_hit_pillar_s(0, 0, 0, 1, 1, 0, 0, 0), hs_ball(0, 0, 0, 0, 0, 0, 1), hs_block(0, 0, 0, 0, 0, 0, 1, 1, 1), hs_cyl_y(0, 0, 0, 0, 0, 0, 1, 1), hs_round_cube(0, 0, 0, 0, 0, 0, 1, 0), hs_diff(0, 0), hm_cs(0), HM_U, HM_HALF_PI, pm_mat_id(arg_str(2)), pm_cam_basis([0, 44, 0 - 110], [0, 18, 0]), pm_sun_pk([120, 190, 0 - 110]), pm_upk_a(0), pm_upk_b(0), pm_upk_c(0), pm_mat_ar_s(1), pm_mat_ag_s(1), pm_mat_ab_s(1), pm_mat_rough_s(1), pm_mat_metal_s(1), pm_mat_ior_s(1), pm_mat_er_s(1), pm_mat_eg_s(1), pm_mat_eb_s(1), pm_mat_trans_s(1), pm_sky_s(0, 0, 256, 0, 256, 0, 255, 244, 224), pm_amb_s(128, 128, 128, 0, 0, 0, 0, 256), pm_brdf_light_s(128, 128, 128, 64, 0, 384, 0, 256, 0, 0, 256, 0, 0, 256, 0, 255, 255, 255, 256), pm_pt_atten2_s(1, 1, 1, 200), pm_comb_s(0, 0, 0, 128, 128, 128, 64, 0, 384, 0, 256), pm_rgb_add_s(0, 0), pm_len16_s(0, 1, 0), wp_mpack_s(0), HS_HDR]' \
    "$tmpd/world_shk.hny" || { rm -rf "$tmpd"; return 1; }
  LC_ALL=C awk '!/^[ \t]*ask[ \t]+/' "$tmpd/world_shk.hny" > "$tmpd/world.hny"
  cat >> "$tmpd/world.hny" <<'HS_EOF'
hs_nat_wd_rgb(bc, c) = bcat_byte(bcat_byte(bcat_byte(bc, (c div 65536) mod 256), (c div 256) mod 256), c mod 256)
hs_nat_wd_bhit(k, cx, cy, cz, r, hy, hz, px, py, pz) = [0, hs_ball(px, py, pz, cx, cy, cz, r), hs_block(px, py, pz, cx - r, cy - hy, cz - hz, cx + r, cy + hy, cz + hz), hs_cyl_y(px, py, pz, cx, cz, cy - hy, cy + hy, r), hs_round_cube(px, py, pz, cx, cy, cz, r, g_pos(hz)), hs_diff(hs_round_cube(px, py, pz, cx, cy, cz, r, g_pos(hz)), hs_cyl_y(px, py, pz, cx, cz, cy - (r + 4), cy + (r + 4), r div 2)), wp_hit_pillar_s(cx, cy, cz, r, hy, px, py, pz)] at [k]
hs_nat_wd_h2(k2, x2, y2, z2, px, py, pz) = [0, hs_ball(px, py, pz, x2, y2, z2, 10)] at [k2]
hs_nat_wd_hit(k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2, px, py, pz) = [[py <= 0, 3] at [hs_nat_wd_h2(k2, x2, y2, z2, px, py, pz)], 2] at [hs_nat_wd_bhit(k1, x1, y1, z1, r1, hy1, hz1, px, py, pz)]
hs_nat_wd_c2(tp, tc, ht) = [0, tp + 1024 * tc + 1048576 * ht] at [ht > 0]
hs_nat_wd_cs(acc, tp, tc, ex, ey, ez, dx, dy, dz, k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2) = [hs_nat_wd_c2(tp, tc, hs_nat_wd_hit(k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2, ex + ((dx * tc) div 256), ey + ((dy * tc) div 256), ez + ((dz * tc) div 256))), acc] at [acc > 0]
hs_nat_wd_ma(ex, ey, ez, dx, dy, dz, k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2) = hs_nat_wd_cs(hs_nat_wd_cs(hs_nat_wd_cs(hs_nat_wd_cs(hs_nat_wd_cs(hs_nat_wd_cs(hs_nat_wd_cs(hs_nat_wd_cs(0, 2, 8, ex, ey, ez, dx, dy, dz, k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2), 8, 16, ex, ey, ez, dx, dy, dz, k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2), 16, 26, ex, ey, ez, dx, dy, dz, k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2), 26, 38, ex, ey, ez, dx, dy, dz, k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2), 38, 52, ex, ey, ez, dx, dy, dz, k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2), 52, 68, ex, ey, ez, dx, dy, dz, k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2), 68, 84, ex, ey, ez, dx, dy, dz, k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2), 84, 100, ex, ey, ez, dx, dy, dz, k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2)
hs_nat_wd_mb(acc, ex, ey, ez, dx, dy, dz, k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2) = [hs_nat_wd_cs(hs_nat_wd_cs(hs_nat_wd_cs(hs_nat_wd_cs(hs_nat_wd_cs(hs_nat_wd_cs(hs_nat_wd_cs(hs_nat_wd_cs(0, 100, 118, ex, ey, ez, dx, dy, dz, k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2), 118, 136, ex, ey, ez, dx, dy, dz, k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2), 136, 156, ex, ey, ez, dx, dy, dz, k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2), 156, 178, ex, ey, ez, dx, dy, dz, k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2), 178, 204, ex, ey, ez, dx, dy, dz, k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2), 204, 238, ex, ey, ez, dx, dy, dz, k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2), 238, 284, ex, ey, ez, dx, dy, dz, k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2), 284, 340, ex, ey, ez, dx, dy, dz, k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2), acc] at [acc > 0]
hs_nat_wd_bs4(tag, t0, t1, tm, hm) = [tm + 1024 * t1 + 1048576 * tag, t0 + 1024 * tm + 1048576 * hm] at [hm > 0]
hs_nat_wd_bs3(tag, t0, t1, tm, ex, ey, ez, dx, dy, dz, k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2) = hs_nat_wd_bs4(tag, t0, t1, tm, hs_nat_wd_hit(k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2, ex + ((dx * tm) div 256), ey + ((dy * tm) div 256), ez + ((dz * tm) div 256)))
hs_nat_wd_bs2(tag, t0, t1, ex, ey, ez, dx, dy, dz, k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2) = hs_nat_wd_bs3(tag, t0, t1, (t0 + t1) div 2, ex, ey, ez, dx, dy, dz, k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2)
hs_nat_wd_bs(acc, ex, ey, ez, dx, dy, dz, k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2) = hs_nat_wd_bs2(acc div 1048576, acc mod 1024, (acc div 1024) mod 1024, ex, ey, ez, dx, dy, dz, k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2)
hs_nat_wd_mfin(acc, ex, ey, ez, dx, dy, dz, k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2) = [0, wp_mpack_s(hs_nat_wd_bs(hs_nat_wd_bs(hs_nat_wd_bs(hs_nat_wd_bs(acc, ex, ey, ez, dx, dy, dz, k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2), ex, ey, ez, dx, dy, dz, k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2), ex, ey, ez, dx, dy, dz, k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2), ex, ey, ez, dx, dy, dz, k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2))] at [acc > 0]
hs_nat_wd_march(ex, ey, ez, dx, dy, dz, k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2) = hs_nat_wd_mfin(hs_nat_wd_mb(hs_nat_wd_ma(ex, ey, ez, dx, dy, dz, k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2), ex, ey, ez, dx, dy, dz, k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2), ex, ey, ez, dx, dy, dz, k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2)
hs_nat_wd_oc1(ts, ox, oy, oz, lx, ly, lz, k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2) = hs_nat_wd_hit(k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2, ox + ((lx * ts) div 256), oy + ((ly * ts) div 256), oz + ((lz * ts) div 256)) > 0
hs_nat_wd_o8(ox, oy, oz, lx, ly, lz, mt, k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2) = [0, hs_nat_wd_oc1(156, ox, oy, oz, lx, ly, lz, k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2)] at [156 < mt]
hs_nat_wd_o7(ox, oy, oz, lx, ly, lz, mt, k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2) = [0, [hs_nat_wd_o8(ox, oy, oz, lx, ly, lz, mt, k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2), 1] at [hs_nat_wd_oc1(112, ox, oy, oz, lx, ly, lz, k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2)]] at [112 < mt]
hs_nat_wd_o6(ox, oy, oz, lx, ly, lz, mt, k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2) = [0, [hs_nat_wd_o7(ox, oy, oz, lx, ly, lz, mt, k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2), 1] at [hs_nat_wd_oc1(80, ox, oy, oz, lx, ly, lz, k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2)]] at [80 < mt]
hs_nat_wd_o5(ox, oy, oz, lx, ly, lz, mt, k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2) = [0, [hs_nat_wd_o6(ox, oy, oz, lx, ly, lz, mt, k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2), 1] at [hs_nat_wd_oc1(56, ox, oy, oz, lx, ly, lz, k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2)]] at [56 < mt]
hs_nat_wd_o4(ox, oy, oz, lx, ly, lz, mt, k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2) = [0, [hs_nat_wd_o5(ox, oy, oz, lx, ly, lz, mt, k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2), 1] at [hs_nat_wd_oc1(38, ox, oy, oz, lx, ly, lz, k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2)]] at [38 < mt]
hs_nat_wd_o3(ox, oy, oz, lx, ly, lz, mt, k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2) = [0, [hs_nat_wd_o4(ox, oy, oz, lx, ly, lz, mt, k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2), 1] at [hs_nat_wd_oc1(24, ox, oy, oz, lx, ly, lz, k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2)]] at [24 < mt]
hs_nat_wd_o2(ox, oy, oz, lx, ly, lz, mt, k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2) = [0, [hs_nat_wd_o3(ox, oy, oz, lx, ly, lz, mt, k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2), 1] at [hs_nat_wd_oc1(14, ox, oy, oz, lx, ly, lz, k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2)]] at [14 < mt]
hs_nat_wd_occ(ox, oy, oz, lx, ly, lz, mt, k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2) = [0, [hs_nat_wd_o2(ox, oy, oz, lx, ly, lz, mt, k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2), 1] at [hs_nat_wd_oc1(6, ox, oy, oz, lx, ly, lz, k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2)]] at [6 < mt]
hs_nat_wd_shf(hx, hy, hz, nx, ny, nz, lx, ly, lz, mt, do_sh, k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2) = [256, [256, 40] at [hs_nat_wd_occ(hx + (nx div 32), hy + (ny div 32), hz + (nz div 32), lx, ly, lz, mt, k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2)]] at [do_sh > 0]
hs_nat_wd_sun(ar, ag, ab, rgh, met, ior, hx, hy, hz, nx, ny, nz, vx, vy, vz, sx, sy, sz, do_sh, k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2) = [0, pm_brdf_light_s(ar, ag, ab, rgh, met, ior, nx, ny, nz, vx, vy, vz, sx, sy, sz, 255, 244, 224, hs_nat_wd_shf(hx, hy, hz, nx, ny, nz, sx, sy, sz, 320, do_sh, k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2))] at [(nx * sx + ny * sy + nz * sz) > 0]
hs_nat_wd_pt2(ar, ag, ab, rgh, met, ior, hx, hy, hz, nx, ny, nz, vx, vy, vz, ulx, uly, ulz, ldist, lr, lg, lb, att, do_sh, k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2) = [0, pm_brdf_light_s(ar, ag, ab, rgh, met, ior, nx, ny, nz, vx, vy, vz, ulx, uly, ulz, lr, lg, lb, (att * hs_nat_wd_shf(hx, hy, hz, nx, ny, nz, ulx, uly, ulz, g_pos(ldist - 4), do_sh, k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2)) div 256)] at [(nx * ulx + ny * uly + nz * ulz) > 0]
hs_nat_wd_pt1(ar, ag, ab, rgh, met, ior, hx, hy, hz, nx, ny, nz, vx, vy, vz, dlx, dly, dlz, l16, lr, lg, lb, pint, do_sh, k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2) = hs_nat_wd_pt2(ar, ag, ab, rgh, met, ior, hx, hy, hz, nx, ny, nz, vx, vy, vz, (dlx * 4096) div l16, (dly * 4096) div l16, (dlz * 4096) div l16, l16 div 16, lr, lg, lb, pm_pt_atten2_s(dlx, dly, dlz, pint), do_sh, k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2)
hs_nat_wd_pt(ar, ag, ab, rgh, met, ior, hx, hy, hz, nx, ny, nz, vx, vy, vz, px, py, pz, lr, lg, lb, pint, do_sh, k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2) = [0, hs_nat_wd_pt1(ar, ag, ab, rgh, met, ior, hx, hy, hz, nx, ny, nz, vx, vy, vz, px - hx, py - hy, pz - hz, pm_len16_s(px - hx, py - hy, pz - hz), lr, lg, lb, pint, do_sh, k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2)] at [(nx * (px - hx) + ny * (py - hy) + nz * (pz - hz)) > 0]
hs_nat_wd_dir(ar, ag, ab, rgh, met, ior, er, eg, eb, hx, hy, hz, nx, ny, nz, vx, vy, vz, sx, sy, sz, do_sh, k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2) = pm_rgb_add_s(pm_rgb_add_s(pm_amb_s(ar, ag, ab, met, er, eg, eb, ny), hs_nat_wd_sun(ar, ag, ab, rgh, met, ior, hx, hy, hz, nx, ny, nz, vx, vy, vz, sx, sy, sz, do_sh, k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2)), pm_rgb_add_s(hs_nat_wd_pt(ar, ag, ab, rgh, met, ior, hx, hy, hz, nx, ny, nz, vx, vy, vz, 36, 42, 0 - 30, 255, 190, 110, 220, do_sh, k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2), hs_nat_wd_pt(ar, ag, ab, rgh, met, ior, hx, hy, hz, nx, ny, nz, vx, vy, vz, 0 - 42, 30, 0 - 24, 120, 190, 255, 180, do_sh, k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2)))
hs_nat_wd_bn2(rnx, rny, rnz, nl16) = [(rnx * 4096) div nl16, (rny * 4096) div nl16, (rnz * 4096) div nl16]
hs_nat_wd_bn1(rnx, rny, rnz) = hs_nat_wd_bn2(rnx, rny, rnz, pm_len16_s(rnx, rny, rnz))
hs_nat_wd_bn0(c000, c001, c010, c011, c100, c101, c110, c111) = hs_nat_wd_bn1((c000 + c001 + c010 + c011) - (c100 + c101 + c110 + c111), (c000 + c001 + c100 + c101) - (c010 + c011 + c110 + c111), (c000 + c010 + c100 + c110) - (c001 + c011 + c101 + c111))
hs_nat_wd_bnrm(kb, cx, cy, cz, rb, hyb, hzb, px, py, pz) = hs_nat_wd_bn0(hs_nat_wd_bhit(kb, cx, cy, cz, rb, hyb, hzb, px - 2, py - 2, pz - 2), hs_nat_wd_bhit(kb, cx, cy, cz, rb, hyb, hzb, px - 2, py - 2, pz + 2), hs_nat_wd_bhit(kb, cx, cy, cz, rb, hyb, hzb, px - 2, py + 2, pz - 2), hs_nat_wd_bhit(kb, cx, cy, cz, rb, hyb, hzb, px - 2, py + 2, pz + 2), hs_nat_wd_bhit(kb, cx, cy, cz, rb, hyb, hzb, px + 2, py - 2, pz - 2), hs_nat_wd_bhit(kb, cx, cy, cz, rb, hyb, hzb, px + 2, py - 2, pz + 2), hs_nat_wd_bhit(kb, cx, cy, cz, rb, hyb, hzb, px + 2, py + 2, pz - 2), hs_nat_wd_bhit(kb, cx, cy, cz, rb, hyb, hzb, px + 2, py + 2, pz + 2))
hs_nat_wd_sb_n(mid, hx, hy, hz, N, vx, vy, vz, sx, sy, sz, k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2) = hs_nat_wd_dir(pm_mat_ar_s(mid), pm_mat_ag_s(mid), pm_mat_ab_s(mid), pm_mat_rough_s(mid), pm_mat_metal_s(mid), pm_mat_ior_s(mid), pm_mat_er_s(mid), pm_mat_eg_s(mid), pm_mat_eb_s(mid), hx, hy, hz, N at [0], N at [1], N at [2], vx, vy, vz, sx, sy, sz, 0, k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2)
hs_nat_wd_sbase(tag, hx, hy, hz, dx, dy, dz, sx, sy, sz, k1, m1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2) = [pm_sky_s(dx, dy, dz, sx, sy, sz, 255, 244, 224), hs_nat_wd_dir(128, 130, 138, 224, 0, 384, 0, 0, 0, hx, hy, hz, 0, 256, 0, 0 - dx, 0 - dy, 0 - dz, sx, sy, sz, 0, k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2), hs_nat_wd_sb_n(m1, hx, hy, hz, hs_nat_wd_bnrm(k1, x1, y1, z1, r1, hy1, hz1, hx, hy, hz), 0 - dx, 0 - dy, 0 - dz, sx, sy, sz, k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2), hs_nat_wd_sb_n(11, hx, hy, hz, hs_nat_wd_bnrm(1, x2, y2, z2, 10, 10, 10, hx, hy, hz), 0 - dx, 0 - dy, 0 - dz, sx, sy, sz, k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2)] at [tag]
hs_nat_wd_sece(res, ox, oy, oz, dx, dy, dz, sx, sy, sz, k1, m1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2) = hs_nat_wd_sbase(res div 1024, ox + ((dx * (res mod 1024)) div 256), oy + ((dy * (res mod 1024)) div 256), oz + ((dz * (res mod 1024)) div 256), dx, dy, dz, sx, sy, sz, k1, m1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2)
hs_nat_wd_sec(ox, oy, oz, dx, dy, dz, sx, sy, sz, k1, m1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2) = hs_nat_wd_sece(hs_nat_wd_march(ox, oy, oz, dx, dy, dz, k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2), ox, oy, oz, dx, dy, dz, sx, sy, sz, k1, m1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2)
hs_nat_wd_rfl2(ox, oy, oz, rx0, ry0, rz0, rl16, sx, sy, sz, k1, m1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2) = hs_nat_wd_sec(ox, oy, oz, (rx0 * 4096) div rl16, (ry0 * 4096) div rl16, (rz0 * 4096) div rl16, sx, sy, sz, k1, m1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2)
hs_nat_wd_rfl1(ox, oy, oz, rx0, ry0, rz0, sx, sy, sz, k1, m1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2) = hs_nat_wd_rfl2(ox, oy, oz, rx0, ry0, rz0, pm_len16_s(rx0, ry0, rz0), sx, sy, sz, k1, m1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2)
hs_nat_wd_rfl(hx, hy, hz, dx, dy, dz, nx, ny, nz, ddn, sx, sy, sz, k1, m1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2) = hs_nat_wd_rfl1(hx + (nx div 32), hy + (ny div 32), hz + (nz div 32), dx - ((2 * ddn * nx) div 256), dy - ((2 * ddn * ny) div 256), dz - ((2 * ddn * nz) div 256), sx, sy, sz, k1, m1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2)
hs_nat_wd_tr2(tag, hx, hy, hz, tx0, ty0, tz0, tl16, sx, sy, sz, k1, m1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2) = [hs_nat_wd_sec(hx, hy, hz, (tx0 * 4096) div tl16, (ty0 * 4096) div tl16, (tz0 * 4096) div tl16, sx, sy, sz, k1 * (tag != 2), m1, x1, y1, z1, r1, hy1, hz1, k2 * (tag != 3), x2, y2, z2), g_rgb(16, 62, 92)] at [tag == 1]
hs_nat_wd_tr1(tag, hx, hy, hz, tx0, ty0, tz0, sx, sy, sz, k1, m1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2) = hs_nat_wd_tr2(tag, hx, hy, hz, tx0, ty0, tz0, pm_len16_s(tx0, ty0, tz0), sx, sy, sz, k1, m1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2)
hs_nat_wd_tr(tag, hx, hy, hz, dx, dy, dz, nx, ny, nz, ior, sx, sy, sz, k1, m1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2) = hs_nat_wd_tr1(tag, hx, hy, hz, dx - (((ior - 256) * nx) div g_top(256, ior)), dy - (((ior - 256) * ny) div g_top(256, ior)), dz - (((ior - 256) * nz) div g_top(256, ior)), sx, sy, sz, k1, m1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2)
hs_nat_wd_shm(tag, ar, ag, ab, rgh, met, ior, er, eg, eb, trn, hx, hy, hz, dx, dy, dz, nx, ny, nz, sx, sy, sz, k1, m1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2) = pm_comb_s(hs_nat_wd_dir(ar, ag, ab, rgh, met, ior, er, eg, eb, hx, hy, hz, nx, ny, nz, 0 - dx, 0 - dy, 0 - dz, sx, sy, sz, 1, k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2), hs_nat_wd_rfl(hx, hy, hz, dx, dy, dz, nx, ny, nz, (dx * nx + dy * ny + dz * nz) div 256, sx, sy, sz, k1, m1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2), [0, hs_nat_wd_tr(tag, hx, hy, hz, dx, dy, dz, nx, ny, nz, ior, sx, sy, sz, k1, m1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2)] at [trn > 0], ar, ag, ab, rgh, met, ior, trn, g_clamp((0 - (dx * nx + dy * ny + dz * nz)) div 256, 0, 256))
hs_nat_wd_shb(tag, mid, hx, hy, hz, dx, dy, dz, N, sx, sy, sz, k1, m1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2) = hs_nat_wd_shm(tag, pm_mat_ar_s(mid), pm_mat_ag_s(mid), pm_mat_ab_s(mid), pm_mat_rough_s(mid), pm_mat_metal_s(mid), pm_mat_ior_s(mid), pm_mat_er_s(mid), pm_mat_eg_s(mid), pm_mat_eb_s(mid), pm_mat_trans_s(mid), hx, hy, hz, dx, dy, dz, N at [0], N at [1], N at [2], sx, sy, sz, k1, m1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2)
hs_nat_wd_shit(tag, hx, hy, hz, dx, dy, dz, sx, sy, sz, k1, m1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2) = [pm_sky_s(dx, dy, dz, sx, sy, sz, 255, 244, 224), hs_nat_wd_shm(1, 128, 130, 138, 224, 0, 384, 0, 0, 0, 0, hx, hy, hz, dx, dy, dz, 0, 256, 0, sx, sy, sz, k1, m1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2), hs_nat_wd_shb(2, m1, hx, hy, hz, dx, dy, dz, hs_nat_wd_bnrm(k1, x1, y1, z1, r1, hy1, hz1, hx, hy, hz), sx, sy, sz, k1, m1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2), hs_nat_wd_shb(3, 11, hx, hy, hz, dx, dy, dz, hs_nat_wd_bnrm(1, x2, y2, z2, 10, 10, 10, hx, hy, hz), sx, sy, sz, k1, m1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2)] at [tag]
hs_nat_wd_pe(res, ex, ey, ez, dx, dy, dz, sx, sy, sz, k1, m1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2) = hs_nat_wd_shit(res div 1024, ex + ((dx * (res mod 1024)) div 256), ey + ((dy * (res mod 1024)) div 256), ez + ((dz * (res mod 1024)) div 256), dx, dy, dz, sx, sy, sz, k1, m1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2)
hs_nat_wd_pn(ex, ey, ez, rx0, ry0, rz0, rl16, sx, sy, sz, k1, m1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2) = hs_nat_wd_pe(hs_nat_wd_march(ex, ey, ez, (rx0 * 4096) div rl16, (ry0 * 4096) div rl16, (rz0 * 4096) div rl16, k1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2), ex, ey, ez, (rx0 * 4096) div rl16, (ry0 * 4096) div rl16, (rz0 * 4096) div rl16, sx, sy, sz, k1, m1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2)
hs_nat_wd_pdir(ex, ey, ez, rx0, ry0, rz0, sx, sy, sz, k1, m1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2) = hs_nat_wd_pn(ex, ey, ez, rx0, ry0, rz0, pm_len16_s(rx0, ry0, rz0), sx, sy, sz, k1, m1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2)
hs_nat_wd_xs(bc, x, ex, ey, ez, bx, by, bz, rx, ry, rz, sx, sy, sz, k1, m1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2) = [hs_nat_wd_rgb(bc, hs_nat_wd_pdir(ex, ey, ez, bx + ((rx * (x - 120)) div 160), by + ((ry * (x - 120)) div 160), bz + ((rz * (x - 120)) div 160), sx, sy, sz, k1, m1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2)), x + 1, ex, ey, ez, bx, by, bz, rx, ry, rz, sx, sy, sz, k1, m1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2]
hs_nat_wd_xd(bc, x, ex, ey, ez, bx, by, bz, rx, ry, rz, sx, sy, sz, k1, m1, x1, y1, z1, r1, hy1, hz1, k2, x2, y2, z2) = x >= 240
-- choice hs_nat_wd_row: bounded 240-pixel PBR world scanline loop
hs_nat_wd_row(bc, y, U) = until(hs_nat_wd_xs(bc, 0, U at [0], U at [1], U at [2], (U at [3]) + (((U at [9]) * (90 - y)) div 160), (U at [4]) + (((U at [10]) * (90 - y)) div 160), (U at [5]) + (((U at [11]) * (90 - y)) div 160), U at [6], U at [7], U at [8], U at [12], U at [13], U at [14], U at [15], U at [16], U at [17], U at [18], U at [19], U at [20], U at [21], U at [22], U at [23], U at [24], U at [25], U at [26]), hs_nat_wd_xd) at 0
hs_nat_wd_ys(bc, y, U) = [hs_nat_wd_row(bc, y, U), y + 1, U]
hs_nat_wd_yd(bc, y, U) = y >= 180
-- choice hs_nat_wd_img: bounded 180-row PBR world image loop
hs_nat_wd_img(U) = until(hs_nat_wd_ys(bcat_push(bcat_new(129615), HS_HDR, 0, 15), 0, U), hs_nat_wd_yd) at 0
hs_nat_wd_b1x_m(m) = (0 - 40) + m + (m > 80) * 2 * (80 - m)
hs_nat_wd_b1x(t) = hs_nat_wd_b1x_m((((22 + 2 * t) mod 160) + 160) mod 160)
hs_nat_wd_rd16(u) = (2 * ((2 * u * 65536 + HM_U) div (2 * HM_U)) + 65536) div 131072
hs_nat_wd_b2c(qx, qz, k) = [hs_nat_wd_rd16(qx * (k at [0]) - qz * (k at [1])), hs_nat_wd_rd16(qz * (k at [0]) + qx * (k at [1]))]
hs_nat_wd_b2b(qx, qz, w) = [[qx, qz], hs_nat_wd_b2c(qx, qz, hm_cs((w * HM_HALF_PI) div 90))] at [w != 0]
hs_nat_wd_b2g(g) = hs_nat_wd_b2b([28, 12, 0 - 28, 0 - 12] at [g div 90], [0 - 12, 28, 12, 0 - 28] at [g div 90], g mod 90)
hs_nat_wd_b2(t) = hs_nat_wd_b2g((((3 * t) mod 360) + 360) mod 360)
hs_nat_wd_u2(cb, spk, k1, m1, x1, b2) = [0, 44, 0 - 110, pm_upk_a(cb at [0]), pm_upk_b(cb at [0]), pm_upk_c(cb at [0]), pm_upk_a(cb at [1]), pm_upk_b(cb at [1]), pm_upk_c(cb at [1]), pm_upk_a(cb at [2]), pm_upk_b(cb at [2]), pm_upk_c(cb at [2]), pm_upk_a(spk), pm_upk_b(spk), pm_upk_c(spk), k1, m1, x1, 22, 0, 16, 16, 14, 1, b2 at [0], 28, b2 at [1]]
hs_nat_wd_build(shw, mid, t) = hs_nat_wd_u2(pm_cam_basis([0, 44, 0 - 110], [0, 18, 0]), pm_sun_pk([120, 190, 0 - 110]), wp_shape_id(shw), [8, mid] at [mid > 0], hs_nat_wd_b1x(t), hs_nat_wd_b2(t))
ask bytes(hs_nat_wd_img(hs_nat_wd_build(arg_str(1), pm_mat_id(arg_str(2)), arg(3))))
HS_EOF
  hs_bn_compile "$tmpd/world.hny" "$HS_NATIVE_DIR/hs_world.elf" 1 || { rm -rf "$tmpd"; return 1; }
  t1="$(date +%s%3N)"
  sz="$(stat -c '%s' "$HS_NATIVE_DIR/hs_world.elf")"
  total_bytes=$((total_bytes + sz))
  printf '  built out/hs_world.elf (%s B, %s ms)\n' "$sz" "$((t1 - t0))"

  # 15. hs_cam.elf (cinema lens presets + 4-tap thin-lens --dof, 240x180 P6 PPM 129,615 B; short-circuit optics + PBR kernel)
  t0="$(date +%s%3N)"
  hs_bn_shake "$bundle46" \
    '[hs_ball(0, 0, 0, 0, 0, 0, 1), hm_cs(0), HM_U, HM_HALF_PI, cm_lens_preset(arg_str(1), [0, 44, 0 - 110], [0, 18, 0]), cm_basis(cm_lens_preset("मध्यमः", [0, 44, 0 - 110], [0, 18, 0])), cm_focal_px_eff(cm_lens_preset("मध्यमः", [0, 44, 0 - 110], [0, 18, 0]), HS_W), cm_focal_py(cm_lens_preset("मध्यमः", [0, 44, 0 - 110], [0, 18, 0]), HS_H), cm_pk_opt1(0, 1, 1), cm_pk_opt2(1, 1, 0), cm_pk_opt3(256, 0, 0), cm_ap_radius(50, 20), cm_post_s(0, 0, 0, 256, 0), cm_avg4_rgb_s(0, 0, 0, 0), cm_dist_q8_s(0, 0, 0), cm_fkx_s(0, 0, 1), cm_fky_s(0, 0, 1), cm_fkz_s(1), cm_sin_q8_s(0), cm_cos_q8_s(0), pm_sun_pk([120, 190, 0 - 110]), pm_pk3_q10(0, 0, 0), pm_upk_a(0), pm_upk_b(0), pm_upk_c(0), pm_sky_s(0, 0, 256, 0, 256, 0, 255, 244, 224), pm_amb_s(128, 128, 128, 0, 0, 0, 0, 256), pm_brdf_light_s(128, 128, 128, 64, 0, 384, 0, 256, 0, 0, 256, 0, 0, 256, 0, 255, 255, 255, 256), pm_pt_atten2_s(1, 1, 1, 200), pm_comb_s(0, 0, 0, 128, 128, 128, 64, 0, 384, 0, 256), pm_rgb_add_s(0, 0), pm_len16_s(0, 1, 0), wp_mpack_s(0), HS_W, HS_H, HS_HDR]' \
    "$tmpd/cam_shk.hny" || { rm -rf "$tmpd"; return 1; }
  LC_ALL=C awk '!/^[ \t]*ask[ \t]+/' "$tmpd/cam_shk.hny" > "$tmpd/cam.hny"
  cat >> "$tmpd/cam.hny" <<'HS_EOF'
hs_nat_cm_rgb(bc, c) = bcat_byte(bcat_byte(bcat_byte(bc, (c div 65536) mod 256), (c div 256) mod 256), c mod 256)
hs_nat_cm_hit(x1, y1, z1, x2, y2, z2, px, py, pz) = [[py <= 0, 3] at [hs_ball(px, py, pz, x2, y2, z2, 10)], 2] at [hs_ball(px, py, pz, x1, y1, z1, 16)]
hs_nat_cm_c2(tp, tc, ht) = [0, tp + 1024 * tc + 1048576 * ht] at [ht > 0]
hs_nat_cm_cs(acc, tp, tc, ex, ey, ez, dx, dy, dz, x1, y1, z1, x2, y2, z2) = [hs_nat_cm_c2(tp, tc, hs_nat_cm_hit(x1, y1, z1, x2, y2, z2, ex + ((dx * tc) div 256), ey + ((dy * tc) div 256), ez + ((dz * tc) div 256))), acc] at [acc > 0]
hs_nat_cm_ma(ex, ey, ez, dx, dy, dz, x1, y1, z1, x2, y2, z2) = hs_nat_cm_cs(hs_nat_cm_cs(hs_nat_cm_cs(hs_nat_cm_cs(hs_nat_cm_cs(hs_nat_cm_cs(hs_nat_cm_cs(hs_nat_cm_cs(0, 2, 8, ex, ey, ez, dx, dy, dz, x1, y1, z1, x2, y2, z2), 8, 16, ex, ey, ez, dx, dy, dz, x1, y1, z1, x2, y2, z2), 16, 26, ex, ey, ez, dx, dy, dz, x1, y1, z1, x2, y2, z2), 26, 38, ex, ey, ez, dx, dy, dz, x1, y1, z1, x2, y2, z2), 38, 52, ex, ey, ez, dx, dy, dz, x1, y1, z1, x2, y2, z2), 52, 68, ex, ey, ez, dx, dy, dz, x1, y1, z1, x2, y2, z2), 68, 84, ex, ey, ez, dx, dy, dz, x1, y1, z1, x2, y2, z2), 84, 100, ex, ey, ez, dx, dy, dz, x1, y1, z1, x2, y2, z2)
hs_nat_cm_mb(acc, ex, ey, ez, dx, dy, dz, x1, y1, z1, x2, y2, z2) = [hs_nat_cm_cs(hs_nat_cm_cs(hs_nat_cm_cs(hs_nat_cm_cs(hs_nat_cm_cs(hs_nat_cm_cs(hs_nat_cm_cs(hs_nat_cm_cs(0, 100, 118, ex, ey, ez, dx, dy, dz, x1, y1, z1, x2, y2, z2), 118, 136, ex, ey, ez, dx, dy, dz, x1, y1, z1, x2, y2, z2), 136, 156, ex, ey, ez, dx, dy, dz, x1, y1, z1, x2, y2, z2), 156, 178, ex, ey, ez, dx, dy, dz, x1, y1, z1, x2, y2, z2), 178, 204, ex, ey, ez, dx, dy, dz, x1, y1, z1, x2, y2, z2), 204, 238, ex, ey, ez, dx, dy, dz, x1, y1, z1, x2, y2, z2), 238, 284, ex, ey, ez, dx, dy, dz, x1, y1, z1, x2, y2, z2), 284, 340, ex, ey, ez, dx, dy, dz, x1, y1, z1, x2, y2, z2), acc] at [acc > 0]
hs_nat_cm_bs4(tag, t0, t1, tm, hm) = [tm + 1024 * t1 + 1048576 * tag, t0 + 1024 * tm + 1048576 * hm] at [hm > 0]
hs_nat_cm_bs3(tag, t0, t1, tm, ex, ey, ez, dx, dy, dz, x1, y1, z1, x2, y2, z2) = hs_nat_cm_bs4(tag, t0, t1, tm, hs_nat_cm_hit(x1, y1, z1, x2, y2, z2, ex + ((dx * tm) div 256), ey + ((dy * tm) div 256), ez + ((dz * tm) div 256)))
hs_nat_cm_bs2(tag, t0, t1, ex, ey, ez, dx, dy, dz, x1, y1, z1, x2, y2, z2) = hs_nat_cm_bs3(tag, t0, t1, (t0 + t1) div 2, ex, ey, ez, dx, dy, dz, x1, y1, z1, x2, y2, z2)
hs_nat_cm_bs(acc, ex, ey, ez, dx, dy, dz, x1, y1, z1, x2, y2, z2) = hs_nat_cm_bs2(acc div 1048576, acc mod 1024, (acc div 1024) mod 1024, ex, ey, ez, dx, dy, dz, x1, y1, z1, x2, y2, z2)
hs_nat_cm_mfin(acc, ex, ey, ez, dx, dy, dz, x1, y1, z1, x2, y2, z2) = [0, wp_mpack_s(hs_nat_cm_bs(hs_nat_cm_bs(hs_nat_cm_bs(hs_nat_cm_bs(acc, ex, ey, ez, dx, dy, dz, x1, y1, z1, x2, y2, z2), ex, ey, ez, dx, dy, dz, x1, y1, z1, x2, y2, z2), ex, ey, ez, dx, dy, dz, x1, y1, z1, x2, y2, z2), ex, ey, ez, dx, dy, dz, x1, y1, z1, x2, y2, z2))] at [acc > 0]
hs_nat_cm_march(ex, ey, ez, dx, dy, dz, x1, y1, z1, x2, y2, z2) = hs_nat_cm_mfin(hs_nat_cm_mb(hs_nat_cm_ma(ex, ey, ez, dx, dy, dz, x1, y1, z1, x2, y2, z2), ex, ey, ez, dx, dy, dz, x1, y1, z1, x2, y2, z2), ex, ey, ez, dx, dy, dz, x1, y1, z1, x2, y2, z2)
hs_nat_cm_oc1(ts, ox, oy, oz, lx, ly, lz, x1, y1, z1, x2, y2, z2) = hs_nat_cm_hit(x1, y1, z1, x2, y2, z2, ox + ((lx * ts) div 256), oy + ((ly * ts) div 256), oz + ((lz * ts) div 256)) > 0
hs_nat_cm_o8(ox, oy, oz, lx, ly, lz, mt, x1, y1, z1, x2, y2, z2) = [0, hs_nat_cm_oc1(156, ox, oy, oz, lx, ly, lz, x1, y1, z1, x2, y2, z2)] at [156 < mt]
hs_nat_cm_o7(ox, oy, oz, lx, ly, lz, mt, x1, y1, z1, x2, y2, z2) = [0, [hs_nat_cm_o8(ox, oy, oz, lx, ly, lz, mt, x1, y1, z1, x2, y2, z2), 1] at [hs_nat_cm_oc1(112, ox, oy, oz, lx, ly, lz, x1, y1, z1, x2, y2, z2)]] at [112 < mt]
hs_nat_cm_o6(ox, oy, oz, lx, ly, lz, mt, x1, y1, z1, x2, y2, z2) = [0, [hs_nat_cm_o7(ox, oy, oz, lx, ly, lz, mt, x1, y1, z1, x2, y2, z2), 1] at [hs_nat_cm_oc1(80, ox, oy, oz, lx, ly, lz, x1, y1, z1, x2, y2, z2)]] at [80 < mt]
hs_nat_cm_o5(ox, oy, oz, lx, ly, lz, mt, x1, y1, z1, x2, y2, z2) = [0, [hs_nat_cm_o6(ox, oy, oz, lx, ly, lz, mt, x1, y1, z1, x2, y2, z2), 1] at [hs_nat_cm_oc1(56, ox, oy, oz, lx, ly, lz, x1, y1, z1, x2, y2, z2)]] at [56 < mt]
hs_nat_cm_o4(ox, oy, oz, lx, ly, lz, mt, x1, y1, z1, x2, y2, z2) = [0, [hs_nat_cm_o5(ox, oy, oz, lx, ly, lz, mt, x1, y1, z1, x2, y2, z2), 1] at [hs_nat_cm_oc1(38, ox, oy, oz, lx, ly, lz, x1, y1, z1, x2, y2, z2)]] at [38 < mt]
hs_nat_cm_o3(ox, oy, oz, lx, ly, lz, mt, x1, y1, z1, x2, y2, z2) = [0, [hs_nat_cm_o4(ox, oy, oz, lx, ly, lz, mt, x1, y1, z1, x2, y2, z2), 1] at [hs_nat_cm_oc1(24, ox, oy, oz, lx, ly, lz, x1, y1, z1, x2, y2, z2)]] at [24 < mt]
hs_nat_cm_o2(ox, oy, oz, lx, ly, lz, mt, x1, y1, z1, x2, y2, z2) = [0, [hs_nat_cm_o3(ox, oy, oz, lx, ly, lz, mt, x1, y1, z1, x2, y2, z2), 1] at [hs_nat_cm_oc1(14, ox, oy, oz, lx, ly, lz, x1, y1, z1, x2, y2, z2)]] at [14 < mt]
hs_nat_cm_occ(ox, oy, oz, lx, ly, lz, mt, x1, y1, z1, x2, y2, z2) = [0, [hs_nat_cm_o2(ox, oy, oz, lx, ly, lz, mt, x1, y1, z1, x2, y2, z2), 1] at [hs_nat_cm_oc1(6, ox, oy, oz, lx, ly, lz, x1, y1, z1, x2, y2, z2)]] at [6 < mt]
hs_nat_cm_shf(hx, hy, hz, nx, ny, nz, lx, ly, lz, mt, do_sh, x1, y1, z1, x2, y2, z2) = [256, [256, 40] at [hs_nat_cm_occ(hx + (nx div 32), hy + (ny div 32), hz + (nz div 32), lx, ly, lz, mt, x1, y1, z1, x2, y2, z2)]] at [do_sh > 0]
hs_nat_cm_sun(ar, ag, ab, rgh, met, ior, hx, hy, hz, nx, ny, nz, vx, vy, vz, sx, sy, sz, do_sh, x1, y1, z1, x2, y2, z2) = [0, pm_brdf_light_s(ar, ag, ab, rgh, met, ior, nx, ny, nz, vx, vy, vz, sx, sy, sz, 255, 244, 224, hs_nat_cm_shf(hx, hy, hz, nx, ny, nz, sx, sy, sz, 320, do_sh, x1, y1, z1, x2, y2, z2))] at [(nx * sx + ny * sy + nz * sz) > 0]
hs_nat_cm_pt2(ar, ag, ab, rgh, met, ior, hx, hy, hz, nx, ny, nz, vx, vy, vz, ulx, uly, ulz, ldist, lr, lg, lb, att, do_sh, x1, y1, z1, x2, y2, z2) = [0, pm_brdf_light_s(ar, ag, ab, rgh, met, ior, nx, ny, nz, vx, vy, vz, ulx, uly, ulz, lr, lg, lb, (att * hs_nat_cm_shf(hx, hy, hz, nx, ny, nz, ulx, uly, ulz, g_pos(ldist - 4), do_sh, x1, y1, z1, x2, y2, z2)) div 256)] at [(nx * ulx + ny * uly + nz * ulz) > 0]
hs_nat_cm_pt1(ar, ag, ab, rgh, met, ior, hx, hy, hz, nx, ny, nz, vx, vy, vz, dlx, dly, dlz, l16, lr, lg, lb, pint, do_sh, x1, y1, z1, x2, y2, z2) = hs_nat_cm_pt2(ar, ag, ab, rgh, met, ior, hx, hy, hz, nx, ny, nz, vx, vy, vz, (dlx * 4096) div l16, (dly * 4096) div l16, (dlz * 4096) div l16, l16 div 16, lr, lg, lb, pm_pt_atten2_s(dlx, dly, dlz, pint), do_sh, x1, y1, z1, x2, y2, z2)
hs_nat_cm_pt(ar, ag, ab, rgh, met, ior, hx, hy, hz, nx, ny, nz, vx, vy, vz, px, py, pz, lr, lg, lb, pint, do_sh, x1, y1, z1, x2, y2, z2) = [0, hs_nat_cm_pt1(ar, ag, ab, rgh, met, ior, hx, hy, hz, nx, ny, nz, vx, vy, vz, px - hx, py - hy, pz - hz, pm_len16_s(px - hx, py - hy, pz - hz), lr, lg, lb, pint, do_sh, x1, y1, z1, x2, y2, z2)] at [(nx * (px - hx) + ny * (py - hy) + nz * (pz - hz)) > 0]
hs_nat_cm_dir(ar, ag, ab, rgh, met, ior, er, eg, eb, hx, hy, hz, nx, ny, nz, vx, vy, vz, sx, sy, sz, do_sh, x1, y1, z1, x2, y2, z2) = pm_rgb_add_s(pm_rgb_add_s(pm_amb_s(ar, ag, ab, met, er, eg, eb, ny), hs_nat_cm_sun(ar, ag, ab, rgh, met, ior, hx, hy, hz, nx, ny, nz, vx, vy, vz, sx, sy, sz, do_sh, x1, y1, z1, x2, y2, z2)), pm_rgb_add_s(hs_nat_cm_pt(ar, ag, ab, rgh, met, ior, hx, hy, hz, nx, ny, nz, vx, vy, vz, 36, 42, 0 - 30, 255, 190, 110, 220, do_sh, x1, y1, z1, x2, y2, z2), hs_nat_cm_pt(ar, ag, ab, rgh, met, ior, hx, hy, hz, nx, ny, nz, vx, vy, vz, 0 - 42, 30, 0 - 24, 120, 190, 255, 180, do_sh, x1, y1, z1, x2, y2, z2)))
hs_nat_cm_bn2(rnx, rny, rnz, nl16) = [(rnx * 4096) div nl16, (rny * 4096) div nl16, (rnz * 4096) div nl16]
hs_nat_cm_bn1(rnx, rny, rnz) = hs_nat_cm_bn2(rnx, rny, rnz, pm_len16_s(rnx, rny, rnz))
hs_nat_cm_bn0(c000, c001, c010, c011, c100, c101, c110, c111) = hs_nat_cm_bn1((c000 + c001 + c010 + c011) - (c100 + c101 + c110 + c111), (c000 + c001 + c100 + c101) - (c010 + c011 + c110 + c111), (c000 + c010 + c100 + c110) - (c001 + c011 + c101 + c111))
hs_nat_cm_snrm(cx, cy, cz, r, px, py, pz) = hs_nat_cm_bn0(hs_ball(px - 2, py - 2, pz - 2, cx, cy, cz, r), hs_ball(px - 2, py - 2, pz + 2, cx, cy, cz, r), hs_ball(px - 2, py + 2, pz - 2, cx, cy, cz, r), hs_ball(px - 2, py + 2, pz + 2, cx, cy, cz, r), hs_ball(px + 2, py - 2, pz - 2, cx, cy, cz, r), hs_ball(px + 2, py - 2, pz + 2, cx, cy, cz, r), hs_ball(px + 2, py + 2, pz - 2, cx, cy, cz, r), hs_ball(px + 2, py + 2, pz + 2, cx, cy, cz, r))
hs_nat_cm_sb_n(ar, ag, ab, rgh, met, ior, er, eg, eb, hx, hy, hz, N, vx, vy, vz, sx, sy, sz, x1, y1, z1, x2, y2, z2) = hs_nat_cm_dir(ar, ag, ab, rgh, met, ior, er, eg, eb, hx, hy, hz, N at [0], N at [1], N at [2], vx, vy, vz, sx, sy, sz, 0, x1, y1, z1, x2, y2, z2)
hs_nat_cm_sbase(tag, hx, hy, hz, dx, dy, dz, sx, sy, sz, x1, y1, z1, x2, y2, z2) = [pm_sky_s(dx, dy, dz, sx, sy, sz, 255, 244, 224), hs_nat_cm_dir(128, 130, 138, 224, 0, 384, 0, 0, 0, hx, hy, hz, 0, 256, 0, 0 - dx, 0 - dy, 0 - dz, sx, sy, sz, 0, x1, y1, z1, x2, y2, z2), hs_nat_cm_sb_n(248, 200, 72, 48, 256, 256, 0, 0, 0, hx, hy, hz, hs_nat_cm_snrm(x1, y1, z1, 16, hx, hy, hz), 0 - dx, 0 - dy, 0 - dz, sx, sy, sz, x1, y1, z1, x2, y2, z2), hs_nat_cm_sb_n(255, 140, 42, 180, 0, 256, 255, 160, 48, hx, hy, hz, hs_nat_cm_snrm(x2, y2, z2, 10, hx, hy, hz), 0 - dx, 0 - dy, 0 - dz, sx, sy, sz, x1, y1, z1, x2, y2, z2)] at [tag]
hs_nat_cm_sece(res, ox, oy, oz, dx, dy, dz, sx, sy, sz, x1, y1, z1, x2, y2, z2) = hs_nat_cm_sbase(res div 1024, ox + ((dx * (res mod 1024)) div 256), oy + ((dy * (res mod 1024)) div 256), oz + ((dz * (res mod 1024)) div 256), dx, dy, dz, sx, sy, sz, x1, y1, z1, x2, y2, z2)
hs_nat_cm_sec(ox, oy, oz, dx, dy, dz, sx, sy, sz, x1, y1, z1, x2, y2, z2) = hs_nat_cm_sece(hs_nat_cm_march(ox, oy, oz, dx, dy, dz, x1, y1, z1, x2, y2, z2), ox, oy, oz, dx, dy, dz, sx, sy, sz, x1, y1, z1, x2, y2, z2)
hs_nat_cm_rfl2(ox, oy, oz, rx0, ry0, rz0, rl16, sx, sy, sz, x1, y1, z1, x2, y2, z2) = hs_nat_cm_sec(ox, oy, oz, (rx0 * 4096) div rl16, (ry0 * 4096) div rl16, (rz0 * 4096) div rl16, sx, sy, sz, x1, y1, z1, x2, y2, z2)
hs_nat_cm_rfl1(ox, oy, oz, rx0, ry0, rz0, sx, sy, sz, x1, y1, z1, x2, y2, z2) = hs_nat_cm_rfl2(ox, oy, oz, rx0, ry0, rz0, pm_len16_s(rx0, ry0, rz0), sx, sy, sz, x1, y1, z1, x2, y2, z2)
hs_nat_cm_rfl(hx, hy, hz, dx, dy, dz, nx, ny, nz, ddn, sx, sy, sz, x1, y1, z1, x2, y2, z2) = hs_nat_cm_rfl1(hx + (nx div 32), hy + (ny div 32), hz + (nz div 32), dx - ((2 * ddn * nx) div 256), dy - ((2 * ddn * ny) div 256), dz - ((2 * ddn * nz) div 256), sx, sy, sz, x1, y1, z1, x2, y2, z2)
hs_nat_cm_shm(ar, ag, ab, rgh, met, ior, er, eg, eb, hx, hy, hz, dx, dy, dz, nx, ny, nz, sx, sy, sz, x1, y1, z1, x2, y2, z2) = pm_comb_s(hs_nat_cm_dir(ar, ag, ab, rgh, met, ior, er, eg, eb, hx, hy, hz, nx, ny, nz, 0 - dx, 0 - dy, 0 - dz, sx, sy, sz, 1, x1, y1, z1, x2, y2, z2), hs_nat_cm_rfl(hx, hy, hz, dx, dy, dz, nx, ny, nz, (dx * nx + dy * ny + dz * nz) div 256, sx, sy, sz, x1, y1, z1, x2, y2, z2), 0, ar, ag, ab, rgh, met, ior, 0, g_clamp((0 - (dx * nx + dy * ny + dz * nz)) div 256, 0, 256))
hs_nat_cm_shb(ar, ag, ab, rgh, met, ior, er, eg, eb, hx, hy, hz, dx, dy, dz, N, sx, sy, sz, x1, y1, z1, x2, y2, z2) = hs_nat_cm_shm(ar, ag, ab, rgh, met, ior, er, eg, eb, hx, hy, hz, dx, dy, dz, N at [0], N at [1], N at [2], sx, sy, sz, x1, y1, z1, x2, y2, z2)
hs_nat_cm_shit(tag, hx, hy, hz, dx, dy, dz, sx, sy, sz, x1, y1, z1, x2, y2, z2) = [pm_sky_s(dx, dy, dz, sx, sy, sz, 255, 244, 224), hs_nat_cm_shm(128, 130, 138, 224, 0, 384, 0, 0, 0, hx, hy, hz, dx, dy, dz, 0, 256, 0, sx, sy, sz, x1, y1, z1, x2, y2, z2), hs_nat_cm_shb(248, 200, 72, 48, 256, 256, 0, 0, 0, hx, hy, hz, dx, dy, dz, hs_nat_cm_snrm(x1, y1, z1, 16, hx, hy, hz), sx, sy, sz, x1, y1, z1, x2, y2, z2), hs_nat_cm_shb(255, 140, 42, 180, 0, 256, 255, 160, 48, hx, hy, hz, dx, dy, dz, hs_nat_cm_snrm(x2, y2, z2, 10, hx, hy, hz), sx, sy, sz, x1, y1, z1, x2, y2, z2)] at [tag]
hs_nat_cm_pe(res, ex, ey, ez, dx, dy, dz, sx, sy, sz, x1, y1, z1, x2, y2, z2) = hs_nat_cm_shit(res div 1024, ex + ((dx * (res mod 1024)) div 256), ey + ((dy * (res mod 1024)) div 256), ez + ((dz * (res mod 1024)) div 256), dx, dy, dz, sx, sy, sz, x1, y1, z1, x2, y2, z2)
hs_nat_cm_pn(ex, ey, ez, rx0, ry0, rz0, rl16, sx, sy, sz, x1, y1, z1, x2, y2, z2) = hs_nat_cm_pe(hs_nat_cm_march(ex, ey, ez, (rx0 * 4096) div rl16, (ry0 * 4096) div rl16, (rz0 * 4096) div rl16, x1, y1, z1, x2, y2, z2), ex, ey, ez, (rx0 * 4096) div rl16, (ry0 * 4096) div rl16, (rz0 * 4096) div rl16, sx, sy, sz, x1, y1, z1, x2, y2, z2)
hs_nat_cm_pdir(ex, ey, ez, rx0, ry0, rz0, sx, sy, sz, x1, y1, z1, x2, y2, z2) = hs_nat_cm_pn(ex, ey, ez, rx0, ry0, rz0, pm_len16_s(rx0, ry0, rz0), sx, sy, sz, x1, y1, z1, x2, y2, z2)
hs_nat_cm_fk(pxd, pyd, r) = [cm_fkx_s(pxd, pyd, r), cm_fky_s(pxd, pyd, r), cm_fkz_s(r)]
hs_nat_cm_f0(pxd, pyd) = hs_nat_cm_fk(pxd, pyd, g_root(pxd * pxd + pyd * pyd, g_abs(pxd) + g_abs(pyd)))
hs_nat_cm_vr(cy, sy, ax) = [(cy * cm_sin_q8_s(ax)) div 16, 16 * sy, (cy * cm_cos_q8_s(ax)) div 16]
hs_nat_cm_kxyz(pk, px, py, dq, fpx, fpy) = [[(px * dq * 16) div fpx, (py * dq * 16) div fpy, 4096], [0, 0, 4096], hs_nat_cm_f0((px * dq) div 256, (py * dq) div 256), hs_nat_cm_vr(cm_cos_q8_s((py * 256) div 90), cm_sin_q8_s((py * 256) div 90), (px * 512) div 120), [(px * dq * 16) div fpx, (py * dq * 16) div fpy, 4096]] at [pk]
hs_nat_cm_np2(K, ox, oy, oz, u_q8, v_q8, ev_q8, vig_q8, fx, fy, fz, rx, ry, rz, ux, uy, uz, sx, sy, sz, x1, y1, z1, x2, y2, z2) = cm_post_s(hs_nat_cm_pdir(ox, oy, oz, (rx * (K at [0]) + ux * (K at [1]) + fx * (K at [2])) div 1024, (ry * (K at [0]) + uy * (K at [1]) + fy * (K at [2])) div 1024, (rz * (K at [0]) + uz * (K at [1]) + fz * (K at [2])) div 1024, sx, sy, sz, x1, y1, z1, x2, y2, z2), u_q8, v_q8, ev_q8, vig_q8)
hs_nat_cm_np1(px, py, u_q8, v_q8, dq, pk, fpx, fpy, ow, oh, ev_q8, vig_q8, ex, ey, ez, fx, fy, fz, rx, ry, rz, ux, uy, uz, sx, sy, sz, x1, y1, z1, x2, y2, z2) = hs_nat_cm_np2(hs_nat_cm_kxyz(pk, px, py, dq, fpx, fpy), [ex, ex + ((rx * ((px * dq * ow) div 30720) + ux * ((py * dq * oh) div 23040)) div 256)] at [pk == 1], [ey, ey + ((ry * ((px * dq * ow) div 30720) + uy * ((py * dq * oh) div 23040)) div 256)] at [pk == 1], [ez, ez + ((rz * ((px * dq * ow) div 30720) + uz * ((py * dq * oh) div 23040)) div 256)] at [pk == 1], u_q8, v_q8, ev_q8, vig_q8, fx, fy, fz, rx, ry, rz, ux, uy, uz, sx, sy, sz, x1, y1, z1, x2, y2, z2)
hs_nat_cm_npx(x, py, v_q8, pk, fpx, fpy, ow, oh, k1q, ev_q8, vig_q8, ex, ey, ez, fx, fy, fz, rx, ry, rz, ux, uy, uz, sx, sy, sz, x1, y1, z1, x2, y2, z2) = hs_nat_cm_np1(x - 120, py, ((x - 120) * 256) div 120, v_q8, [cm_dist_q8_s(((x - 120) * 256) div 120, v_q8, k1q), 256] at [k1q == 0], pk, fpx, fpy, ow, oh, ev_q8, vig_q8, ex, ey, ez, fx, fy, fz, rx, ry, rz, ux, uy, uz, sx, sy, sz, x1, y1, z1, x2, y2, z2)
hs_nat_cm_dtap(ox, oy, oz, pfx, pfy, pfz, rx, ry, rz, ux, uy, uz, ap_r, tu, tv, sx, sy, sz, x1, y1, z1, x2, y2, z2) = hs_nat_cm_pdir(ox + ((((rx * tu + ux * tv) div 256) * ap_r) div 256), oy + ((((ry * tu + uy * tv) div 256) * ap_r) div 256), oz + ((((rz * tu + uz * tv) div 256) * ap_r) div 256), (pfx - (ox + ((((rx * tu + ux * tv) div 256) * ap_r) div 256))) * 4, (pfy - (oy + ((((ry * tu + uy * tv) div 256) * ap_r) div 256))) * 4, (pfz - (oz + ((((rz * tu + uz * tv) div 256) * ap_r) div 256))) * 4, sx, sy, sz, x1, y1, z1, x2, y2, z2)
hs_nat_cm_dpf(ox, oy, oz, pfx, pfy, pfz, rx, ry, rz, ux, uy, uz, ap_r, u_q8, v_q8, ev_q8, vig_q8, sx, sy, sz, x1, y1, z1, x2, y2, z2) = cm_post_s(cm_avg4_rgb_s(hs_nat_cm_dtap(ox, oy, oz, pfx, pfy, pfz, rx, ry, rz, ux, uy, uz, ap_r, 236, 98, sx, sy, sz, x1, y1, z1, x2, y2, z2), hs_nat_cm_dtap(ox, oy, oz, pfx, pfy, pfz, rx, ry, rz, ux, uy, uz, ap_r, 0 - 98, 236, sx, sy, sz, x1, y1, z1, x2, y2, z2), hs_nat_cm_dtap(ox, oy, oz, pfx, pfy, pfz, rx, ry, rz, ux, uy, uz, ap_r, 0 - 236, 0 - 98, sx, sy, sz, x1, y1, z1, x2, y2, z2), hs_nat_cm_dtap(ox, oy, oz, pfx, pfy, pfz, rx, ry, rz, ux, uy, uz, ap_r, 98, 0 - 236, sx, sy, sz, x1, y1, z1, x2, y2, z2)), u_q8, v_q8, ev_q8, vig_q8)
hs_nat_cm_dnrm(ox, oy, oz, dx, dy, dz, dl16, foc, rx, ry, rz, ux, uy, uz, ap_r, u_q8, v_q8, ev_q8, vig_q8, sx, sy, sz, x1, y1, z1, x2, y2, z2) = hs_nat_cm_dpf(ox, oy, oz, ox + ((((dx * 4096) div dl16) * foc) div 256), oy + ((((dy * 4096) div dl16) * foc) div 256), oz + ((((dz * 4096) div dl16) * foc) div 256), rx, ry, rz, ux, uy, uz, ap_r, u_q8, v_q8, ev_q8, vig_q8, sx, sy, sz, x1, y1, z1, x2, y2, z2)
hs_nat_cm_ddir(ox, oy, oz, dx, dy, dz, foc, rx, ry, rz, ux, uy, uz, ap_r, u_q8, v_q8, ev_q8, vig_q8, sx, sy, sz, x1, y1, z1, x2, y2, z2) = hs_nat_cm_dnrm(ox, oy, oz, dx, dy, dz, pm_len16_s(dx, dy, dz), foc, rx, ry, rz, ux, uy, uz, ap_r, u_q8, v_q8, ev_q8, vig_q8, sx, sy, sz, x1, y1, z1, x2, y2, z2)
hs_nat_cm_dp2(K, ox, oy, oz, u_q8, v_q8, ev_q8, vig_q8, ap_r, foc, fx, fy, fz, rx, ry, rz, ux, uy, uz, sx, sy, sz, x1, y1, z1, x2, y2, z2) = hs_nat_cm_ddir(ox, oy, oz, (rx * (K at [0]) + ux * (K at [1]) + fx * (K at [2])) div 1024, (ry * (K at [0]) + uy * (K at [1]) + fy * (K at [2])) div 1024, (rz * (K at [0]) + uz * (K at [1]) + fz * (K at [2])) div 1024, foc, rx, ry, rz, ux, uy, uz, ap_r, u_q8, v_q8, ev_q8, vig_q8, sx, sy, sz, x1, y1, z1, x2, y2, z2)
hs_nat_cm_dp1(px, py, u_q8, v_q8, dq, pk, fpx, fpy, ow, oh, ev_q8, vig_q8, ap_r, foc, ex, ey, ez, fx, fy, fz, rx, ry, rz, ux, uy, uz, sx, sy, sz, x1, y1, z1, x2, y2, z2) = hs_nat_cm_dp2(hs_nat_cm_kxyz(pk, px, py, dq, fpx, fpy), [ex, ex + ((rx * ((px * dq * ow) div 30720) + ux * ((py * dq * oh) div 23040)) div 256)] at [pk == 1], [ey, ey + ((ry * ((px * dq * ow) div 30720) + uy * ((py * dq * oh) div 23040)) div 256)] at [pk == 1], [ez, ez + ((rz * ((px * dq * ow) div 30720) + uz * ((py * dq * oh) div 23040)) div 256)] at [pk == 1], u_q8, v_q8, ev_q8, vig_q8, ap_r, foc, fx, fy, fz, rx, ry, rz, ux, uy, uz, sx, sy, sz, x1, y1, z1, x2, y2, z2)
hs_nat_cm_dpx(x, py, v_q8, pk, fpx, fpy, ow, oh, k1q, ev_q8, vig_q8, ap_r, foc, ex, ey, ez, fx, fy, fz, rx, ry, rz, ux, uy, uz, sx, sy, sz, x1, y1, z1, x2, y2, z2) = hs_nat_cm_dp1(x - 120, py, ((x - 120) * 256) div 120, v_q8, [cm_dist_q8_s(((x - 120) * 256) div 120, v_q8, k1q), 256] at [k1q == 0], pk, fpx, fpy, ow, oh, ev_q8, vig_q8, ap_r, foc, ex, ey, ez, fx, fy, fz, rx, ry, rz, ux, uy, uz, sx, sy, sz, x1, y1, z1, x2, y2, z2)
hs_nat_cm_nxs(bc, x, py, v_q8, pk, fpx, fpy, ow, oh, k1q, ev_q8, vig_q8, ex, ey, ez, fx, fy, fz, rx, ry, rz, ux, uy, uz, sx, sy, sz, x1, y1, z1, x2, y2, z2) = [hs_nat_cm_rgb(bc, hs_nat_cm_npx(x, py, v_q8, pk, fpx, fpy, ow, oh, k1q, ev_q8, vig_q8, ex, ey, ez, fx, fy, fz, rx, ry, rz, ux, uy, uz, sx, sy, sz, x1, y1, z1, x2, y2, z2)), x + 1, py, v_q8, pk, fpx, fpy, ow, oh, k1q, ev_q8, vig_q8, ex, ey, ez, fx, fy, fz, rx, ry, rz, ux, uy, uz, sx, sy, sz, x1, y1, z1, x2, y2, z2]
hs_nat_cm_nxd(bc, x, py, v_q8, pk, fpx, fpy, ow, oh, k1q, ev_q8, vig_q8, ex, ey, ez, fx, fy, fz, rx, ry, rz, ux, uy, uz, sx, sy, sz, x1, y1, z1, x2, y2, z2) = x >= 240
-- choice hs_nat_cm_nrow: bounded 240-pixel cinema scanline loop
hs_nat_cm_nrow(bc, y, U) = until(hs_nat_cm_nxs(bc, 0, 90 - y, ((90 - y) * 256) div 90, U at [0], U at [1], U at [2], U at [3], U at [4], U at [5], U at [6], U at [7], U at [10], U at [11], U at [12], U at [13], U at [14], U at [15], U at [16], U at [17], U at [18], U at [19], U at [20], U at [21], U at [22], U at [23], U at [24], U at [25], U at [26], U at [27], U at [28], U at [29], U at [30]), hs_nat_cm_nxd) at 0
hs_nat_cm_dxs(bc, x, py, v_q8, pk, fpx, fpy, ow, oh, k1q, ev_q8, vig_q8, ap_r, foc, ex, ey, ez, fx, fy, fz, rx, ry, rz, ux, uy, uz, sx, sy, sz, x1, y1, z1, x2, y2, z2) = [hs_nat_cm_rgb(bc, hs_nat_cm_dpx(x, py, v_q8, pk, fpx, fpy, ow, oh, k1q, ev_q8, vig_q8, ap_r, foc, ex, ey, ez, fx, fy, fz, rx, ry, rz, ux, uy, uz, sx, sy, sz, x1, y1, z1, x2, y2, z2)), x + 1, py, v_q8, pk, fpx, fpy, ow, oh, k1q, ev_q8, vig_q8, ap_r, foc, ex, ey, ez, fx, fy, fz, rx, ry, rz, ux, uy, uz, sx, sy, sz, x1, y1, z1, x2, y2, z2]
hs_nat_cm_dxd(bc, x, py, v_q8, pk, fpx, fpy, ow, oh, k1q, ev_q8, vig_q8, ap_r, foc, ex, ey, ez, fx, fy, fz, rx, ry, rz, ux, uy, uz, sx, sy, sz, x1, y1, z1, x2, y2, z2) = x >= 240
-- choice hs_nat_cm_drow: bounded 240-pixel cinema 4-tap DoF scanline loop
hs_nat_cm_drow(bc, y, U) = until(hs_nat_cm_dxs(bc, 0, 90 - y, ((90 - y) * 256) div 90, U at [0], U at [1], U at [2], U at [3], U at [4], U at [5], U at [6], U at [7], U at [8], U at [9], U at [10], U at [11], U at [12], U at [13], U at [14], U at [15], U at [16], U at [17], U at [18], U at [19], U at [20], U at [21], U at [22], U at [23], U at [24], U at [25], U at [26], U at [27], U at [28], U at [29], U at [30]), hs_nat_cm_dxd) at 0
hs_nat_cm_nys(bc, y, U) = [hs_nat_cm_nrow(bc, y, U), y + 1, U]
hs_nat_cm_dys(bc, y, U) = [hs_nat_cm_drow(bc, y, U), y + 1, U]
hs_nat_cm_yd(bc, y, U) = y >= 180
-- choice hs_nat_cm_nimg: bounded 180-row cinema image loop
hs_nat_cm_nimg(U) = until(hs_nat_cm_nys(bcat_push(bcat_new(129615), HS_HDR, 0, 15), 0, U), hs_nat_cm_yd) at 0
-- choice hs_nat_cm_dimg: bounded 180-row cinema DoF image loop
hs_nat_cm_dimg(U) = until(hs_nat_cm_dys(bcat_push(bcat_new(129615), HS_HDR, 0, 15), 0, U), hs_nat_cm_yd) at 0
hs_nat_cm_b1x_m(m) = (0 - 40) + m + (m > 80) * 2 * (80 - m)
hs_nat_cm_b1x(t) = hs_nat_cm_b1x_m((((22 + 2 * t) mod 160) + 160) mod 160)
hs_nat_cm_rd16(u) = (2 * ((2 * u * 65536 + HM_U) div (2 * HM_U)) + 65536) div 131072
hs_nat_cm_b2c(qx, qz, k) = [hs_nat_cm_rd16(qx * (k at [0]) - qz * (k at [1])), hs_nat_cm_rd16(qz * (k at [0]) + qx * (k at [1]))]
hs_nat_cm_b2b(qx, qz, w) = [[qx, qz], hs_nat_cm_b2c(qx, qz, hm_cs((w * HM_HALF_PI) div 90))] at [w != 0]
hs_nat_cm_b2g(g) = hs_nat_cm_b2b([28, 12, 0 - 28, 0 - 12] at [g div 90], [0 - 12, 28, 12, 0 - 28] at [g div 90], g mod 90)
hs_nat_cm_b2(t) = hs_nat_cm_b2g((((3 * t) mod 360) + 360) mod 360)
hs_nat_cm_u3(c1, c2, c3, foc, B, spk, x1, b2) = [c1 mod 8, (c1 div 8) mod 4096, c1 div 32768, c2 mod 1024, (c2 div 1024) mod 1024, (c2 div 1048576) - 512, c3 mod 1024, (c3 div 1024) mod 512, c3 div 524288, foc, 0, 44, 0 - 110, pm_upk_a(pm_pk3_q10(B at [0], B at [1], B at [2])), pm_upk_b(pm_pk3_q10(B at [0], B at [1], B at [2])), pm_upk_c(pm_pk3_q10(B at [0], B at [1], B at [2])), pm_upk_a(pm_pk3_q10(B at [3], B at [4], B at [5])), pm_upk_b(pm_pk3_q10(B at [3], B at [4], B at [5])), pm_upk_c(pm_pk3_q10(B at [3], B at [4], B at [5])), pm_upk_a(pm_pk3_q10(B at [6], B at [7], B at [8])), pm_upk_b(pm_pk3_q10(B at [6], B at [7], B at [8])), pm_upk_c(pm_pk3_q10(B at [6], B at [7], B at [8])), pm_upk_a(spk), pm_upk_b(spk), pm_upk_c(spk), x1, 22, 0, b2 at [0], 28, b2 at [1]]
hs_nat_cm_u2(cam, B, t) = hs_nat_cm_u3(cm_pk_opt1(cam at [14], cm_focal_px_eff(cam, HS_W), g_top(1, cm_focal_py(cam, HS_H))), cm_pk_opt2(g_top(1, cam at [15]), g_top(1, (g_top(1, cam at [15]) * HS_H) div HS_W), cam at [16]), cm_pk_opt3(cam at [18], cam at [19], cm_ap_radius(cam at [7], cam at [10])), g_top(4, [(B at [9]), cam at [11]] at [(cam at [11]) > 0]), B, pm_sun_pk([120, 190, 0 - 110]), hs_nat_cm_b1x(t), hs_nat_cm_b2(t))
hs_nat_cm_go(U, dof) = [hs_nat_cm_nimg(U), hs_nat_cm_dimg(U)] at [(dof == 1) * ((U at [8]) > 0)]
hs_nat_cm_run(cam, t, dof) = hs_nat_cm_go(hs_nat_cm_u2(cam, cm_basis(cam), t), dof)
ask bytes(hs_nat_cm_run(cm_lens_preset(arg_str(1), [0, 44, 0 - 110], [0, 18, 0]), arg(2), arg(3)))
HS_EOF
  hs_bn_compile "$tmpd/cam.hny" "$HS_NATIVE_DIR/hs_cam.elf" 1 || { rm -rf "$tmpd"; return 1; }
  t1="$(date +%s%3N)"
  sz="$(stat -c '%s' "$HS_NATIVE_DIR/hs_cam.elf")"
  total_bytes=$((total_bytes + sz))
  printf '  built out/hs_cam.elf (%s B, %s ms)\n' "$sz" "$((t1 - t0))"

  # 16. hs_film.elf (2D Sanskrit animated film P6 PPM: --480p 388,815B, --hd 691,215B, --1080p 6,220,817B exact 4x4 block-row; short-circuit scanline kernel)
  t0="$(date +%s%3N)"
  hs_bn_shake "$bundle46" \
    '[film_state([scene([arg_str(3), arg_str(4), arg_str(5), arg_str(6), arg_str(7), arg_str(8), arg_str(9), arg_str(10)])], 1, 0), film_pixel_s(0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0), g_arc(0, 48), NM2_HDR_2D, NM2_HDR_HD, NF_HDR_FHD]' \
    "$tmpd/film_shk.hny" || { rm -rf "$tmpd"; return 1; }
  LC_ALL=C awk '!/^[ \t]*ask[ \t]+/' "$tmpd/film_shk.hny" > "$tmpd/film.hny"
  cat >> "$tmpd/film.hny" <<'HS_EOF'
hs_nat_fl_rgb(bc, c) = bcat_byte(bcat_byte(bcat_byte(bc, (c div 65536) mod 256), (c div 256) mod 256), c mod 256)
hs_nat_fl_rgb4(bc, c) = hs_nat_fl_rgb(hs_nat_fl_rgb(hs_nat_fl_rgb(hs_nat_fl_rgb(bc, c), c), c), c)
hs_nat_fl_push4(bc, row) = bcat_push(bcat_push(bcat_push(bcat_push(bc, row, 0, 5760), row, 0, 5760), row, 0, 5760), row, 0, 5760)
hs_nat_fl_sky(sky_y, dl, wm, sx, sy, x, y) = [g_mixrgb(sky_y, g_rgb(255, 214, 150), (fl_glow(sx, sy, x, y) * (64 + wm)) div 320), g_rgb(230, 230, 255)] at [[0, fl_star(x, y)] at [dl < 90]]
hs_nat_fl_mty(wmt, x, y) = [0, y >= (FL_HZ - fl_mh(x))] at [wmt > 0]
hs_nat_fl_bk4(sky_y, sx, sy, dl, wm, wmt, x, y) = [hs_nat_fl_sky(sky_y, dl, wm, sx, sy, x, y), fl_mtc(dl, sx, x, y)] at [hs_nat_fl_mty(wmt, x, y)]
hs_nat_fl_bk3(sky_y, sx, sy, cx, cy, dl, wm, wmt, wcl, cl_c, x, y) = [hs_nat_fl_bk4(sky_y, sx, sy, dl, wm, wmt, x, y), cl_c] at [[0, ((g_within(x - cx, y - cy, 12) + g_within(x - cx - 14, y - cy + 3, 10) + g_within(x - cx + 13, y - cy + 4, 9)) > 0)] at [wcl > 0]]
hs_nat_fl_bk2(sky_y, sx, sy, mx, my, cx, cy, dl, wm, wmo, wmt, wcl, cl_c, x, y) = [hs_nat_fl_bk3(sky_y, sx, sy, cx, cy, dl, wm, wmt, wcl, cl_c, x, y), g_rgb(238, 236, 214)] at [[0, g_within(x - mx, y - my, 11) * (1 - g_within(x - mx - 5, y - my - 2, 9))] at [(wmo > 0) * (dl < 150)]]
hs_nat_fl_back(sky_y, sx, sy, mx, my, cx, cy, dl, wm, wsu, wmo, wmt, wcl, sun_c, cl_c, x, y) = [hs_nat_fl_bk2(sky_y, sx, sy, mx, my, cx, cy, dl, wm, wmo, wmt, wcl, cl_c, x, y), sun_c] at [[0, g_within(x - sx, y - sy, 14) * (1 - hs_nat_fl_mty(wmt, x, y))] at [wsu > 0]]
hs_nat_fl_wat(wsky_y, fr, x, y) = g_mixrgb(wsky_y, g_rgb(16, 40, 80), 90 + 50 * g_stripe(y * 3 + ((g_arc(x + (2 * fr), 40) * 3) div 10), 5))
hs_nat_fl_gnd(gbase_y, gdim, x, y) = g_dim(g_mixrgb(gbase_y, g_rgb(70, 120, 52), 40 * g_stripe((5 * y) + ((g_arc(3 * x, 90) * 4) div 45), 9)), gdim)
hs_nat_fl_low(gbase_y, gdim, wsky_y, sx, sy, wsu, wla, wse, fr, x, y) = [[hs_nat_fl_gnd(gbase_y, gdim, x, y), hs_nat_fl_wat(wsky_y, fr, x, y)] at [wse > 0], [hs_nat_fl_wat(wsky_y, fr, x, y), g_rgb(255, 200, 120)] at [[0, fl_road(1, sx, sy, fr, x, y)] at [wsu > 0]]] at [[0, fl_onlake(1, x, y)] at [wla > 0]]
hs_nat_fl_lnd(y, sky_y, gbase_y, gdim, wsky_y, sx, sy, mx, my, cx, cy, dl, wm, wsu, wmo, wmt, wla, wse, wcl, sun_c, cl_c, fr, x) = [hs_nat_fl_back(sky_y, sx, sy, mx, my, cx, cy, dl, wm, wsu, wmo, wmt, wcl, sun_c, cl_c, x, y), hs_nat_fl_low(gbase_y, gdim, wsky_y, sx, sy, wsu, wla, wse, fr, x, y)] at [y >= FL_HZ]
hs_nat_fl_vil(y, sky_y, gbase_y, gdim, wsky_y, sx, sy, mx, my, cx, cy, dl, wm, wsu, wmo, wmt, wvi, wla, wse, wcl, sun_c, cl_c, fr, x) = [hs_nat_fl_lnd(y, sky_y, gbase_y, gdim, wsky_y, sx, sy, mx, my, cx, cy, dl, wm, wsu, wmo, wmt, wla, wse, wcl, sun_c, cl_c, fr, x), [[ [hs_nat_fl_lnd(y, sky_y, gbase_y, gdim, wsky_y, sx, sy, mx, my, cx, cy, dl, wm, wsu, wmo, wmt, wla, wse, wcl, sun_c, cl_c, fr, x), g_dim(g_rgb(226, 196, 150), 80 + ((dl * 176) div 256))] at [fl_onwall(1, x, y)], g_dim(g_rgb(168, 64, 44), 90 + ((dl * 166) div 256))] at [fl_onroof(1, x, y)], [g_rgb(70, 50, 40), g_rgb(255, 210, 110)] at [dl < 120]] at [fl_onwin(1, x, y)]] at [wvi > 0]
hs_nat_fl_tr(y, sky_y, gbase_y, gdim, wsky_y, sx, sy, mx, my, cx, cy, dl, wm, wsu, wmo, wmt, wvi, wla, wtr, wse, wcl, sun_c, cl_c, fr, x) = [hs_nat_fl_vil(y, sky_y, gbase_y, gdim, wsky_y, sx, sy, mx, my, cx, cy, dl, wm, wsu, wmo, wmt, wvi, wla, wse, wcl, sun_c, cl_c, fr, x), [[hs_nat_fl_vil(y, sky_y, gbase_y, gdim, wsky_y, sx, sy, mx, my, cx, cy, dl, wm, wsu, wmo, wmt, wvi, wla, wse, wcl, sun_c, cl_c, fr, x), g_rgb(92, 60, 34)] at [fl_trunk(1, x, y)], fl_treec(dl, x, y)] at [fl_bigtree(1, x, y)]] at [wtr > 0]
hs_nat_fl_for(y, sky_y, gbase_y, gdim, wsky_y, sx, sy, mx, my, cx, cy, dl, wm, wsu, wmo, wmt, wfo, wvi, wla, wtr, wse, wcl, sun_c, cl_c, fr, x) = [hs_nat_fl_tr(y, sky_y, gbase_y, gdim, wsky_y, sx, sy, mx, my, cx, cy, dl, wm, wsu, wmo, wmt, wvi, wla, wtr, wse, wcl, sun_c, cl_c, fr, x), [[hs_nat_fl_tr(y, sky_y, gbase_y, gdim, wsky_y, sx, sy, mx, my, cx, cy, dl, wm, wsu, wmo, wmt, wvi, wla, wtr, wse, wcl, sun_c, cl_c, fr, x), g_rgb(70, 46, 28)] at [fl_intrunks(1, x, y)], fl_treec(dl, x, y)] at [fl_intrees(1, x, y)]] at [wfo > 0]
hs_nat_fl_fg(y, sky_y, gbase_y, gdim, wsky_y, kid, kn, px, py, stp, sx, sy, mx, my, cx, cy, dl, wm, wsu, wmo, wmt, wfo, wvi, wla, wtr, wse, wcl, sun_c, cl_c, fr, x) = [[hs_nat_fl_for(y, sky_y, gbase_y, gdim, wsky_y, sx, sy, mx, my, cx, cy, dl, wm, wsu, wmo, wmt, wfo, wvi, wla, wtr, wse, wcl, sun_c, cl_c, fr, x), [[hs_nat_fl_for(y, sky_y, gbase_y, gdim, wsky_y, sx, sy, mx, my, cx, cy, dl, wm, wsu, wmo, wmt, wfo, wvi, wla, wtr, wse, wcl, sun_c, cl_c, fr, x), g_dim(g_rgb(250, 250, 250), 120 + ((dl * 136) div 256))] at [fl_onswan(kid, kn, px, py, x, y)], g_rgb(240, 140, 40)] at [fl_onbeak(kid, kn, px, py, x, y)]] at [kid == 8], [[hs_nat_fl_for(y, sky_y, gbase_y, gdim, wsky_y, sx, sy, mx, my, cx, cy, dl, wm, wsu, wmo, wmt, wfo, wvi, wla, wtr, wse, wcl, sun_c, cl_c, fr, x), g_dim(g_rgb(236, 136, 36), 90 + ((dl * 166) div 256))] at [fl_onrama(kid, kn, px, py, stp, x, y)], g_rgb(214, 160, 116)] at [fl_onhead(kid, kn, px, py, x, y)]] at [((kid == 7) + (kid == 15) + (kid >= 17)) > 0]
hs_nat_fl_px(y, sky_y, gbase_y, gdim, wsky_y, has_fg, kid, kn, px, py, stp, sx, sy, mx, my, cx, cy, dl, wm, wsu, wmo, wmt, wfo, wvi, wla, wtr, wse, wcl, sun_c, cl_c, fr, x) = [hs_nat_fl_lnd(y, sky_y, gbase_y, gdim, wsky_y, sx, sy, mx, my, cx, cy, dl, wm, wsu, wmo, wmt, wla, wse, wcl, sun_c, cl_c, fr, x), hs_nat_fl_fg(y, sky_y, gbase_y, gdim, wsky_y, kid, kn, px, py, stp, sx, sy, mx, my, cx, cy, dl, wm, wsu, wmo, wmt, wfo, wvi, wla, wtr, wse, wcl, sun_c, cl_c, fr, x)] at [has_fg > 0]
hs_nat_fl_s480x(bc, x, y, sky_y, gbase_y, gdim, wsky_y, has_fg, kid, kn, px, py, stp, sx, sy, mx, my, cx, cy, dl, wm, wsu, wmo, wmt, wfo, wvi, wla, wtr, wse, wcl, sun_c, cl_c, fr) = [hs_nat_fl_rgb(bc, hs_nat_fl_px(y, sky_y, gbase_y, gdim, wsky_y, has_fg, kid, kn, px, py, stp, sx, sy, mx, my, cx, cy, dl, wm, wsu, wmo, wmt, wfo, wvi, wla, wtr, wse, wcl, sun_c, cl_c, fr, x)), x + 1, y, sky_y, gbase_y, gdim, wsky_y, has_fg, kid, kn, px, py, stp, sx, sy, mx, my, cx, cy, dl, wm, wsu, wmo, wmt, wfo, wvi, wla, wtr, wse, wcl, sun_c, cl_c, fr]
hs_nat_fl_d480x(bc, x, y, sky_y, gbase_y, gdim, wsky_y, has_fg, kid, kn, px, py, stp, sx, sy, mx, my, cx, cy, dl, wm, wsu, wmo, wmt, wfo, wvi, wla, wtr, wse, wcl, sun_c, cl_c, fr) = x >= 480
-- choice hs_nat_fl_r480: bounded 480-pixel 480p scanline loop
hs_nat_fl_r480(bc, y, S) = until(hs_nat_fl_s480x(bc, 0, y, fl_skyc(S at [11], S at [12], y), g_mixrgb(g_rgb(118, 160, 72), g_rgb(46, 98, 44), g_ramp(y, FL_HZ, FL_SH)), 50 + (((S at [11]) * 206) div 256), g_dim(fl_skyc(S at [11], S at [12], FL_HZ - (y - FL_HZ)), 200), S at [25], S at [0], S at [1], S at [2], S at [3], S at [4], S at [5], S at [6], S at [7], S at [8], S at [9], S at [10], S at [11], S at [12], S at [13], S at [14], S at [15], S at [16], S at [17], S at [18], S at [19], S at [20], S at [21], S at [23], S at [24], S at [22]), hs_nat_fl_d480x) at 0
hs_nat_fl_s480y(bc, y, S) = [hs_nat_fl_r480(bc, y, S), y + 1, S]
hs_nat_fl_d270(bc, y, S) = y >= 270
-- choice hs_nat_fl_480: bounded 270-row 480p film loop
hs_nat_fl_480(bc, S) = until(hs_nat_fl_s480y(bc, 0, S), hs_nat_fl_d270) at 0
hs_nat_fl_shdx(bc, x, ly, sky_y, gbase_y, gdim, wsky_y, has_fg, kid, kn, px, py, stp, sx, sy, mx, my, cx, cy, dl, wm, wsu, wmo, wmt, wfo, wvi, wla, wtr, wse, wcl, sun_c, cl_c, fr) = [hs_nat_fl_rgb(bc, hs_nat_fl_px(ly, sky_y, gbase_y, gdim, wsky_y, has_fg, kid, kn, px, py, stp, sx, sy, mx, my, cx, cy, dl, wm, wsu, wmo, wmt, wfo, wvi, wla, wtr, wse, wcl, sun_c, cl_c, fr, (x * 480) div 640)), x + 1, ly, sky_y, gbase_y, gdim, wsky_y, has_fg, kid, kn, px, py, stp, sx, sy, mx, my, cx, cy, dl, wm, wsu, wmo, wmt, wfo, wvi, wla, wtr, wse, wcl, sun_c, cl_c, fr]
hs_nat_fl_dhdx(bc, x, ly, sky_y, gbase_y, gdim, wsky_y, has_fg, kid, kn, px, py, stp, sx, sy, mx, my, cx, cy, dl, wm, wsu, wmo, wmt, wfo, wvi, wla, wtr, wse, wcl, sun_c, cl_c, fr) = x >= 640
-- choice hs_nat_fl_rhd: bounded 640-pixel HD scanline loop
hs_nat_fl_rhd(bc, ly, S) = until(hs_nat_fl_shdx(bc, 0, ly, fl_skyc(S at [11], S at [12], ly), g_mixrgb(g_rgb(118, 160, 72), g_rgb(46, 98, 44), g_ramp(ly, FL_HZ, FL_SH)), 50 + (((S at [11]) * 206) div 256), g_dim(fl_skyc(S at [11], S at [12], FL_HZ - (ly - FL_HZ)), 200), S at [25], S at [0], S at [1], S at [2], S at [3], S at [4], S at [5], S at [6], S at [7], S at [8], S at [9], S at [10], S at [11], S at [12], S at [13], S at [14], S at [15], S at [16], S at [17], S at [18], S at [19], S at [20], S at [21], S at [23], S at [24], S at [22]), hs_nat_fl_dhdx) at 0
hs_nat_fl_shdy(bc, y, S) = [hs_nat_fl_rhd(bc, (y * 270) div 360, S), y + 1, S]
hs_nat_fl_d360(bc, y, S) = y >= 360
-- choice hs_nat_fl_hd: bounded 360-row HD film loop
hs_nat_fl_hd(bc, S) = until(hs_nat_fl_shdy(bc, 0, S), hs_nat_fl_d360) at 0
hs_nat_fl_sfhdx(row, lx, ly, sky_y, gbase_y, gdim, wsky_y, has_fg, kid, kn, px, py, stp, sx, sy, mx, my, cx, cy, dl, wm, wsu, wmo, wmt, wfo, wvi, wla, wtr, wse, wcl, sun_c, cl_c, fr) = [hs_nat_fl_rgb4(row, hs_nat_fl_px(ly, sky_y, gbase_y, gdim, wsky_y, has_fg, kid, kn, px, py, stp, sx, sy, mx, my, cx, cy, dl, wm, wsu, wmo, wmt, wfo, wvi, wla, wtr, wse, wcl, sun_c, cl_c, fr, lx)), lx + 1, ly, sky_y, gbase_y, gdim, wsky_y, has_fg, kid, kn, px, py, stp, sx, sy, mx, my, cx, cy, dl, wm, wsu, wmo, wmt, wfo, wvi, wla, wtr, wse, wcl, sun_c, cl_c, fr]
-- choice hs_nat_fl_rfhd: bounded 480-logical-pixel 1080p 4x block scanline loop
hs_nat_fl_rfhd(ly, S) = until(hs_nat_fl_sfhdx(bcat_new(5760), 0, ly, fl_skyc(S at [11], S at [12], ly), g_mixrgb(g_rgb(118, 160, 72), g_rgb(46, 98, 44), g_ramp(ly, FL_HZ, FL_SH)), 50 + (((S at [11]) * 206) div 256), g_dim(fl_skyc(S at [11], S at [12], FL_HZ - (ly - FL_HZ)), 200), S at [25], S at [0], S at [1], S at [2], S at [3], S at [4], S at [5], S at [6], S at [7], S at [8], S at [9], S at [10], S at [11], S at [12], S at [13], S at [14], S at [15], S at [16], S at [17], S at [18], S at [19], S at [20], S at [21], S at [23], S at [24], S at [22]), hs_nat_fl_d480x) at 0
hs_nat_fl_sfhdy(bc, ly, S) = [hs_nat_fl_push4(bc, hs_nat_fl_rfhd(ly, S)), ly + 1, S]
-- choice hs_nat_fl_fhd: bounded 270-logical-row 1080p 4x block film loop
hs_nat_fl_fhd(bc, S) = until(hs_nat_fl_sfhdy(bc, 0, S), hs_nat_fl_d270) at 0
hs_nat_fl_run(mode, S) = [hs_nat_fl_480(bcat_push(bcat_new(388815), NM2_HDR_2D, 0, length(NM2_HDR_2D)), S), hs_nat_fl_hd(bcat_push(bcat_new(691215), NM2_HDR_HD, 0, length(NM2_HDR_HD)), S), hs_nat_fl_fhd(bcat_push(bcat_new(6220817), NF_HDR_FHD, 0, length(NF_HDR_FHD)), S)] at [mode]
hs_nat_fl_unp(mode, st, fr) = hs_nat_fl_run(mode, [st at [2], st at [3], st at [5], st at [6], g_arc(6 * fr, 48), st at [7], st at [8], st at [9], st at [10], st at [11], st at [12], st at [13], st at [14], st at [15], st at [16], st at [17], st at [18], st at [19], st at [20], st at [21], st at [22], st at [23], fr, g_mixrgb(g_rgb(255, 236, 170), g_rgb(255, 120, 50), st at [14]), g_mixrgb(g_mixrgb(g_rgb(90, 90, 120), g_rgb(250, 250, 252), st at [13]), g_rgb(255, 170, 140), (st at [14]) div 2), ((((st at [2]) == 7) + ((st at [2]) == 8) + ((st at [2]) == 15) + ((st at [2]) >= 17) + (st at [18]) + (st at [19]) + (st at [21])) > 0)])
ask bytes(hs_nat_fl_unp(arg(1), film_state([scene([arg_str(3), arg_str(4), arg_str(5), arg_str(6), arg_str(7), arg_str(8), arg_str(9), arg_str(10)])], 1, arg(2)), arg(2)))
HS_EOF
  hs_bn_compile "$tmpd/film.hny" "$HS_NATIVE_DIR/hs_film.elf" 1 || { rm -rf "$tmpd"; return 1; }
  t1="$(date +%s%3N)"
  sz="$(stat -c '%s' "$HS_NATIVE_DIR/hs_film.elf")"
  total_bytes=$((total_bytes + sz))
  printf '  built out/hs_film.elf (%s B, %s ms)\n' "$sz" "$((t1 - t0))"

  # 17. hs_crt.elf (unmodified Lib #30 lt_engine_clocks le_true_size/le_reach + Lib #26 mem_geom_ntt mg_join/mg_idem via HoneySpeakC v1.2.0 whole() CRT)
  t0="$(date +%s%3N)"
  hs_bn_shake "$bundle46" \
    '[le_true_size([[3, 2], [5, 3]]), le_reach([[3, 2], [5, 3]]), mg_join(3, 2, 5, 3), mg_idem(3, 5)]' \
    "$tmpd/crt_shk.hny" || { rm -rf "$tmpd"; return 1; }
  LC_ALL=C awk '!/^[ \t]*ask[ \t]+/' "$tmpd/crt_shk.hny" > "$tmpd/crt.hny"
  cat >> "$tmpd/crt.hny" <<'HS_EOF'
hs_nat_crt_p(acc_m, acc_r, m, r) = [le_reach([[acc_m, acc_r], [m, r]]), le_true_size([[acc_m, acc_r], [m, r]])]
hs_nat_crt_s2(res, i, k) = [res at [0], res at [1], i + 1, k]
hs_nat_crt_s(am, ar, i, k) = hs_nat_crt_s2(hs_nat_crt_p(am, ar, read(arg_str(2 * i + 2), 10), read(arg_str(2 * i + 3), 10)), i, k)
hs_nat_crt_d(am, ar, i, k) = i >= k
-- choice hs_nat_crt_fold: bounded associative CRT fold over CLI argv BigInt pairs via le_true_size/le_reach
hs_nat_crt_fold(k) = until(hs_nat_crt_s(1, 0, 0, k), hs_nat_crt_d)
hs_nat_crt_fmt(r) = text(["number: ", text(r at [1], 10), text(10), "order: ", text(r at [0], 10), text(10)])
hs_nat_crt_b0_s(r, d) = [hs_nat_crt_fmt(hs_nat_crt_fold((argc() - 1) div 2)), 1]
hs_nat_crt_b1_s(r, d) = [text([text(mg_join(read(arg_str(2), 10), read(arg_str(3), 10), read(arg_str(4), 10), read(arg_str(5), 10)), 10), text(10)]), 1]
hs_nat_crt_b2_s(r, d) = [text([text(mg_idem(read(arg_str(2), 10), read(arg_str(3), 10)), 10), text(10)]), 1]
hs_nat_crt_bd(r, d) = d
-- choice hs_nat_crt_disp: lazy single-branch CLI mode selector (0=crt, 1=join, 2=idem)
hs_nat_crt_go(m) = [until(hs_nat_crt_b0_s("", m != 0), hs_nat_crt_bd) at 0, until(hs_nat_crt_b1_s("", m != 1), hs_nat_crt_bd) at 0, until(hs_nat_crt_b2_s("", m != 2), hs_nat_crt_bd) at 0] at [m]
ask bytes(hs_nat_crt_go(arg(1)))
HS_EOF
  hs_bn_compile "$tmpd/crt.hny" "$HS_NATIVE_DIR/hs_crt.elf" 1 || { rm -rf "$tmpd"; return 1; }
  t1="$(date +%s%3N)"
  sz="$(stat -c '%s' "$HS_NATIVE_DIR/hs_crt.elf")"
  total_bytes=$((total_bytes + sz))
  printf '  built out/hs_crt.elf (%s B, %s ms)\n' "$sz" "$((t1 - t0))"

  # 18. hs_mover.elf (unmodified Lib #23 hx_movers_exact hm_turn_about/hm_meet_bounce_1d/hm_wh3 via HoneySpeakC v1.2.0 96-bit BigInt ratio)
  t0="$(date +%s%3N)"
  hs_bn_shake "$bundle46" \
    '[hm_turn_about([10, 0], [0, 0], 45), hm_meet_bounce_1d(0, 1, 10, 0 - 1, 0, 10), hm_wh3(2, 3, 3, 5, 1)]' \
    "$tmpd/mover_shk.hny" || { rm -rf "$tmpd"; return 1; }
  LC_ALL=C awk '!/^[ \t]*ask[ \t]+/' "$tmpd/mover_shk.hny" > "$tmpd/mover.hny"
  cat >> "$tmpd/mover.hny" <<'HS_EOF'
hs_nat_mv_b0_s(r, d) = [hm_turn_about([read(arg_str(2), 10), read(arg_str(3), 10)], [read(arg_str(5), 10), read(arg_str(6), 10)], read(arg_str(4), 10)), 1]
hs_nat_mv_b1_s(r, d) = [hm_meet_bounce_1d(read(arg_str(2), 10), read(arg_str(3), 10), read(arg_str(4), 10), read(arg_str(5), 10), read(arg_str(6), 10), read(arg_str(7), 10)), 1]
hs_nat_mv_b2_s(r, d) = [hm_wh3(read(arg_str(2), 10), read(arg_str(3), 10), read(arg_str(4), 10), read(arg_str(5), 10), read(arg_str(6), 10)), 1]
hs_nat_mv_bd(r, d) = d
-- choice hs_nat_mv_disp: lazy single-branch CLI mode selector (0=turn, 1=meet1d, 2=wh3)
hs_nat_mv_go(m) = [until(hs_nat_mv_b0_s(0, m != 0), hs_nat_mv_bd) at 0, until(hs_nat_mv_b1_s(0, m != 1), hs_nat_mv_bd) at 0, until(hs_nat_mv_b2_s(0, m != 2), hs_nat_mv_bd) at 0] at [m]
ask hs_nat_mv_go(arg(1))
HS_EOF
  hs_bn_compile "$tmpd/mover.hny" "$HS_NATIVE_DIR/hs_mover.elf" 1 || { rm -rf "$tmpd"; return 1; }
  t1="$(date +%s%3N)"
  sz="$(stat -c '%s' "$HS_NATIVE_DIR/hs_mover.elf")"
  total_bytes=$((total_bytes + sz))
  printf '  built out/hs_mover.elf (%s B, %s ms)\n' "$sz" "$((t1 - t0))"

  # Write atomic source stamp only after all 18 ELFs succeed
  local tmp_st="${HS_NATIVE_STAMP}.tmp.$$"
  hs_src_stamp > "$tmp_st"
  mv -f "$tmp_st" "$HS_NATIVE_STAMP"

  t_all1="$(date +%s%3N)"
  printf 'HS_BUILD_NATIVE_OK: elfs=%d/%d total_bytes=%s total_ms=%s out=%s\n' \
    "${#HS_NATIVE_CMDS[@]}" "${#HS_NATIVE_CMDS[@]}" "$total_bytes" "$((t_all1 - t_all0))" "$HS_NATIVE_DIR"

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

    # Verify commands whose <out> path comes after 1 or 2 leading positional args (export, wav, world-wav, shape, world, cam, film)
    hs_bn_verify_pos_file() {
      local label="$1" cmd_name="$2" lead_cnt="$3"
      shift 3
      local -a lead=() trail=()
      local i
      for ((i = 0; i < lead_cnt; i++)); do
        lead+=("$1"); shift
      done
      trail=("$@")
      local f_nat="$tmpd/v_${label}_nat" f_hny="$tmpd/v_${label}_hny"
      local n0 n1 h0 h1 n_ms h_ms sp sha
      n0="$(date +%s%3N)"
      HS_NATIVE=1 "$ROOT/honeyspeak.sh" "$cmd_name" "${lead[@]}" "$f_nat" "${trail[@]}" >/dev/null || { echo "error: verify native failed for $label" >&2; return 1; }
      n1="$(date +%s%3N)"
      h0="$(date +%s%3N)"
      HS_NATIVE=0 "$ROOT/honeyspeak.sh" "$cmd_name" "${lead[@]}" "$f_hny" "${trail[@]}" >/dev/null || { echo "error: verify hny failed for $label" >&2; return 1; }
      h1="$(date +%s%3N)"
      if ! cmp -s "$f_nat" "$f_hny"; then
        echo "HS_BUILD_NATIVE_VERIFY_FAIL: $label native output differs from HS_NATIVE=0!" >&2
        return 1
      fi
      n_ms=$((n1 - n0))
      h_ms=$((h1 - h0))
      tot_nat=$((tot_nat + n_ms))
      tot_hny=$((tot_hny + h_ms))
      sp="$(LC_ALL=C awk -v a="$h_ms" -v b="$n_ms" 'BEGIN{ if (b < 1) b = 1; printf "%.1f", a / b }')"
      sha="$(sha256sum "$f_nat" | awk '{print substr($1,1,16)}')"
      printf '  [EXACT] %-9s native_ms=%-4s hny_ms=%-5s speedup=%sx sha256=%s...\n' \
        "$label" "$n_ms" "$h_ms" "$sp" "$sha"
    }

    hs_bn_verify_one sandhi    stdout sandhi "इति" "अपि" || v_fail=1
    hs_bn_verify_one meter     stdout meter "धर्मक्षेत्रे कुरुक्षेत्रे समवेता युयुत्सवः" --values || v_fail=1
    hs_bn_verify_one word      stdout word "गच्छति" || v_fail=1
    hs_bn_verify_one parse     stdout parse "रामः वनम् गच्छति" || v_fail=1
    hs_bn_verify_pos_file export    export    1 wgsl "गोलः" "सुवर्णेन" "चित्रपटः" 0 || v_fail=1
    hs_bn_verify_one esfr      file   esfr "कङ्कणम्" "सुवर्णेन" "मध्यमः" 0 || v_fail=1
    hs_bn_verify_one stem      stdout stem "Isaac" || v_fail=1
    hs_bn_verify_one mat       stdout mat "गोलः स्निग्धम् सुवर्णेन भवति" --values || v_fail=1
    hs_bn_verify_one next      stdout next 1 1 2 3 5 --values || v_fail=1
    hs_bn_verify_one pour_wav  file   pour-wav 0.2 16000 1 || v_fail=1
    hs_bn_verify_pos_file wav       wav       1 "धर्मक्षेत्रे कुरुक्षेत्रे समवेता युयुत्सवः" 2000 8000 || v_fail=1
    hs_bn_verify_pos_file world_wav world-wav 1 "आघातः" 0.25 8000 128 160 440 1 || v_fail=1
    hs_bn_verify_pos_file shape     shape     1 "गोलः" 0 || v_fail=1
    hs_bn_verify_pos_file world     world     2 "गोलः" "सुवर्णेन" 0 || v_fail=1
    hs_bn_verify_pos_file cam       cam       1 "चित्रपटः" 0 || v_fail=1
    hs_bn_verify_pos_file film      film      1 "सूर्यः पर्वतम् गच्छति" --480p 36 || v_fail=1
    hs_bn_verify_one      crt       stdout    crt 3:2 5:3 7:2 || v_fail=1
    hs_bn_verify_one      mover     stdout    mover turn 10 0 45 || v_fail=1

    if (( v_fail != 0 )); then
      rm -rf "$tmpd"
      return 1
    fi
    local tot_sp
    tot_sp="$(LC_ALL=C awk -v a="$tot_hny" -v b="$tot_nat" 'BEGIN{ if (b < 1) b = 1; printf "%.1f", a / b }')"
    printf 'HS_BUILD_NATIVE_VERIFY_OK: elfs=%d/%d bit_exact=1 total_native_ms=%s total_hny_ms=%s speedup=%sx\n' \
      "${#HS_NATIVE_CMDS[@]}" "${#HS_NATIVE_CMDS[@]}" "$tot_nat" "$tot_hny" "$tot_sp"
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

cmd_crt() {
  if (( $# == 0 )) || [[ "$1" == "-h" || "$1" == "--help" ]]; then
    cat <<'EOF'
usage: honeyspeak.sh crt|घटिकाचक्रम्|ghaṭikācakram <m1:r1> <m2:r2> ...
       honeyspeak.sh crt "[[m1, r1], [m2, r2], ...]"
       honeyspeak.sh crt join <pa> <a> <pb> <b>
       honeyspeak.sh crt idem <pa> <pb>
Arbitrary-precision Chinese Remainder Theorem solver powered by Lib #30 (`le_true_size`/`le_reach`)
and Lib #26 (`mg_join`/`mg_idem`) via native bare-metal `out/hs_crt.elf` (`whole()` CRT).
Walls cleanly (exit != 0) on inconsistent congruences (e.g. `4:1 6:2`).
EOF
    (( $# > 0 )) && return 0 || return 1
  fi

  local sub="$1"
  if [[ "$sub" == "join" ]]; then
    (( $# == 5 )) || { echo "usage: honeyspeak.sh crt join <pa> <a> <pb> <b>" >&2; return 1; }
    local pa="$2" a="$3" pb="$4" b="$5"
    [[ "$pa" =~ ^[1-9][0-9]*$ && "$pb" =~ ^[1-9][0-9]*$ ]] || { echo "error: crt join: moduli must be positive integers" >&2; return 1; }
    [[ "$a" =~ ^-?[0-9]+$ && "$b" =~ ^-?[0-9]+$ ]] || { echo "error: crt join: residues must be integers" >&2; return 1; }
    local nat_rc=0
    hs_use_native crt || nat_rc=$?
    if (( nat_rc == 0 )); then
      local rc=0
      "$HS_NATIVE_DIR/hs_crt.elf" 1 "$pa" "$a" "$pb" "$b" || rc=$?
      if (( rc != 0 )); then
        echo "a wall: inconsistent CRT join ($pa:$a, $pb:$b)" >&2
        return "$rc"
      fi
      return 0
    elif (( nat_rc == 2 )); then
      return 1
    fi
    run_query_code "ask bytes(text([text(mg_join($pa, $(hny_int "$a"), $pb, $(hny_int "$b")), 10), text(10)]))" --bytes
    return $?
  fi

  if [[ "$sub" == "idem" ]]; then
    (( $# == 3 )) || { echo "usage: honeyspeak.sh crt idem <pa> <pb>" >&2; return 1; }
    local pa="$2" pb="$3"
    [[ "$pa" =~ ^[1-9][0-9]*$ && "$pb" =~ ^[1-9][0-9]*$ ]] || { echo "error: crt idem: moduli must be positive integers" >&2; return 1; }
    local nat_rc=0
    hs_use_native crt || nat_rc=$?
    if (( nat_rc == 0 )); then
      local rc=0
      "$HS_NATIVE_DIR/hs_crt.elf" 2 "$pa" "$pb" || rc=$?
      if (( rc != 0 )); then
        echo "a wall: inconsistent CRT idempotent ($pa, $pb)" >&2
        return "$rc"
      fi
      return 0
    elif (( nat_rc == 2 )); then
      return 1
    fi
    run_query_code "ask bytes(text([text(mg_idem($pa, $pb), 10), text(10)]))" --bytes
    return $?
  fi

  local -a flat_args=()
  local hny_pairs="[" first=1 m r
  if (( $# == 1 )) && [[ "$1" =~ ^[[:space:]]*\[ ]]; then
    local parsed
    if ! parsed="$(LC_ALL=C awk '
      BEGIN {
        s = ARGV[1]
        gsub(/^[ \t\r\n]+|[ \t\r\n]+$/, "", s)
        if (substr(s, 1, 1) != "[" || substr(s, length(s), 1) != "]") exit 2
        inner = substr(s, 2, length(s) - 2)
        gsub(/^[ \t\r\n]+|[ \t\r\n]+$/, "", inner)
        if (inner == "") exit 2
        cnt = 0
        while (inner != "") {
          if (substr(inner, 1, 1) != "[") exit 2
          rb = index(inner, "]")
          if (rb == 0) exit 2
          pair = substr(inner, 2, rb - 2)
          inner = substr(inner, rb + 1)
          gsub(/^[ \t\r\n]+/, "", inner)
          if (inner != "") {
            if (substr(inner, 1, 1) != ",") exit 2
            inner = substr(inner, 2)
            gsub(/^[ \t\r\n]+/, "", inner)
            if (inner == "") exit 2
          }
          n = split(pair, kv, ",")
          if (n != 2) exit 2
          m = kv[1]; r = kv[2]
          gsub(/^[ \t]+|[ \t]+$/, "", m)
          gsub(/^[ \t]+|[ \t]+$/, "", r)
          if (r ~ /^0[ \t]*-[ \t]*[0-9]+$/) {
            sub(/^0[ \t]*-[ \t]*/, "-", r)
          }
          if (m !~ /^[1-9][0-9]*$/ || r !~ /^-?[0-9]+$/) exit 2
          printf "%s %s\n", m, r
          cnt++
        }
        if (cnt == 0) exit 2
      }
    ' "$1")"; then
      echo "error: crt: expected [[m1, r1], [m2, r2], ...] with positive integer moduli, got: $1" >&2
      return 1
    fi
    while read -r m r; do
      [[ -z "$m" ]] && continue
      flat_args+=("$m" "$r")
      ((first)) || hny_pairs+=", "
      hny_pairs+="[$m, $(hny_int "$r")]"
      first=0
    done <<< "$parsed"
  else
    local tok
    for tok in "$@"; do
      if [[ "$tok" =~ ^([1-9][0-9]*):(-?[0-9]+)$ ]]; then
        m="${BASH_REMATCH[1]}"
        r="${BASH_REMATCH[2]}"
        flat_args+=("$m" "$r")
        ((first)) || hny_pairs+=", "
        hny_pairs+="[$m, $(hny_int "$r")]"
        first=0
      else
        echo "error: crt: expected <modulus>:<remainder> (positive integer modulus), got: $tok" >&2
        return 1
      fi
    done
  fi
  hny_pairs+="]"

  if (( ${#flat_args[@]} == 0 )); then
    echo "error: crt: at least one modulus:remainder pair is required" >&2
    return 1
  fi

  local nat_rc=0
  hs_use_native crt || nat_rc=$?
  if (( nat_rc == 0 )); then
    local rc=0
    "$HS_NATIVE_DIR/hs_crt.elf" 0 "${flat_args[@]}" || rc=$?
    if (( rc != 0 )); then
      echo "a wall: inconsistent CRT congruences (no whole with one turn number)" >&2
      return "$rc"
    fi
    return 0
  elif (( nat_rc == 2 )); then
    return 1
  fi

  run_query_code "hs_cli_crt = $hny_pairs
ask bytes(text([\"number: \", text(le_true_size(hs_cli_crt), 10), text(10), \"order: \", text(le_reach(hs_cli_crt), 10), text(10)]))" --bytes
}

cmd_mover() {
  if (( $# == 0 )) || [[ "$1" == "-h" || "$1" == "--help" ]]; then
    cat <<'EOF'
usage: honeyspeak.sh mover|चक्रगतिः|cakragatiḥ turn|भ्रमणम्|bhramaṇam <x> <y> <deg> [cx=0] [cy=0]
       honeyspeak.sh mover|चक्रगतिः|cakragatiḥ meet1d|मेलनम्|melanam <x1> <v1> <x2> <v2> <lo> <hi>
       honeyspeak.sh mover|चक्रगतिः|cakragatiḥ wh3 <r> <m> <s> <n> [k=1]
Exact 96-bit rational rotation & analytic clock-folded wall-bounce collision powered by
unmodified Lib #23 (`hx_movers_exact.hny`: `hm_turn_about`, `hm_meet_bounce_1d`, `hm_wh3`)
via native bare-metal `out/hs_mover.elf` (100% SHA-256 parity with `HS_NATIVE=0`).
EOF
    (( $# > 0 )) && return 0 || return 1
  fi

  local mode="$1"
  shift
  case "$mode" in
    turn|भ्रमणम्|bhramaṇam)
      (( $# == 3 || $# == 5 )) || { echo "usage: honeyspeak.sh mover turn <x> <y> <deg> [cx=0] [cy=0]" >&2; return 1; }
      local x="$1" y="$2" deg="$3" cx="${4:-0}" cy="${5:-0}"
      [[ "$x" =~ ^-?[0-9]+$ && "$y" =~ ^-?[0-9]+$ && "$deg" =~ ^-?[0-9]+$ && "$cx" =~ ^-?[0-9]+$ && "$cy" =~ ^-?[0-9]+$ ]] || {
        echo "error: mover turn: arguments must be integers" >&2; return 1
      }
      local nat_rc=0
      hs_use_native mover || nat_rc=$?
      if (( nat_rc == 0 )); then
        "$HS_NATIVE_DIR/hs_mover.elf" 0 "$x" "$y" "$deg" "$cx" "$cy"
        return $?
      elif (( nat_rc == 2 )); then
        return 1
      fi
      run_query_code "ask hm_turn_about([$(hny_int "$x"), $(hny_int "$y")], [$(hny_int "$cx"), $(hny_int "$cy")], $(hny_int "$deg"))" --values
      ;;
    meet1d|मेलनम्|melanam)
      (( $# == 6 )) || { echo "usage: honeyspeak.sh mover meet1d <x1> <v1> <x2> <v2> <lo> <hi>" >&2; return 1; }
      local x1="$1" v1="$2" x2="$3" v2="$4" lo="$5" hi="$6"
      [[ "$x1" =~ ^-?[0-9]+$ && "$v1" =~ ^-?[0-9]+$ && "$x2" =~ ^-?[0-9]+$ && "$v2" =~ ^-?[0-9]+$ && "$lo" =~ ^-?[0-9]+$ && "$hi" =~ ^-?[0-9]+$ ]] || {
        echo "error: mover meet1d: arguments must be integers" >&2; return 1
      }
      local nat_rc=0
      hs_use_native mover || nat_rc=$?
      if (( nat_rc == 0 )); then
        "$HS_NATIVE_DIR/hs_mover.elf" 1 "$x1" "$v1" "$x2" "$v2" "$lo" "$hi"
        return $?
      elif (( nat_rc == 2 )); then
        return 1
      fi
      run_query_code "ask hm_meet_bounce_1d($(hny_int "$x1"), $(hny_int "$v1"), $(hny_int "$x2"), $(hny_int "$v2"), $(hny_int "$lo"), $(hny_int "$hi"))" --values
      ;;
    wh3)
      (( $# == 4 || $# == 5 )) || { echo "usage: honeyspeak.sh mover wh3 <r> <m> <s> <n> [k=1]" >&2; return 1; }
      local r="$1" m="$2" s="$3" n="$4" k="${5:-1}"
      [[ "$r" =~ ^-?[0-9]+$ && "$m" =~ ^[1-9][0-9]*$ && "$s" =~ ^-?[0-9]+$ && "$n" =~ ^[1-9][0-9]*$ && "$k" =~ ^[1-9][0-9]*$ ]] || {
        echo "error: mover wh3: expected integers with positive moduli m, n, k" >&2; return 1
      }
      local nat_rc=0
      hs_use_native mover || nat_rc=$?
      if (( nat_rc == 0 )); then
        "$HS_NATIVE_DIR/hs_mover.elf" 2 "$r" "$m" "$s" "$n" "$k"
        return $?
      elif (( nat_rc == 2 )); then
        return 1
      fi
      run_query_code "ask hm_wh3($(hny_int "$r"), $m, $(hny_int "$s"), $n, $k)" --values
      ;;
    *)
      echo "error: mover: unknown mode '$mode' (expected turn|meet1d|wh3 or भ्रमणम्|मेलनम्)" >&2
      return 1
      ;;
  esac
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
  local nat_rc=0
  hs_use_native wav || nat_rc=$?
  if (( nat_rc == 0 )); then
    run_native_bytes_to_file "$out" "$HS_NATIVE_DIR/hs_wav.elf" "$txt" "$n" "$rate"
    return $?
  elif (( nat_rc == 2 )); then
    return 1
  fi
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
  mkdir -p "$(dirname "$out")"
  if [[ "$p0" =~ ^-?[0-9]+$ && "$p1" =~ ^-?[0-9]+$ && "$p2" =~ ^-?[0-9]+$ && "$p3" =~ ^-?[0-9]+$ ]]; then
    local nat_rc=0
    hs_use_native world_wav || nat_rc=$?
    if (( nat_rc == 0 )); then
      run_native_bytes_to_file "$out" "$HS_NATIVE_DIR/hs_world_wav.elf" "$mode" "$n_samples" "$hz" "$p0" "$p1" "$p2" "$p3"
      return $?
    elif (( nat_rc == 2 )); then
      return 1
    fi
  fi
  qm="$(hny_quote "$mode")"
  run_bytes_to_file "ask bytes(wa_world_wav($qm, $n_samples, $hz, $p0, $p1, $p2, $p3))" "$out"
}

cmd_film() {
  (( $# >= 2 )) || { echo "usage: honeyspeak.sh film \"<sent>\" <out.ppm> [--480p|--hd|--1080p] [frame=36]" >&2; return 1; }
  local sent="$1" out="$2"
  shift 2
  local res="480p" res_id=0 frame="36" a
  for a in "$@"; do
    case "$a" in
      --480p) res="480p"; res_id=0 ;;
      --hd) res="hd"; res_id=1 ;;
      --1080p) res="1080p"; res_id=2 ;;
      *[!0-9]*) echo "error: unknown film option: $a" >&2; return 1 ;;
      *) frame="$a" ;;
    esac
  done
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
  local nat_rc=0
  hs_use_native film || nat_rc=$?
  if (( nat_rc == 0 )); then
    run_native_bytes_to_file "$out" "$HS_NATIVE_DIR/hs_film.elf" "$res_id" "$frame" \
      "${words[0]:-}" "${words[1]:-}" "${words[2]:-}" "${words[3]:-}" \
      "${words[4]:-}" "${words[5]:-}" "${words[6]:-}" "${words[7]:-}"
    return $?
  elif (( nat_rc == 2 )); then
    return 1
  fi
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
  local nat_rc=0
  hs_use_native shape || nat_rc=$?
  if (( nat_rc == 0 )); then
    run_native_bytes_to_file "$out" "$HS_NATIVE_DIR/hs_shape.elf" "$w" "$tick"
    return $?
  elif (( nat_rc == 2 )); then
    return 1
  fi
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
  local nat_rc=0
  hs_use_native world || nat_rc=$?
  if (( nat_rc == 0 )); then
    run_native_bytes_to_file "$out" "$HS_NATIVE_DIR/hs_world.elf" "$shw" "$matw" "$tick"
    return $?
  elif (( nat_rc == 2 )); then
    return 1
  fi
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
  local nat_rc=0
  hs_use_native cam || nat_rc=$?
  if (( nat_rc == 0 )); then
    run_native_bytes_to_file "$out" "$HS_NATIVE_DIR/hs_cam.elf" "$preset" "$tick" "$dof"
    return $?
  elif (( nat_rc == 2 )); then
    return 1
  fi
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
  local native_mode=0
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
      ":native on") native_mode=1; echo "native mode: on" ;;
      ":native off") native_mode=0; echo "native mode: off" ;;
      "= "*)
        if (( native_mode )); then
          cmd_ask --native "${line#= }" "${vflag[@]}" || true
        else
          cmd_ask "${line#= }" "${vflag[@]}" || true
        fi ;;
      ":ask --native "*)
        cmd_ask --native "${line#:ask --native }" "${vflag[@]}" || true ;;
      ":ask "*)
        if (( native_mode )); then
          cmd_ask --native "${line#:ask }" "${vflag[@]}" || true
        else
          cmd_ask "${line#:ask }" "${vflag[@]}" || true
        fi ;;
      ":crt "*)
        local crt_rest="${line#:crt }"
        crt_rest="${crt_rest#"${crt_rest%%[![:space:]]*}"}"
        if [[ "$crt_rest" == \[* ]]; then
          cmd_crt "$crt_rest" || true
        elif [[ "$crt_rest" == \"*\" ]]; then
          crt_rest="${crt_rest#\"}"
          crt_rest="${crt_rest%\"}"
          cmd_crt "$crt_rest" || true
        else
          local -a crtparts=()
          read -r -a crtparts <<< "$crt_rest"
          cmd_crt "${crtparts[@]}" || true
        fi ;;
      ":mover "*)
        local -a mvparts=()
        read -r -a mvparts <<< "${line#:mover }"
        cmd_mover "${mvparts[@]}" || true
        ;;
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
  desugar) cmd_desugar "$@" ;;
  resolve) cmd_resolve "$@" ;;
  talk-daemon) cmd_talk_daemon "$@" ;;
  diag)    cmd_diag "$@" ;;
  silicon-ast) cmd_silicon_ast "$@" ;;
  check)   cmd_check_epistemic "$@" ;;
  build-native) cmd_build_native "$@" ;;
  build)  cmd_build "$@" ;;
  audit-stepping) cmd_audit_stepping "$@" ;;
  doctor) cmd_doctor "$@" ;;
  crt|घटिकाचक्रम्|ghaṭikācakram) cmd_crt "$@" ;;
  mover|चक्रगतिः|cakragatiḥ) cmd_mover "$@" ;;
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
