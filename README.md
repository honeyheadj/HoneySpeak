# HoneySpeak

**HoneySpeak v1.5.0** is a natural-language Sanskrit programming and agent-communication language grounded in Pāṇini's *Aṣṭādhyāyī* and the **Honey Model** (`HE-1` / `HE-HGA-04`: *"Many scripts, one mathematics"* — Devanagari and IAST compile bit-for-bit identically to canonical 50-element *varṇamālā* bytes).

Hosted natively on stock **Honey V1 (`hny`)** with **zero Python** inside the core language and skill architecture. This repository ships the complete **45-library, 12-layer** HoneySpeak stack — including the **Layer 12 Declarative N-Node World-to-4D-ESFR Compiler**, **Coupled Physics & Unified Multimodal World Audio**, native `hny_gpu` production GPU rendering/video/live-playback integration, the **Unified 6-Skill Architecture**, and all **3 MCP Servers** (`honey`, `graphify-local`, `memory`).

---

## What's New in v1.5.0 — Layer 12 World Engine (#39–#45)

| # | Library | Layer 12 Capability |
|---:|---|---|
| 39 | `src/unified/world_physics.hny` | $O(1)$ exact kinematics, collisions, pure-scalar ray-marcher, and **Q4 coupled stream-to-vessel collision & containment physics** (`ph_fall_time_q4`, `ph_stream_landing_x_q4`, `ph_stream_hits_vessel`, `ph_coupled_fill_q4`, `ph_coupled_overflow_q4`) |
| 40 | `src/unified/world_pbr.hny` | Q8 microfacet PBR, optical materials (glass/water/crystal/metals), multi-light cast shadows, 1-bounce reflections, and Sanskrit *karaṇa*/*viśeṣaṇa* material grammar |
| 41 | `src/unified/world_scene_graph.hny` | Open composable 3D CSG SDF Scene Graph DAG, instancing, automatic AABB bounds, surgical edits, and fast scalar-compiled sphere tracer |
| 42 | `src/unified/world_camera.hny` | Physical cinema camera (5 projections, 6-plane AABB frustum culling, $O(1)$ choreography, ACES filmic curve, vignetting, and deterministic 4-tap thin-lens DoF) |
| 43 | `src/unified/world_export.hny` | **Declarative N-Node World Compiler** (`we_node_skt`, `we_compile_world_wgsl` — 12 shapes & 18 procedural optical materials, zero hand-written WGSL) plus WGSL, GLSL 450, and Pixar OpenUSD (`#usda 1.0`) exporters |
| 44 | `src/unified/world_esfr.hny` | **4D Temporal-Spatial ESFR** (`कालस्थैर्यम्`, `ef_eval_tower_4d`) & 1-call-site 3-pass indirect WebGPU WGSL compiler (`ef_compile_world_esfr`, $\le 32\text{ MiB}$ VRAM, up to 64K virtual acuity) |
| 45 | `src/unified/world_audio.hny` | **Unified Multimodal World Audio** — physics-coupled Helmholtz cavity resonance (`wa_helmholtz_hz`), Minnaert bubble chirps, and pure-Honey 16-bit PCM RIFF/WAVE synthesis (`wa_pour_wav`, `wa_mode_wav`) driven by the same clock as the visual world |

---

## Repository Layout

```
HoneySpeak/
├── README.md                    # This guide
├── VERSION                      # v1.5.0
├── CLAUDE.md                    # HoneySpeak-primary workspace rules
├── install.sh                   # Non-destructive installer (skills, CLI links, .mcp.json, verification)
├── honeyspeak.sh                # Interactive CLI & REPL (auto-merges all 45 libs + native hny_gpu commands)
├── honeyspeak_gate.sh           # Law L1 Epistemic Gate (hny check + hny run + --orders 12)
├── verify_all.sh                # Verification runner (--quick / --full)
├── RELEASE_v1.0.md              # v1.0 release notes
├── UPSTREAM_HANDOFF_MANIFEST.md # Upstream integration manifest
├── src/                         # 45 collision-free unified pure-Honey libraries (12 layers, 9,726 lines, 5,756 symbols)
├── examples/                    # 20 verified natural-language Sanskrit programs (01..20)
│   ├── 18_vessel_living_rainbow.hny   # The Vessel of the Living Rainbow (photorealistic 96-byte WGSL world)
│   ├── 19_realistic_water_pour.hny    # Sunlit stoneware pitcher pouring crystal-clear water (96B + 4D-ESFR)
│   └── 20_declarative_water_pour.hny  # 38-line zero-WGSL declarative N-node water pour (96B + 128B 4D-ESFR)
├── viewer/                      # Zero-dependency WebGPU Studio: 4D-ESFR Stage-Front (<= 32 MiB) & Tiled 4K/8K/16K
├── spec/                        # HONEYSPEAK_SPEC.md & HONEYSPEAK_API_REFERENCE.md (v1.5.0, all 45 libs)
├── tests/                       # 39 pre-run prediction SHA-256 sheets + R41 coupled physics/audio verification
├── fuzz/                        # Verification suites (r9..r41) & CLI test suite (test_cli.sh)
├── skills/                      # Complete Unified 6-Skill Architecture (ZERO Python)
│   ├── GLOSSARY.md              # Single-terminology glossary across all skills
│   ├── verify_skills.sh         # Automated frontmatter & terminology linter (16/16 checks)
│   ├── honeyspeak/              # Primary workspace programming skill (v1.5.0)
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
- **Optional for native GPU rendering, video & live player:** `hny_gpu` production binary (`~/HoneyDev/Honey Lang2/honey/target/release/hny_gpu` or `$HNY_GPU`) + `ffmpeg` (for MP4 encoding) + `node` (for `studio` local HTTP serving).
- **Optional for bundled MCP servers:**
  - `honey` MCP: `python3` (stdlib only) + a local `HONEY_ROOT` workspace (`Honey-Model/`, `Honey Lang2/`, etc.).
  - `graphify-local` MCP: `graphify-mcp` (`graphify` CLI).
  - `memory` MCP: Node.js (`npx -y @modelcontextprotocol/server-memory@2.2.3`).

---

## Quickstart

```bash
# 1. Verify HoneySpeak core, CLI & unified 6-skill architecture
./verify_all.sh --quick
./fuzz/test_cli.sh
./skills/verify_skills.sh

# 2. Natural-language Sanskrit programming (Devanagari or IAST — bit-for-bit identical)
./honeyspeak.sh parse "रामः वनम् गच्छति"
./honeyspeak.sh sandhi "इति" "अपि"
./honeyspeak.sh meter "धर्मक्षेत्रे कुरुक्षेत्रे समवेता युयुत्सवः"
./honeyspeak.sh mat "स्निग्धेन सुवर्णेन गोलः"
./honeyspeak.sh world "गोलः" "सुवर्णेन" out.ppm 0
./honeyspeak.sh cam "चित्रपटः" cam.ppm 0 --dof
./honeyspeak.sh export wgsl out.wgsl
./honeyspeak.sh esfr out_esfr.wgsl
./honeyspeak_gate.sh examples/20_declarative_water_pour.hny --assert-pass
./honeyspeak.sh repl

# 3. One-command native GPU rendering, 4D-ESFR video + coupled audio, validation & live players
./honeyspeak.sh render examples/20_declarative_water_pour.hny pour_4k.png --4k --t 4.0
./honeyspeak.sh video examples/20_declarative_water_pour.hny pour.mp4 --1080p --dur 10 --with-pour-audio
./honeyspeak.sh validate-esfr examples/20_declarative_water_pour.hny
./honeyspeak.sh play examples/20_declarative_water_pour.hny               # native X11/Vulkan live player
./honeyspeak.sh studio examples/20_declarative_water_pour.hny             # live 4D-ESFR WebGPU Studio
./honeyspeak.sh pour-wav pour.wav                                         # pure-Honey Helmholtz pouring WAV

# 4. Install skills (Antigravity + Claude), CLI symlinks, and portable .mcp.json
./install.sh --dry-run
./install.sh --verify
```

See [spec/HONEYSPEAK_API_REFERENCE.md](spec/HONEYSPEAK_API_REFERENCE.md), [mcp/README.md](mcp/README.md), and `./install.sh --help` for full API documentation and custom installation options.
