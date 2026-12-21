#!/usr/bin/env bash
# HoneySpeak Law L1 Automated Program Gate (`honeyspeak_gate.sh`)
# Implements Law L1 (from HoneyMind `flow/gate.hny`):
#   "Everything learned or generated is a Honey program; keep ONLY what passes the judge
#    (100% decided, 0 walls, 0 choices, 0 problems, order-independent under --orders N)."
#
# Pure bash + stock Honey V1 (`~/bin/hny 1.0.0`) + standard coreutils — ZERO Python.
#
# Usage:
#   ./honeyspeak_gate.sh <candidate.hny> [--orders N] [--pure-lib] [--assert-pass] [--verbose]
# Exit codes:
#   0 = ADMITTED
#   1 = REFUSED (<reason>)

set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
HNY="${HNY:-$HOME/bin/hny}"

LIBS45=(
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
  "$ROOT/src/unified/world_physics.hny"
  "$ROOT/src/unified/world_pbr.hny"
  "$ROOT/src/unified/world_scene_graph.hny"
  "$ROOT/src/unified/world_camera.hny"
  "$ROOT/src/unified/world_export.hny"
  "$ROOT/src/unified/world_esfr.hny"
  "$ROOT/src/unified/world_audio.hny"
)

if (( $# < 1 )); then
  echo "usage: ./honeyspeak_gate.sh <candidate.hny> [--orders N] [--pure-lib] [--assert-pass] [--verbose]" >&2
  exit 1
fi

CAND="$1"
shift
ORDERS=12
PURE_LIB=0
ASSERT_PASS=0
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
    --verbose)     VERBOSE=1 ;;
    *) echo "REFUSED (bad-args): unknown option $1" >&2; exit 1 ;;
  esac
  shift
done

if [[ ! -f "$CAND" ]]; then
  echo "REFUSED (missing-file): $CAND"
  exit 1
fi

# 1. Optional pure-library ban
if (( PURE_LIB )); then
  bad_top=$(grep -nE '^(ask|flow[[:space:]]+on|state|crystal|number|know|plant|file)\b' "$CAND" | wc -l || true)
  if (( bad_top > 0 )); then
    echo "REFUSED (pure-lib-violation): $bad_top forbidden top-level statements in $CAND"
    exit 1
  fi
fi

# 2. Check symbol collisions against all 45 unified libraries
dups=$(grep -hE '^[A-Za-z_][A-Za-z0-9_]*[[:space:]]*(\(|=)' "${LIBS45[@]}" "$CAND" \
  | sed -E 's/^([A-Za-z_][A-Za-z0-9_]*).*/\1/' | sort | uniq -d | wc -l)
if (( dups > 0 )); then
  dup_list=$(grep -hE '^[A-Za-z_][A-Za-z0-9_]*[[:space:]]*(\(|=)' "${LIBS45[@]}" "$CAND" \
    | sed -E 's/^([A-Za-z_][A-Za-z0-9_]*).*/\1/' | sort | uniq -d | tr '\n' ' ')
  echo "REFUSED (symbol-collision): collides with 45-library stack: $dup_list"
  exit 1
fi

# 3. Merge into temporary program for consistent check/run/--orders
tmp_merged="$(mktemp /tmp/hs_gate.XXXXXX.hny)"
trap 'rm -f "$tmp_merged"' EXIT

if ! "$HNY" merge "${LIBS45[@]}" "$CAND" > "$tmp_merged" 2>&1; then
  echo "REFUSED (merge-error): $(head -n 5 "$tmp_merged")"
  exit 1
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
