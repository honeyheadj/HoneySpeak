# HoneySpeak v1.6.0 Distribution — MCP Servers Guide

This folder bundles all three MCP servers used alongside **HoneySpeak v1.6.0** and the Unified 6-Skill Architecture:

| Server Name | Implementation | What It Serves |
|---|---|---|
| **`honey`** | `honeymcp/server.py` (`v0.12.0`, `python3`, stdlib only) | Honey Model theorem registry (`honey_define`, `honey_result`), HoneyGraph (`honey_graph`), Honey V1 runner (`honey_run`, `honey_shape`, `honey_audit`), docs (`honey_language` including `doc="honeyspeak"`, `doc="honeyspeak_api"`, `doc="honeyspeak_spec"`, `doc="glossary"`), and agent post (`honey_post`, `honey_say`, `honey_keep`, `honey_book`). |
| **`graphify-local`** | `graphify-mcp` over `graphify/honeyspeak/graphify-out/graph.json` | AST & symbol dependency graph of HoneySpeak (**6,580 nodes, 18,507 edges** covering all **45 unified `.hny` libraries** in `libs.list`, **22 verified examples**, `6,182` HoneySpeak symbols, and bash CLI/gate). Also includes `enrich_honeyspeak.py` and `refresh.sh` to rebuild or merge with other Honey repos. |
| **`memory`** | `@modelcontextprotocol/server-memory@2.2.3` (`npx`) over `memory/memory.jsonl` | Persistent cross-session knowledge graph seeded with HoneySpeak v1.6.0 (12 layers, 45 unified libraries, Layer 12 World Engine / 4D-ESFR / 8-mode world audio, `hny_gpu`), Honey V1, Honey Model, the 6 unified skills, Graphify, HoneyMem, HoneySound, and HoneyMind. |

---

## Generating `.mcp.json`

Run from the bundle root:
```bash
./install.sh --mcp-only --mcp-out ./my-workspace/.mcp.json --honey-root /path/to/HoneyDev
```
Or copy `mcp_config.template.json` and replace:
- `{{DIST_DIR}}` — absolute path to the unpacked HoneySpeak v1.6.0 directory (also wired into `HONEYSPEAK_ROOT` for `honey_language`)
- `{{HONEY_ROOT}}` — absolute path to your `HoneyDev` workspace (containing `Honey-Model/`, `Honey Lang2/`, etc.)
- `{{GRAPHIFY_MCP}}` — path to `graphify-mcp` (e.g. `~/.local/bin/graphify-mcp` or `graphify-mcp`)
- `{{MEMORY_FILE}}` — either `{{DIST_DIR}}/mcp/memory/memory.jsonl` (full Honey ecosystem seed) or `{{DIST_DIR}}/mcp/memory/honeyspeak_seed.jsonl` (HoneySpeak-only seed)

---

## Rebuilding the HoneySpeak Graphify Graph

If you modify any `.hny` library or example inside `honeyspeak/`:
```bash
graphify extract ./honeyspeak --code-only --out ./mcp/graphify/honeyspeak
python3 -B ./mcp/graphify/enrich_honeyspeak.py ./honeyspeak ./mcp/graphify/honeyspeak/graphify-out/graph.json
```
To merge HoneySpeak with a full multi-repo Honey workspace, run `mcp/graphify/refresh.sh` from `$HONEY_ROOT/graphify/`.

---

## Smoke-Testing the `honey` MCP Server

```bash
HONEY_ROOT=/path/to/HoneyDev HONEYSPEAK_ROOT=/home/kingchipo/AGDEV/honeyspeak \
  python3 -B mcp/honeymcp/server.py <<< '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{}}'
```
