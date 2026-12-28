#!/usr/bin/env bash
# Automated Verification & Terminology Linter for the Unified 8-Skill Architecture
# Pure bash + standard coreutils ONLY — ZERO Python.
# Checks:
#   1. All 8 canonical skills present with valid YAML frontmatter (name + description).
#   2. Zero retired terminology violations (GLOSSARY.md one-terminology enforcement).
#   3. Zero hardcoded stale version pins (0.87, 0.88, 2b35c31, 4b48c13, round 46, hny 2.0.0-dev).
#   4. Gate P5 compatibility (`Honey-Model/CANON/costs/CLAIMS.tsv` verified phrases preserved in `honey-lang-2/SKILL.md`).
#   5. Gate P4 compatibility (unbracketed `HE-... is <status>` citations present in `honey-intelligence-model/SKILL.md`).
#   6. GLOSSARY.md presence and 8-skill / 4-MCP synchronization.

set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT"

SKILLS=(
  honeyspeak
  honeyspeakc
  honeyswarm
  honey-lang-2
  honey-extract
  honey-intelligence-model
  honey-auditor
  agent-checklist
)

PASS=0
FAIL=0
ok()   { echo "  [PASS] $1"; PASS=$((PASS + 1)); }
fail() { echo "  [FAIL] $1"; FAIL=$((FAIL + 1)); }

echo "=== Unified 8-Skill Architecture Verification & Terminology Audit ==="

# 0. Zero Python check
py_cnt=$(find "${SKILLS[@]}" -name '*.py' | wc -l)
if (( py_cnt == 0 )); then ok "Zero Python files in active unified skills"; else fail "Found $py_cnt Python files in active skills"; fi

# 1. Presence & YAML frontmatter
tot_bytes=0
tot_lines=0
for s in "${SKILLS[@]}"; do
  f="$s/SKILL.md"
  if [[ ! -f "$f" ]]; then
    fail "Missing $f"
    continue
  fi
  l=$(wc -l < "$f")
  b=$(wc -c < "$f")
  tot_lines=$((tot_lines + l))
  tot_bytes=$((tot_bytes + b))
  if head -n 1 "$f" | grep -q '^---$' \
    && head -n 10 "$f" | grep -qE '^name:[[:space:]]*["]?'"$s"'["]?$' \
    && head -n 10 "$f" | grep -qE '^description:[[:space:]]+.+'; then
    ok "Frontmatter OK: $f ($l lines, $b bytes)"
  else
    fail "Invalid YAML frontmatter in $f"
  fi
done

if [[ -f GLOSSARY.md ]] && grep -q "8 HoneySpeak-native skills" GLOSSARY.md && grep -q "17/17" GLOSSARY.md; then
  ok "GLOSSARY.md present and synced (8 skills, 17/17 HoneySpeakC Sanskrit terms)"
else
  fail "GLOSSARY.md missing or stale"
fi

# 2. One-Terminology Linter across all 8 SKILL.md files
ALL_DOCS=(
  honeyspeak/SKILL.md
  honeyspeakc/SKILL.md
  honeyswarm/SKILL.md
  honey-lang-2/SKILL.md
  honey-extract/SKILL.md
  honey-intelligence-model/SKILL.md
  honey-auditor/SKILL.md
  agent-checklist/SKILL.md
)

check_ban() {
  local label="$1"
  local pat="$2"
  local hits
  hits=$(grep -nE -- "$pat" "${ALL_DOCS[@]}" || true)
  if [[ -z "$hits" ]]; then
    ok "Zero violations: $label"
  else
    fail "Terminology violation ($label):"
    printf "%s\n" "$hits" | sed 's/^/    /'
  fi
}

check_ban "no 'Honey Lang 2' in prose (use Honey V1)" 'Honey Lang 2'
check_ban "no two-word 'Honey Speak' (use HoneySpeak)" 'Honey Speak'
check_ban "no bare 'to_delete/' without leading underscore" '(^|[^_])to_delete/'
check_ban "no stale Honey Model 0.87/0.88 pin" 'Honey Model 0\.8[78]'
check_ban "no stale commit 2b35c31/4b48c13/round 46/hny 2.0.0-dev" '2b35c31|4b48c13|round 46|hny 2\.0\.0-dev'
check_ban "no '-- choice step:' mismatch (use '-- choice <RULE>:')" '-- choice step:'
check_ban "no undefined word 'tone' in prose (exclude identifier sd_sanskrit_tone_wav)" '(^|[^_])tone([^_]|$)'

# 3. Gate P5 compatibility (`CLAIMS.tsv` verified phrases in honey-lang-2/SKILL.md)
p5_ok=1
for pat in \
  'stays at once past 2\^31 \(CANON_COSTS F21\)' \
  'whole numbers below 2\^31 stay at once whether given or grown' \
  '32 nested cost about what 16 do' \
  'R51 \(a rule given a holding laid from a list beside a whole number panicked\) is answered'; do
  if ! grep -qE "$pat" honey-lang-2/SKILL.md; then
    fail "Gate P5 CLAIMS.tsv phrase missing from honey-lang-2/SKILL.md: $pat"
    p5_ok=0
  fi
done
(( p5_ok )) && ok "Gate P5 CLAIMS.tsv compatibility: all 4 current verified phrases preserved in honey-lang-2/SKILL.md"

# 4. Gate P4 compatibility (unbracketed `HE-... is <status>` in honey-intelligence-model/SKILL.md)
if grep -qE 'HE-[A-Z0-9-]+ is (definition|proved|numerical|open|hypothesis|source)' honey-intelligence-model/SKILL.md; then
  ok "Gate P4 HE-id citation block preserved in honey-intelligence-model/SKILL.md"
else
  fail "Gate P4 HE-id citation block missing in honey-intelligence-model/SKILL.md"
fi

echo "=== METRICS: 8 unified skills, $tot_lines lines, $tot_bytes bytes (~$((tot_bytes / 4)) tokens) ==="
echo "=== VERIFY_SKILLS_SUMMARY: PASS=$PASS FAIL=$FAIL ==="
[ "$FAIL" -eq 0 ]
