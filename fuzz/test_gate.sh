#!/usr/bin/env bash
# Automated Law-L1 Gate Hardening Regression Suite (`fuzz/test_gate.sh`)
# Proves honeyspeak_gate.sh --assert-all closes the `_PASS|_OK` naming loophole
# and refuses walls, symbol collisions, 0-ask files, and 0-valued assertions.
# Pure bash + stock ~/bin/hny + coreutils ONLY — ZERO Python.

set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
GATE="$ROOT/honeyspeak_gate.sh"
PASS=0
FAIL=0

ok()   { echo "  [PASS] $1"; PASS=$((PASS + 1)); }
fail() { echo "  [FAIL] $1"; FAIL=$((FAIL + 1)); }

tmpdir="$(mktemp -d /tmp/hs_gate_test.XXXXXX)"
trap 'rm -rf "$tmpdir"' EXIT

echo "=== Round 43 Law-L1 Gate Hardening Regression Suite (fuzz/test_gate.sh) ==="

# 1. Unnamed zero boolean ask: legacy --assert-pass admits it, hardened --assert-all REFUSES it!
cat <<'EOF' > "$tmpdir/bad_unnamed.hny"
gt_custom_check = (1 == 2)
ask gt_custom_check
EOF
if "$GATE" "$tmpdir/bad_unnamed.hny" --orders 0 --assert-pass >/dev/null 2>&1; then
  ok "legacy --assert-pass admits unnamed 0 ask (loophole documented)"
else
  fail "expected legacy --assert-pass to admit unnamed 0 ask"
fi
out_all=$("$GATE" "$tmpdir/bad_unnamed.hny" --orders 0 --assert-all 2>&1 || true)
if printf "%s\n" "$out_all" | grep -q "REFUSED (assertion-zero)"; then
  ok "--assert-all REFUSES unnamed 0 ask (loophole closed)"
else
  fail "--assert-all did not refuse unnamed 0 ask: $out_all"
fi

# 2. Tagged [label, 0] without _PASS/_OK suffix: --assert-all REFUSES it!
cat <<'EOF' > "$tmpdir/bad_pair.hny"
ask ["MY_CUSTOM_INVARIANT", 0]
EOF
out_pair=$("$GATE" "$tmpdir/bad_pair.hny" --orders 0 --assert-all 2>&1 || true)
if printf "%s\n" "$out_pair" | grep -q "REFUSED (assertion-zero)"; then
  ok "--assert-all REFUSES [label, 0] pair without _PASS/_OK"
else
  fail "--assert-all did not refuse [label, 0]: $out_pair"
fi

# 3. Planted wall (1 div 0) is REFUSED with (wall)
cat <<'EOF' > "$tmpdir/bad_wall.hny"
ask 1 div 0
EOF
out_wall=$("$GATE" "$tmpdir/bad_wall.hny" --orders 0 2>&1 || true)
if printf "%s\n" "$out_wall" | grep -q "REFUSED (wall)"; then
  ok "gate REFUSES planted wall (1 div 0)"
else
  fail "gate did not refuse planted wall: $out_wall"
fi

# 4. Planted symbol collision against 45-lib stack is REFUSED with (symbol-collision)
cat <<'EOF' > "$tmpdir/bad_dup.hny"
g_abs(x) = x
ask g_abs(5)
EOF
out_dup=$("$GATE" "$tmpdir/bad_dup.hny" --orders 0 2>&1 || true)
if printf "%s\n" "$out_dup" | grep -q "REFUSED (symbol-collision)"; then
  ok "gate REFUSES planted symbol collision (g_abs)"
else
  fail "gate did not refuse collision: $out_dup"
fi

# 5. Zero-ask file is REFUSED with (no-asks)
cat <<'EOF' > "$tmpdir/no_asks.hny"
gt_only_def = 42
EOF
out_na=$("$GATE" "$tmpdir/no_asks.hny" --orders 0 2>&1 || true)
if printf "%s\n" "$out_na" | grep -q "REFUSED (no-asks)"; then
  ok "gate REFUSES 0-ask candidate"
else
  fail "gate did not refuse 0-ask candidate: $out_na"
fi

# 6. Real passing Round 42 suite is ADMITTED under --assert-all --orders 4!
out_r42=$("$GATE" "$ROOT/fuzz/r42_general_world_ergonomics.hny" --orders 4 --assert-all 2>&1 || true)
if printf "%s\n" "$out_r42" | grep -q "ADMITTED"; then
  ok "fuzz/r42_general_world_ergonomics.hny ADMITTED under --assert-all --orders 4"
else
  fail "fuzz/r42_general_world_ergonomics.hny failed --assert-all: $out_r42"
fi

echo "=== GATE_TEST_SUMMARY: PASS=$PASS FAIL=$FAIL ==="
(( FAIL == 0 ))
