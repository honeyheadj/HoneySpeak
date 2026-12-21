#!/usr/bin/env bash
# Rebuild the local Graphify code graphs of every Honey repo (including HoneySpeak) and merge them.
# Code only: parsed on this machine by tree-sitter + HoneySpeak .hny extractor, no LLM and no network.
# Output stays in this folder; the repos themselves are not written to.
set -euo pipefail
export PATH="$HOME/.local/bin:$PATH"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$ROOT/graphify"
graphs=()
while IFS=: read -r src tag flags; do
  if [[ "$src" = /* ]]; then
    src_path="$src"
  else
    src_path="$ROOT/$src"
  fi
  [ -d "$src_path" ] || { echo "skip $src (not here)"; continue; }
  mkdir -p "$OUT/$tag"
  # shellcheck disable=SC2086
  graphify extract "$src_path" --code-only $flags --out "$OUT/$tag" 2>&1 | grep -E 'wrote .*graph\.json|rror' | sed "s#^#[$tag] #"
  if [ "$tag" = "honeyspeak" ] && [ -f "$OUT/enrich_honeyspeak.py" ]; then
    python3 "$OUT/enrich_honeyspeak.py" "$src_path" "$OUT/$tag/graphify-out/graph.json"
  fi
  graphs+=("$OUT/$tag/graphify-out/graph.json")
done <<'EOF'
Honey Lang2/honey:honey-lang:--cargo
honeygraph:honeygraph:
honeymcp:honeymcp:
Orchestrator/dif:dif:
ChipBloc:chipbloc:
HoneySound/intelligence_model:honeysound:
honeyextract:honeyextract:
Honey-Model:honey-model:
honeyapi:honeyapi:
/home/kingchipo/AGDEV/honeyspeak:honeyspeak:
EOF
mkdir -p "$OUT/all"
graphify merge-graphs "${graphs[@]}" --out "$OUT/all/graph.json" | tail -2
