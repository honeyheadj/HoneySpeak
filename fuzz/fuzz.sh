#!/usr/bin/env bash
# Shell runner for HoneySpeak discovery fuzzing.
# Strictly shell orchestration only: lays seeds/params, runs ~/bin/hny under timeout,
# verifies SHA-256 of prediction sheets, and saves logs in /home/kingchipo/AGDEV/honeyspeak/fuzz/out/.
# NEVER writes to /home/kingchipo/HoneyDev/.

set -euo pipefail

HNY="/home/kingchipo/bin/hny"
POST="/home/kingchipo/HoneyDev/honeymcp/post"
ROOT="/home/kingchipo/AGDEV/honeyspeak"
OUT="$ROOT/fuzz/out"
mkdir -p "$OUT"

usage() {
  cat <<EOF
Usage:
  $0 run <name> <timeout_sec> <program.hny> [lib1.hny ...]
  $0 orders <name> <timeout_sec> <n_orders> <program.hny> [lib1.hny ...]
  $0 hash <sheet.md>
  $0 verify <sheet.md>
EOF
  exit 1
}

cmd="${1:-}"
[ -z "$cmd" ] && usage
shift

case "$cmd" in
  hash)
    sheet="$1"
    sha256sum "$sheet" | tee "${sheet}.sha256"
    ;;
  verify)
    sheet="$1"
    sha256sum -c "${sheet}.sha256"
    ;;
  run)
    name="$1"; tsec="$2"; prog="$3"; shift 3
    libs=("$@")
    merged="$OUT/${name}.merged.hny"
    log="$OUT/${name}.log"
    "$HNY" merge "${libs[@]}" "$prog" > "$merged"
    echo "=== RUN: $name ($(date -Iseconds)) ===" | tee "$log"
    echo "=== FILES: ${libs[*]:-} $prog ===" | tee -a "$log"
    timeout "$tsec" "$HNY" time "$merged" 2>&1 | tee -a "$log"
    echo "=== OUTPUT ===" | tee -a "$log"
    timeout "$tsec" "$HNY" run "$merged" 2>&1 | tee -a "$log"
    ;;
  orders)
    name="$1"; tsec="$2"; norders="$3"; prog="$4"; shift 4
    libs=("$@")
    merged="$OUT/${name}.merged.hny"
    log="$OUT/${name}.orders.log"
    "$HNY" merge "${libs[@]}" "$prog" > "$merged"
    echo "=== ORDERS ($norders): $name ($(date -Iseconds)) ===" | tee "$log"
    timeout "$tsec" "$HNY" run "$merged" --orders "$norders" 2>&1 | tee -a "$log"
    ;;
  *)
    usage
    ;;
esac
