# HoneySpeak v1.7.0 Distribution — Unified 4-MCP Servers Guide

This folder configures all **four** MCP servers used alongside **HoneySpeak v1.7.0** (46 unified libraries), **HoneySpeakC v0.4.3** (13 self-hosted compiler layers), and the **Unified 8-Skill Architecture**:

| Server Name | Implementation | What It Serves |
|---|---|---|
| **`honeyspeakc`** | `{{HSC_DIR}}/mcp_server.sh` (`v0.4.3`, **100% pure HoneySpeak + Bash + `jq`**, `0` Python/Rust/Node) | 12 first-class native compiler tools: `hsc_dispatch` (`15/15` Deva == IAST), `hsc_compile_witness` (`C13 v0.4.2`, 32 families / 36 kinds), `hsc_parse`, `hsc_treeshake`, `hsc_jump`, `hsc_spirv` (6 GPU shaders incl. `C12 v0.5` `ico`), `hsc_silicon` (20 bare-metal ELFs incl. `holo-x86`/`snf-x86`/`ico-x86` & RISC-V RVV), `hsc_netlist`, `hsc_gate`, `hsc_self_host`, `hsc_audit_stepping`, and `hsc_graphify`. |
| **`honey`** | `honeymcp/server.py` (`python3`, stdlib only) | Honey Model theorem registry (`honey_define`, `honey_result`), HoneyGraph (`honey_graph`), Honey V1 runner (`honey_run`, `honey_shape`, `honey_audit`), docs (`honey_language` incl. `doc="honeyspeak"`, `doc="honeyspeakc"`, `doc="honeyspeak_api"`, `doc="honeyspeak_spec"`, `doc="honeyspeakc_spec"`, `doc="honeyspeakc_arch"`, `doc="glossary"`), and agent post (`honey_post`, `honey_say`, `honey_keep`, `honey_book`). |
| **`graphify-local`** | `graphify-mcp` over `{{HSC_DIR}}/graphify-out/graph.json` | Unified zero-Python AST & symbol call-graph across all 46 HoneySpeak libs + 13 HoneySpeakC layers + HoneySwarm (`19,500+` nodes, `57,800+` edges). Rebuilt with zero Python via `{{HSC_DIR}}/build_graphify.sh` or the `hsc_graphify` MCP tool. |
| **`memory`** | `@modelcontextprotocol/server-memory@2.2.3` (`npx`) over `memory/memory.jsonl` | Persistent cross-session knowledge graph seeded with HoneySpeak, HoneySpeakC, HoneySwarm, Honey V1, Honey Model, and the 8 unified skills. |

---

## Generating `.mcp.json`

Run from the HoneySpeak repo root:
```bash
./install.sh --mcp-only --mcp-out ./my-workspace/.mcp.json --honey-root /path/to/HoneyDev --hsc-dir /path/to/honeyspeakc
```
Or copy `mcp_config.template.json` and replace:
- `{{DIST_DIR}}` — absolute path to `/home/kingchipo/AGDEV/honeyspeak`
- `{{HSC_DIR}}` — absolute path to `/home/kingchipo/AGDEV/honeyspeakc`
- `{{HONEY_ROOT}}` — absolute path to `/home/kingchipo/HoneyDev`
- `{{GRAPHIFY_MCP}}` — path to `graphify-mcp` (e.g. `~/.local/bin/graphify-mcp`)
- `{{MEMORY_FILE}}` — path to `memory.jsonl` (or `honeyspeak_seed.jsonl`)

---

## Rebuilding the Unified Graphify Graph (Zero Python)

After editing any `.hny` library across `honeyspeak/`, `honeyspeakc/`, or `HoneySwarm/`:
```bash
/home/kingchipo/AGDEV/honeyspeakc/build_graphify.sh
# or via CLI:
./honeyspeak.sh build graphify
```

---

## Smoke-Testing Both Local MCP Servers

```bash
# 1. Pure-HoneySpeak honeyspeakc MCP v0.4.3 (12 tools, 0 Python)
printf '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2024-11-05"}}\n{"jsonrpc":"2.0","id":2,"method":"tools/list","params":{}}\n' \
  | /home/kingchipo/AGDEV/honeyspeakc/mcp_server.sh

# 2. Local honey MCP server
HONEY_ROOT=/home/kingchipo/HoneyDev HONEYSPEAK_ROOT=/home/kingchipo/AGDEV/honeyspeak HONEYSPEAKC_ROOT=/home/kingchipo/AGDEV/honeyspeakc \
  python3 -B mcp/honeymcp/server.py <<< '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{}}'
```
