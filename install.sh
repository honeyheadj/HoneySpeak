#!/usr/bin/env bash
# HoneySpeak Portable Installer (repo root)
# Non-destructive: installs unified 8-skill architecture, CLI symlinks (honeyspeak + honeyspeakc + hny_gpu), and portable 4-MCP .mcp.json.
set -euo pipefail

REPO_DIR="$(cd "$(dirname "$0")" && pwd)"
VERSION="$(cat "$REPO_DIR/VERSION" 2>/dev/null || echo "v1.7.0")"

DRY_RUN=0
DO_SKILLS=1
DO_BIN=1
DO_MCP=1
DO_VERIFY=0
TARGET_AGY=1
TARGET_CLAUDE=1
AGY_SKILLS_DIR="${AGY_SKILLS_DIR:-$HOME/.gemini/antigravity-cli/skills}"
CLAUDE_SKILLS_DIR="${CLAUDE_SKILLS_DIR:-$HOME/.claude/skills}"
BIN_DIR="${BIN_DIR:-$HOME/bin}"
HONEY_ROOT="${HONEY_ROOT:-$HOME/HoneyDev}"
HSC_DIR="${HONEYSPEAKC_ROOT:-/home/kingchipo/AGDEV/honeyspeakc}"
MCP_OUT="${MCP_OUT:-$REPO_DIR/.mcp.generated.json}"
MEMORY_SEED="full"   # full | honeyspeak

usage() {
  cat <<EOF
HoneySpeak $VERSION Installer

Usage: ./install.sh [options]
  --dry-run            Show planned actions without modifying anything
  --verify             Run 8-skill linter & HoneySpeak quick verification after install
  --skills-only        Install unified 8-skill architecture only
  --mcp-only           Generate portable 4-MCP .mcp.json config only
  --antigravity-only   Install skills to Antigravity only ($AGY_SKILLS_DIR)
  --claude-only        Install skills to Claude only ($CLAUDE_SKILLS_DIR)
  --honey-root PATH    Set HONEY_ROOT for honey MCP server (default: $HONEY_ROOT)
  --hsc-dir PATH       Set HONEYSPEAKC_ROOT for honeyspeakc CLI/MCP (default: $HSC_DIR)
  --mcp-out PATH       Where to write generated .mcp.json (default: $MCP_OUT)
  --bin-dir PATH       Where to symlink honeyspeak / honeyspeakc / gates (default: $BIN_DIR)
  --seed-only          Point memory MCP at honeyspeak_seed.jsonl instead of full memory.jsonl
  -h, --help           Show this help
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    --dry-run) DRY_RUN=1 ;;
    --verify) DO_VERIFY=1 ;;
    --skills-only) DO_SKILLS=1; DO_BIN=0; DO_MCP=0 ;;
    --mcp-only) DO_SKILLS=0; DO_BIN=0; DO_MCP=1 ;;
    --antigravity-only) TARGET_AGY=1; TARGET_CLAUDE=0 ;;
    --claude-only) TARGET_AGY=0; TARGET_CLAUDE=1 ;;
    --honey-root) HONEY_ROOT="$2"; shift ;;
    --hsc-dir) HSC_DIR="$2"; shift ;;
    --mcp-out) MCP_OUT="$2"; shift ;;
    --bin-dir) BIN_DIR="$2"; shift ;;
    --seed-only) MEMORY_SEED="honeyspeak" ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage >&2; exit 2 ;;
  esac
  shift
done

run_cmd() {
  if [ "$DRY_RUN" -eq 1 ]; then
    echo "[dry-run] $*"
  else
    "$@"
  fi
}

install_skills_to() {
  local dst="$1"
  echo "Installing 8 unified skills + GLOSSARY.md -> $dst"
  run_cmd mkdir -p "$dst"
  for s in honeyspeak honeyspeakc honeyswarm honey-lang-2 honey-extract honey-intelligence-model honey-auditor agent-checklist; do
    if [ -d "$dst/$s" ] && [ "$DRY_RUN" -eq 0 ]; then
      cp -r "$REPO_DIR/skills/$s/." "$dst/$s/"
    else
      run_cmd cp -r "$REPO_DIR/skills/$s" "$dst/$s"
    fi
  done
  run_cmd cp "$REPO_DIR/skills/GLOSSARY.md" "$dst/GLOSSARY.md"
}

echo "============================================================"
echo "  HoneySpeak $VERSION Installer (8 Skills + 4 MCPs + Native CLIs)"
echo "  Source: $REPO_DIR"
echo "  HoneySpeakC: $HSC_DIR"
echo "============================================================"

if [ "$DO_SKILLS" -eq 1 ]; then
  [ "$TARGET_AGY" -eq 1 ] && install_skills_to "$AGY_SKILLS_DIR"
  [ "$TARGET_CLAUDE" -eq 1 ] && install_skills_to "$CLAUDE_SKILLS_DIR"
fi

if [ "$DO_BIN" -eq 1 ]; then
  echo "Linking HoneySpeak & HoneySpeakC CLIs & Law L1 Gates -> $BIN_DIR"
  run_cmd mkdir -p "$BIN_DIR"
  run_cmd ln -sf "$REPO_DIR/honeyspeak.sh" "$BIN_DIR/honeyspeak"
  run_cmd ln -sf "$REPO_DIR/honeyspeak_gate.sh" "$BIN_DIR/honeyspeak-gate"
  if [ -x "$HSC_DIR/honeyspeakc.sh" ]; then
    run_cmd ln -sf "$HSC_DIR/honeyspeakc.sh" "$BIN_DIR/honeyspeakc"
  fi
  if [ -x "$HSC_DIR/hsc_gate.sh" ]; then
    run_cmd ln -sf "$HSC_DIR/hsc_gate.sh" "$BIN_DIR/honeyspeakc-gate"
  fi
  GPU_SRC="$HONEY_ROOT/Honey Lang2/honey/target/release/hny_gpu"
  if [ -x "$GPU_SRC" ]; then
    echo "Linking portable hny_gpu -> $BIN_DIR/hny_gpu"
    run_cmd ln -sf "$GPU_SRC" "$BIN_DIR/hny_gpu"
  fi
fi

if [ "$DO_MCP" -eq 1 ]; then
  GRAPHIFY_BIN="$(command -v graphify-mcp 2>/dev/null || echo "$HOME/.local/bin/graphify-mcp")"
  if [ "$MEMORY_SEED" = "honeyspeak" ]; then
    MEM_FILE="$REPO_DIR/mcp/memory/honeyspeak_seed.jsonl"
  else
    MEM_FILE="$REPO_DIR/mcp/memory/memory.jsonl"
  fi
  echo "Generating portable 4-MCP config -> $MCP_OUT"
  if [ "$DRY_RUN" -eq 1 ]; then
    echo "[dry-run] render $REPO_DIR/mcp/mcp_config.template.json -> $MCP_OUT"
    echo "          DIST_DIR=$REPO_DIR"
    echo "          HSC_DIR=$HSC_DIR"
    echo "          HONEY_ROOT=$HONEY_ROOT"
    echo "          GRAPHIFY_MCP=$GRAPHIFY_BIN"
    echo "          MEMORY_FILE=$MEM_FILE"
  else
    mkdir -p "$(dirname "$MCP_OUT")"
    sed \
      -e "s|{{DIST_DIR}}|$REPO_DIR|g" \
      -e "s|{{HSC_DIR}}|$HSC_DIR|g" \
      -e "s|{{HONEY_ROOT}}|$HONEY_ROOT|g" \
      -e "s|{{GRAPHIFY_MCP}}|$GRAPHIFY_BIN|g" \
      -e "s|{{MEMORY_FILE}}|$MEM_FILE|g" \
      "$REPO_DIR/mcp/mcp_config.template.json" > "$MCP_OUT"
    echo "  Wrote $MCP_OUT"
  fi
fi

if [ "$DO_VERIFY" -eq 1 ]; then
  echo "Running verification checks..."
  if [ ! -f "$REPO_DIR/libs.list" ]; then
    echo "FAIL: missing canonical manifest $REPO_DIR/libs.list" >&2
    exit 1
  fi
  "$REPO_DIR/skills/verify_skills.sh"
  HNY_BIN="${HNY:-$(command -v hny 2>/dev/null || echo "$HOME/bin/hny")}"
  if [ -x "$HNY_BIN" ]; then
    HNY="$HNY_BIN" "$REPO_DIR/verify_all.sh" --quick
    HNY="$HNY_BIN" "$REPO_DIR/honeyspeak_gate.sh" "$REPO_DIR/examples/01_grammar_vkvak.hny" --orders 4 --fast
    HNY="$HNY_BIN" "$REPO_DIR/honeyspeak_gate.sh" "$REPO_DIR/fuzz/r45_native_compiler.hny" --orders 4 --fast --stepping --assert-all
  else
    echo "NOTE: hny binary not found at $HNY_BIN — skipping runtime HoneySpeak checks (8 skills verified OK)."
  fi
fi

echo "Done. All 8 unified skills, 4-MCP config, and CLI symlinks are synced."
