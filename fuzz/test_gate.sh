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
out_r42=$("$GATE" "$ROOT/fuzz/r42_general_world_ergonomics.hny" --orders 4 --assert-all --fast 2>&1 || true)
if printf "%s\n" "$out_r42" | grep -q "ADMITTED"; then
  ok "fuzz/r42_general_world_ergonomics.hny ADMITTED under --assert-all --fast --orders 4"
else
  fail "fuzz/r42_general_world_ergonomics.hny failed --assert-all: $out_r42"
fi

# 7. Planted unlabelled until() is REFUSED under --stepping (C7 strict audit)!
cat <<'EOF' > "$tmpdir/bad_step.hny"
gt_st(i) = i + 1
gt_dn(i) = i >= 5
gt_run = until(gt_st(0), gt_dn)
ask gt_run
EOF
out_st=$("$GATE" "$tmpdir/bad_step.hny" --orders 0 --stepping 2>&1 || true)
if printf "%s\n" "$out_st" | grep -q "REFUSED (unlabelled-stepping)"; then
  ok "--stepping REFUSES planted unlabelled until()"
else
  fail "--stepping did not refuse unlabelled until(): $out_st"
fi

# 8. Round 45 native compiler bridge suite is ADMITTED under --fast --stepping --assert-all --orders 12!
out_r45=$("$GATE" "$ROOT/fuzz/r45_native_compiler.hny" --orders 12 --assert-all --stepping --fast 2>&1 || true)
if printf "%s\n" "$out_r45" | grep -q "ADMITTED"; then
  ok "fuzz/r45_native_compiler.hny ADMITTED under --fast --stepping --assert-all --orders 12"
else
  fail "fuzz/r45_native_compiler.hny failed --fast --stepping: $out_r45"
fi

# 9. Round 47 v2.1.0 native ask/run/crt/mover + 14/14 bilingual builtin parity suite is ADMITTED under --fast --stepping --assert-all --orders 12!
out_r47=$("$GATE" "$ROOT/fuzz/r47_v210_native_ask_run_crt.hny" --orders 12 --assert-all --stepping --fast 2>&1 || true)
if printf "%s\n" "$out_r47" | grep -q "ADMITTED"; then
  ok "fuzz/r47_v210_native_ask_run_crt.hny ADMITTED under --fast --stepping --assert-all --orders 12"
else
  fail "fuzz/r47_v210_native_ask_run_crt.hny failed --fast --stepping: $out_r47"
fi

# 10. Round 48 v2.2.0 bilingual desugar regression suite is ADMITTED under --fast --stepping --assert-all --orders 12!
out_r48=$("$GATE" "$ROOT/fuzz/r48_v220_desugar_bilingual.hny" --orders 12 --assert-all --stepping --fast 2>&1 || true)
if printf "%s\n" "$out_r48" | grep -q "ADMITTED"; then
  ok "fuzz/r48_v220_desugar_bilingual.hny ADMITTED under --fast --stepping --assert-all --orders 12"
else
  fail "fuzz/r48_v220_desugar_bilingual.hny failed --fast --stepping: $out_r48"
fi

# 11. Natural multi-line bilingual Sanskrit example (examples/23) auto-desugars & is ADMITTED under --orders 12 --stepping --fast --assert-all!
out_ex23=$("$GATE" "$ROOT/examples/23_bilingual_sanskrit_native.hny" --orders 12 --assert-all --stepping --fast 2>&1 || true)
if printf "%s\n" "$out_ex23" | grep -q "ADMITTED"; then
  ok "examples/23_bilingual_sanskrit_native.hny auto-desugared & ADMITTED under --orders 12 --stepping --fast --assert-all"
else
  fail "examples/23_bilingual_sanskrit_native.hny failed auto-desugar gate: $out_ex23"
fi

# 12. Planted malformed bilingual Sanskrit program is REFUSED with exact file:line:col C16 diagnostic!
printf 'कार्यम् bad(x) = यदि x > 0 तर्हि x + 1\nपृच्छ bad(5)\n' > "$tmpdir/bad_biling.hny"
out_bd=$("$GATE" "$tmpdir/bad_biling.hny" --orders 0 2>&1 || true)
if printf "%s\n" "$out_bd" | grep -q "REFUSED (c16-syntax-diag)" && printf "%s\n" "$out_bd" | grep -q "E004"; then
  ok "gate REFUSES malformed bilingual यदि..तर्हि missing अन्यथा with exact C16 file:line:col E004 diagnostic"
else
  fail "gate did not refuse malformed bilingual syntax with E004: $out_bd"
fi

echo "=== GATE_TEST_SUMMARY: PASS=$PASS FAIL=$FAIL ==="
(( FAIL == 0 ))
