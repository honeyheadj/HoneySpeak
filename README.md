# HoneySpeak

**HoneySpeak** is a natural-language Sanskrit programming and agent-communication language grounded in Pāṇini's *Aṣṭādhyāyī* and the **Honey Model** (`HE-1` / `HE-HGA-04`: *"Many scripts, one mathematics"* — Devanagari and IAST compile bit-for-bit identically to canonical 50-element *varṇamālā* bytes).

Hosted natively on stock **Honey V1 (`hny`)** with **zero Python** inside the core language and skill architecture. This repository ships the complete HoneySpeak stack together with the **Unified 6-Skill Architecture** and all **3 MCP Servers** (`honey`, `graphify-local`, `memory`).

---

## Repository Layout

```
HoneySpeak/
├── README.md                    # This guide
├── VERSION                      # v1.3.0
├── CLAUDE.md                    # HoneySpeak-primary workspace rules
├── install.sh                   # Non-destructive installer (skills, CLI links, .mcp.json, verification)
├── honeyspeak.sh                # Interactive CLI & REPL (17 subcommands, auto-merges all 43 libs)
├── honeyspeak_gate.sh           # Law L1 Epistemic Gate (hny check + hny run + --orders 12)
├── verify_all.sh                # Verification runner (--quick / --full)
├── RELEASE_v1.0.md              # v1.0 release notes
├── UPSTREAM_HANDOFF_MANIFEST.md # Upstream integration manifest
├── src/                         # 43 collision-free unified pure-Honey libraries (12 layers, 9,101 lines, 5,418 symbols)
├── examples/                    # 16 verified natural-language Sanskrit programs (01..16)
├── viewer/                      # Zero-dependency interactive tiled 4K/8K/16K WebGPU viewer (index.html, <= 16 MiB VRAM)
├── spec/                        # HONEYSPEAK_SPEC.md (v1.3) & HONEYSPEAK_API_REFERENCE.md
├── tests/                       # 38 pre-run prediction sheets & SHA-256 hashes
├── fuzz/                        # Verification suites (r9..r38) & CLI test suite (test_cli.sh)
├── skills/                      # Complete Unified 6-Skill Architecture (ZERO Python)
│   ├── GLOSSARY.md              # Single-terminology glossary across all skills
│   ├── verify_skills.sh         # Automated frontmatter & terminology linter (16/16 checks)
│   ├── honeyspeak/              # Primary workspace programming skill
│   ├── honey-lang-2/            # Host runtime & low-level engine (+ LIGHT_ENGINE, GRAPHICS_METHODS, examples/)
│   ├── honey-extract/           # Honey Extract (hx) page/DSL skill
│   ├── honey-intelligence-model/# HoneyMind (Growth Line + Flow Half) skill
│   ├── honey-auditor/           # Cross-script auditing (HE-AUD-01), canon gate & HoneyGraph
│   └── agent-checklist/         # Per-session HoneySpeak accountability checklist (सूची)
└── mcp/                         # Complete MCP Server Bundle
    ├── README.md                # MCP server setup & verification guide
    ├── mcp_config.template.json # Portable .mcp.json template
    ├── honeymcp/                # Local `honey` MCP server (server.py, method.py, post/, tests)
    ├── graphify/                # `graphify-local` prebuilt HoneySpeak code graph (4,744 nodes, 12,798 edges) + scripts
    └── memory/                  # `memory` MCP server knowledge graph seeds (memory.jsonl & honeyspeak_seed.jsonl)
```

---

## Prerequisites

- **Required for HoneySpeak core:** Stock **Honey V1 (`hny`)** binary (`~/bin/hny` or `$HNY` on `PATH`) + standard POSIX coreutils (`bash`, `sha256sum`, `awk`, `grep`). **Zero Python is needed to run HoneySpeak itself.**
- **Optional for bundled MCP servers:**
  - `honey` MCP: `python3` (stdlib only) + a local `HONEY_ROOT` workspace (`Honey-Model/`, `Honey Lang2/`, etc.).
  - `graphify-local` MCP: `graphify-mcp` (`graphify` CLI).
  - `memory` MCP: Node.js (`npx -y @modelcontextprotocol/server-memory@2.2.3`).

---

## Quickstart

```bash
# 1. Verify HoneySpeak core & unified 6-skill architecture
./verify_all.sh --quick
./skills/verify_skills.sh

# 2. Try natural-language Sanskrit programming (Devanagari or IAST)
./honeyspeak.sh parse "रामः वनम् गच्छति"
./honeyspeak.sh sandhi "इति" "अपि"
./honeyspeak.sh meter "धर्मक्षेत्रे कुरुक्षेत्रे समवेता युयुत्सवः"
./honeyspeak.sh mat "स्निग्धेन सुवर्णेन गोलः"
./honeyspeak.sh world "गोलः" "सुवर्णेन" out.ppm 0
./honeyspeak.sh cam "चित्रपटः" cam.ppm 0 --dof
./honeyspeak.sh export wgsl out.wgsl   # load in viewer/index.html for interactive tiled 4K/8K/16K WebGPU
./honeyspeak_gate.sh examples/01_grammar_vkvak.hny
./honeyspeak.sh repl

# 3. Install skills (Antigravity + Claude), CLI symlinks, and portable .mcp.json
./install.sh --dry-run
./install.sh --verify
```

See [mcp/README.md](mcp/README.md) and `./install.sh --help` for custom MCP and skill installation options.
