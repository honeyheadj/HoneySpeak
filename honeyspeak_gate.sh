#!/usr/bin/env bash
# HoneySpeak Law L1 Automated Program Gate (`honeyspeak_gate.sh`)
# Implements Law L1 (from HoneyMind `flow/gate.hny`):
#   "Everything learned or generated is a Honey program; keep ONLY what passes the judge
#    (100% decided, 0 walls, 0 choices, 0 problems, order-independent under --orders N)."
#
# Pure bash + stock Honey V1 (`~/bin/hny 1.0.0`) + standard coreutils — ZERO Python.
#
# Usage:
#   ./honeyspeak_gate.sh <candidate.hny> [--orders N] [--pure-lib] [--assert-pass] [--assert-all] [--stepping] [--fast] [--measure] [--verbose]
# Exit codes:
#   0 = ADMITTED
#   1 = REFUSED (<reason>)

set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
HNY="${HNY:-$HOME/bin/hny}"
HONEYSPEAKC_ROOT="${HONEYSPEAKC_ROOT:-/home/kingchipo/AGDEV/honeyspeakc}"

# Load canonical unified library manifest (`libs.list`) — single source of truth
LIBS_MANIFEST="$ROOT/libs.list"
if [[ ! -f "$LIBS_MANIFEST" ]]; then
  echo "REFUSED (missing-manifest): $LIBS_MANIFEST not found" >&2
  exit 1
fi
LIBS45=()
while IFS= read -r line; do
  [[ -z "$line" || "$line" == \#* ]] && continue
  LIBS45+=("$ROOT/$line")
done < "$LIBS_MANIFEST"

if (( $# < 1 )); then
  echo "usage: ./honeyspeak_gate.sh <candidate.hny> [--orders N] [--pure-lib] [--assert-pass] [--assert-all] [--stepping] [--fast] [--measure] [--verbose]" >&2
  exit 1
fi

CAND="$1"
shift
ORDERS=12
PURE_LIB=0
ASSERT_PASS=0
ASSERT_ALL=0
DO_STEPPING=0
DO_FAST=0
DO_MEASURE=0
DO_DESUGAR=0
VERBOSE=0

while (( $# > 0 )); do
  case "$1" in
    --orders)
      shift
      ORDERS="${1:-12}"
      [[ "$ORDERS" =~ ^[0-9]+$ ]] || { echo "REFUSED (bad-args): --orders expects integer" >&2; exit 1; }
      ;;
    --pure-lib)    PURE_LIB=1 ;;
    --assert-pass) ASSERT_PASS=1 ;;
    --assert-all)  ASSERT_ALL=1 ;;
    --stepping)    DO_STEPPING=1 ;;
    --fast)        DO_FAST=1 ;;
    --measure)     DO_MEASURE=1 ;;
    --desugar)     DO_DESUGAR=1 ;;
    --verbose)     VERBOSE=1 ;;
    *) echo "REFUSED (bad-args): unknown option $1" >&2; exit 1 ;;
  esac
  shift
done

if [[ ! -f "$CAND" ]]; then
  echo "REFUSED (missing-file): $CAND"
  exit 1
fi

ORIG_CAND="$CAND"
tmp_desug=""
cleanup_gate_tmp() {
  [[ -n "${tmp_merged:-}" ]] && rm -f "$tmp_merged" || true
  [[ -n "${tmp_desug:-}" ]] && rm -f "$tmp_desug" || true
  return 0
}
trap cleanup_gate_tmp EXIT

# 0. Automatic C16 Bilingual Sanskrit / let / multi-line / use desugaring + file:line:col diagnostics
DESUG_BIN="${HSC_DESUGAR_BIN:-$HONEYSPEAKC_ROOT/out/hsc_desugar.elf}"
if [[ -x "$DESUG_BIN" ]] && (( PURE_LIB == 0 )); then
  need_desug="$DO_DESUGAR"
  if (( need_desug == 0 )) && grep -qE '(^[[:space:]]*(कार्यम्|kāryam|पृच्छ|pṛccha|उपयोगः|upayogaḥ|use[[:space:]]+")|स्थापय|sthāpaya|\blet[[:space:]]+|यदि[[:space:]]+|\byadi[[:space:]]+)' "$CAND"; then
    need_desug=1
  fi
  if (( need_desug == 1 )); then
    diag_rc=0
    diag_out="$("$DESUG_BIN" --diag "$CAND" "$ORIG_CAND" 2>&1)" || diag_rc=$?
    if (( diag_rc != 0 )); then
      echo "REFUSED (c16-syntax-diag): $ORIG_CAND"
      printf '%s\n' "$diag_out" | head -n 20
      exit 1
    fi
    tmp_desug="$(mktemp /tmp/hs_gate_desug.XXXXXX.hny)"
    if ! "$DESUG_BIN" --desugar "$CAND" "$tmp_desug" >/dev/null 2>&1; then
      echo "REFUSED (c16-desugar): $ORIG_CAND"
      exit 1
    fi
    CAND="$tmp_desug"
  fi
fi

# 1. Optional pure-library ban
if (( PURE_LIB )); then
  bad_top=$(grep -nE '^(ask|flow[[:space:]]+on|state|crystal|number|know|plant|file)\b' "$CAND" | wc -l || true)
  if (( bad_top > 0 )); then
    echo "REFUSED (pure-lib-violation): $bad_top forbidden top-level statements in $CAND"
    exit 1
  fi
fi

# 1b. Optional HoneySpeakC C7 strict zero-unlabelled-stepping audit (`--stepping`)
if (( DO_STEPPING )); then
  AUDIT_SH="$HONEYSPEAKC_ROOT/audit_stepping.sh"
  if [[ ! -x "$AUDIT_SH" ]]; then
    echo "REFUSED (missing-stepper-audit): $AUDIT_SH not found"
    exit 1
  fi
  st_rc=0
  st_out=$("$AUDIT_SH" --strict --c7-check "$CAND" 2>&1) || st_rc=$?
  if (( st_rc != 0 )); then
    echo "REFUSED (unlabelled-stepping): $CAND"
    printf "%s\n" "$st_out" | head -n 10
    exit 1
  fi
fi

# 2. Check symbol collisions against all unified libraries
dups=$(grep -hE '^[A-Za-z_][A-Za-z0-9_]*[[:space:]]*(\(|=)' "${LIBS45[@]}" "$CAND" \
  | sed -E 's/^([A-Za-z_][A-Za-z0-9_]*).*/\1/' | sort | uniq -d | wc -l)
if (( dups > 0 )); then
  dup_list=$(grep -hE '^[A-Za-z_][A-Za-z0-9_]*[[:space:]]*(\(|=)' "${LIBS45[@]}" "$CAND" \
    | sed -E 's/^([A-Za-z_][A-Za-z0-9_]*).*/\1/' | sort | uniq -d | tr '\n' ' ')
  echo "REFUSED (symbol-collision): collides with ${#LIBS45[@]}-library stack: $dup_list"
  exit 1
fi

# 3. Merge into temporary program for consistent check/run/--orders (supports --fast tree-shaking via HoneySpeakC)
tmp_merged="$(mktemp /tmp/hs_gate.XXXXXX.hny)"

HSC_CLI="$HONEYSPEAKC_ROOT/honeyspeakc.sh"
if (( DO_FAST )) && [[ -x "$HSC_CLI" ]]; then
  cache_dir="/tmp/honeyspeak_cache_${UID}"
  mkdir -p "$cache_dir"
  sig="$(sha256sum "$LIBS_MANIFEST" "${LIBS45[@]}" | sha256sum | awk '{print substr($1,1,12)}')"
  bundle="$cache_dir/hs_${#LIBS45[@]}_${sig}.hny"
  if [[ ! -s "$bundle" ]]; then
    tmp_b="${bundle}.tmp.$$"
    cat "${LIBS45[@]}" > "$tmp_b"
    mv -f "$tmp_b" "$bundle"
  fi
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
  ' "$CAND")"
  tmp_shaken="$(mktemp /tmp/hs_gate_shaken.XXXXXX.hny)"
  if "$HSC_CLI" treeshake "$bundle" "$seed_expr" -o "$tmp_shaken" >/dev/null 2>&1; then
    LC_ALL=C awk '!/^[ \t]*ask[ \t]+/' "$tmp_shaken" > "$tmp_merged"
    printf '\n' >> "$tmp_merged"
    cat "$CAND" >> "$tmp_merged"
    rm -f "$tmp_shaken"
  else
    rm -f "$tmp_shaken"
    if ! "$HNY" merge "${LIBS45[@]}" "$CAND" > "$tmp_merged" 2>&1; then
      echo "REFUSED (merge-error): $(head -n 5 "$tmp_merged")"
      exit 1
    fi
  fi
else
  if ! "$HNY" merge "${LIBS45[@]}" "$CAND" > "$tmp_merged" 2>&1; then
    echo "REFUSED (merge-error): $(head -n 5 "$tmp_merged")"
    exit 1
  fi
fi

# 4. Run `hny check`
chk_rc=0
chk_out=$("$HNY" check "$tmp_merged" 2>&1) || chk_rc=$?
if (( chk_rc != 0 )) || printf "%s\n" "$chk_out" | grep -qE "problem|refused|is not part of Honey|is not an operation"; then
  echo "REFUSED (check/syntax): $CAND"
  printf "%s\n" "$chk_out" | head -n 10
  exit 1
fi

# If pure-lib mode, clean merge + check is sufficient
if (( PURE_LIB )); then
  echo "ADMITTED (pure-lib: $CAND, 0 collisions, hny check OK)"
  exit 0
fi

# 5. Require at least one `ask` question
n_asks=$(grep -cE '^[[:space:]]*ask[[:space:]]+' "$CAND" || true)
if (( n_asks == 0 )); then
  echo "REFUSED (no-asks): $CAND contains 0 ask statements (Law L1 requires verifiable questions)"
  exit 1
fi

# 6. Run `hny run` and inspect exact standings
run_rc=0
run_out=$("$HNY" run "$tmp_merged" 2>&1) || run_rc=$?
if (( VERBOSE )); then
  printf "%s\n" "$run_out"
fi
if (( run_rc != 0 )) || printf "%s\n" "$run_out" | grep -qE "problems?; nothing was answered|is not an operation|is not part of Honey"; then
  echo "REFUSED (problem): $CAND"
  printf "%s\n" "$run_out" | head -n 10
  exit 1
fi

n_walls=$(printf "%s\n" "$run_out" | grep -cE '^[[:space:]]+a wall([[:space:]]|$)' || true)
if (( n_walls > 0 )); then
  wall_msg=$(printf "%s\n" "$run_out" | grep -m 1 -E '^[[:space:]]+a wall([[:space:]]|$)')
  echo "REFUSED (wall): $CAND ($n_walls wall(s): $wall_msg)"
  exit 1
fi

n_choices=$(printf "%s\n" "$run_out" | grep -cE '^[[:space:]]+a choice([[:space:]]|$)' || true)
if (( n_choices > 0 )); then
  ch_msg=$(printf "%s\n" "$run_out" | grep -m 1 -E '^[[:space:]]+a choice([[:space:]]|$)')
  echo "REFUSED (choice): $CAND ($n_choices unresolved choice(s): $ch_msg)"
  exit 1
fi

n_decided=$(printf "%s\n" "$run_out" | grep -cE '^[[:space:]]+decided([[:space:]]|$)' || true)
if (( n_decided < n_asks )); then
  echo "REFUSED (not-all-decided): $CAND ($n_decided/$n_asks asks decided)"
  exit 1
fi

# 6b. Optional --assert-pass: verify no `*_PASS` or `*_OK` tagged ask evaluated to 0
if (( ASSERT_PASS )); then
  if printf "%s\n" "$run_out" | grep -A 1 -E 'ask.*(_PASS|_OK)' | grep -qE 'decided[[:space:]]+(\[[^]]*,[[:space:]]*0\]|0([[:space:]]|$))'; then
    echo "REFUSED (assertion-zero): $CAND had a *_PASS/*_OK ask evaluate to 0"
    printf "%s\n" "$run_out" | grep -A 1 -E 'ask.*(_PASS|_OK)'
    exit 1
  fi
fi

# 6c. Optional --assert-all: strict check — EVERY decided ask must be non-zero (refuses any 0 or [..., 0])
if (( ASSERT_ALL )); then
  if printf "%s\n" "$run_out" | grep -qE '^[[:space:]]+decided[[:space:]]+(\[[^]]*,[[:space:]]*0\]|0([[:space:]]|$))'; then
    echo "REFUSED (assertion-zero): $CAND had an ask evaluate to 0 under --assert-all"
    printf "%s\n" "$run_out" | grep -B 1 -E '^[[:space:]]+decided[[:space:]]+(\[[^]]*,[[:space:]]*0\]|0([[:space:]]|$))'
    exit 1
  fi
fi

# 6d. Optional --measure: print Honey's own yield/locality/invariance metrics
if (( DO_MEASURE )); then
  meas_out=$("$HNY" measure "$tmp_merged" 2>&1 || true)
  printf "%s\n" "$meas_out" | head -n 12
fi

# 7. Order-independence audit (--orders N) when N > 0
if (( ORDERS > 0 )); then
  ord_rc=0
  ord_out=$("$HNY" run "$tmp_merged" --orders "$ORDERS" 2>&1) || ord_rc=$?
  if (( ord_rc != 0 )) || ! printf "%s\n" "$ord_out" | grep -q "The same answers in $ORDERS other orders"; then
    echo "REFUSED (order-drift): $CAND failed --orders $ORDERS"
    printf "%s\n" "$ord_out" | tail -n 8
    exit 1
  fi
fi

echo "ADMITTED ($CAND: $n_decided/$n_asks asks decided, 0 walls, 0 choices, --orders $ORDERS invariant)"
exit 0
