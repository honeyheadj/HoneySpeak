#!/usr/bin/env bash
# HoneySpeak v1.0 Interactive CLI Wrapper & REPL
# Pure bash + stock Honey Lang 2 (`~/bin/hny 1.0.0`) + standard coreutils — ZERO Python.
# Zero computation in bash: merges all 38 unified HoneySpeak libraries with your query and runs `hny`.
# Strictly read-only on /home/kingchipo/HoneyDev/; never modifies any of the 38 unified libraries.

set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
HNY="${HNY:-$HOME/bin/hny}"

LIBS38=(
  "$ROOT/src/unified/core.hny"
  "$ROOT/src/unified/sandhi_tools.hny"
  "$ROOT/src/unified/rupa_engine.hny"
  "$ROOT/src/vcheck.hny"
  "$ROOT/src/speak.hny"
  "$ROOT/src/scene.hny"
  "$ROOT/src/tour.hny"
  "$ROOT/src/unified/gfx.hny"
  "$ROOT/src/unified/film.hny"
  "$ROOT/src/unified/tour3d.hny"
  "$ROOT/src/unified/native_crystal.hny"
  "$ROOT/src/unified/native_media.hny"
  "$ROOT/src/unified/native_sound_agent.hny"
  "$ROOT/src/unified/native_frontier.hny"
  "$ROOT/src/unified/native_physics.hny"
  "$ROOT/src/unified/api_object_closure.hny"
  "$ROOT/src/unified/api_ganita_proofs.hny"
  "$ROOT/src/unified/api_algebra_dynamics.hny"
  "$ROOT/src/unified/api_primes_spectral.hny"
  "$ROOT/src/unified/api_panini_discover.hny"
  "$ROOT/src/unified/api_panini_compile.hny"
  "$ROOT/src/unified/hx_trust_laws.hny"
  "$ROOT/src/unified/hx_movers_exact.hny"
  "$ROOT/src/unified/hx_crystal_memory.hny"
  "$ROOT/src/unified/hx_solids_waves.hny"
  "$ROOT/src/unified/mem_geom_ntt.hny"
  "$ROOT/src/unified/mem_curve_interval.hny"
  "$ROOT/src/unified/mem_rank_plan.hny"
  "$ROOT/src/unified/snd_pcm_dict.hny"
  "$ROOT/src/unified/lt_engine_clocks.hny"
  "$ROOT/src/unified/pc_light_circuits.hny"
  "$ROOT/src/unified/bp_save_audit.hny"
  "$ROOT/src/unified/im_plane_search.hny"
  "$ROOT/src/unified/im_context_tower.hny"
  "$ROOT/src/unified/im_flow_epistemic.hny"
  "$ROOT/src/unified/im_rule_induce.hny"
  "$ROOT/src/unified/im_plant_measure.hny"
  "$ROOT/src/unified/im_memory_near.hny"
)

# Encode an arbitrary UTF-8 string into a safe Honey Lang 2 text expression.
# Honey Lang 2 forbids `\` and raw `"`/`\n` inside `"..."` literals; encode them via text(34)/text(92)/text(10).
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
  local tmp
  tmp="$(mktemp /tmp/honeyspeak_q.XXXXXX.hny)"
  printf '%s\n' "$code" > "$tmp"
  local rc=0
  "$HNY" merge "${LIBS38[@]}" "$tmp" | "$HNY" run - "$@" || rc=$?
  rm -f "$tmp"
  return "$rc"
}

run_bytes_to_file() {
  local code="$1"
  local out_path="$2"
  local tmp
  tmp="$(mktemp /tmp/honeyspeak_b.XXXXXX.hny)"
  printf '%s\n' "$code" > "$tmp"
  local rc=0
  "$HNY" merge "${LIBS38[@]}" "$tmp" | "$HNY" run - --bytes > "$out_path" || rc=$?
  rm -f "$tmp"
  if (( rc != 0 )); then
    rm -f "$out_path"
    return "$rc"
  fi
  local sz sha
  sz="$(wc -c < "$out_path" | tr -d ' ')"
  sha="$(sha256sum "$out_path" | awk '{print $1}')"
  echo "wrote $out_path ($sz bytes, sha256: $sha)"
}

print_help() {
  cat <<'EOF'
HoneySpeak v1.0 Interactive CLI Wrapper (38 unified libraries, 11 layers, stock hny 1.0.0)

Usage:
  ./honeyspeak.sh                                          Open interactive REPL (honeyspeak>)
  ./honeyspeak.sh ask <expr> [--values] [--orders N]       Evaluate any HoneySpeak expression
  ./honeyspeak.sh run <file.hny> [--values] [--orders N]   Run a .hny file merged with all 38 libs
  ./honeyspeak.sh word <deva|iast>                         Reverse-analyze a Sanskrit word (paricaya_any)
  ./honeyspeak.sh parse "<sentence>"                       Analyze sentence + scene_check + tour_check
  ./honeyspeak.sh sandhi <w1> <w2>                         External Pāṇinian sandhi (Deva & IAST)
  ./honeyspeak.sh meter "<verse>"                          16-syllable Anuṣṭubh meter & wall check
  ./honeyspeak.sh next <n1> <n2> ...                       4-form modular rule induction (lean/even/none)
  ./honeyspeak.sh stem <name>                              Foreign-name-to-Sanskrit stemmer (in_skt_stem)
  ./honeyspeak.sh wav "<text>" <out.wav> [N=2000] [Hz=8000] Pure-Honey 16-bit PCM WAV export
  ./honeyspeak.sh film "<sent>" <out.ppm> [--480p|--hd|--1080p] [frame=36]  2D Sanskrit film frame P6 PPM
  ./honeyspeak.sh shape <word> <out.ppm> [tick=0]          3D CSG solid or O(1) wave P6 PPM (गोलः/golaḥ/...)
  ./honeyspeak.sh libs                                     List all 38 unified libraries in merge order
  ./honeyspeak.sh help                                     Show this help

REPL colon commands:
  :ask <expr> | = <expr> | :word <w> | :parse <sent> | :sandhi <w1> <w2> | :meter <verse>
  :next <n1 n2 ...> | :stem <name> | :wav <out.wav> <text> | :film <out.ppm> <sent>
  :shape <word> <out.ppm> [tick] | :values on|off | :libs | :help | :quit
EOF
}

print_libs() {
  local i=0 f
  for f in "${LIBS38[@]}"; do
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
  (( $# >= 1 )) || { echo "usage: honeyspeak.sh run <file.hny> [--values] [--orders N]" >&2; return 1; }
  local prog="$1"
  shift
  [ -f "$prog" ] || { echo "error: file not found: $prog" >&2; return 1; }
  "$HNY" merge "${LIBS38[@]}" "$prog" | "$HNY" run - "$@"
}

cmd_word() {
  (( $# >= 1 )) || { echo "usage: honeyspeak.sh word <deva|iast>" >&2; return 1; }
  local qw
  qw="$(hny_quote "$1")"
  run_query_code "ask bytes(text([paricaya_any($qw), text(10)]))" --bytes
}

cmd_parse() {
  (( $# >= 1 )) || { echo "usage: honeyspeak.sh parse \"<sentence>\"" >&2; return 1; }
  local w8
  w8="$(hny_words8 "$1")" || return 1
  run_query_code "ask bytes(paricaya_vakya($w8))" --bytes
}

cmd_sandhi() {
  (( $# >= 2 )) || { echo "usage: honeyspeak.sh sandhi <w1> <w2>" >&2; return 1; }
  local q1 q2
  q1="$(hny_quote "$1")"
  q2="$(hny_quote "$2")"
  run_query_code "hs_cli_s = jn(fromany($q1), fromany($q2), 1)
ask bytes(text([\"Deva: \", todeva(hs_cli_s), text(10), \"IAST: \", toiast(hs_cli_s), text(10)]))" --bytes
}

cmd_meter() {
  (( $# >= 1 )) || { echo "usage: honeyspeak.sh meter \"<verse>\"" >&2; return 1; }
  shift_extra=()
  local v="$1"
  shift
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
  local arr="[" first=1 x
  local -a extra=()
  for x in "$@"; do
    if [[ "$x" == "--values" ]]; then
      extra+=("--values")
    elif [[ "$x" =~ ^-?[0-9]+$ ]]; then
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
  arr+="]"
  run_query_code "ask ir_adjudicate($arr)" "${extra[@]}"
}

cmd_stem() {
  (( $# >= 1 )) || { echo "usage: honeyspeak.sh stem <name>" >&2; return 1; }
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

run_repl() {
  local val_mode=0
  local interactive=0
  [[ -t 0 ]] && interactive=1
  if ((interactive)); then
    echo "HoneySpeak v1.0 REPL (38 unified libraries, stock hny 1.0.0) — type :help or :quit"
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
      ":wav "*)
        local rest="${line#:wav }"
        local out="${rest%% *}"
        local txt="${rest#* }"
        cmd_wav "$txt" "$out" || true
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
  word)   cmd_word "$@" ;;
  parse)  cmd_parse "$@" ;;
  sandhi) cmd_sandhi "$@" ;;
  meter)  cmd_meter "$@" ;;
  next)   cmd_next "$@" ;;
  stem)   cmd_stem "$@" ;;
  wav)    cmd_wav "$@" ;;
  film)   cmd_film "$@" ;;
  shape)  cmd_shape "$@" ;;
  libs)   print_libs ;;
  help|-h|--help) print_help ;;
  *) echo "error: unknown subcommand '$sub' (run './honeyspeak.sh help')" >&2; exit 1 ;;
esac
