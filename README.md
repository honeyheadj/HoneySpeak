# HoneySpeak

**HoneySpeak v2.3.0** is a natural-language Sanskrit programming and agent-communication language grounded in Pāṇini's *Aṣṭādhyāyī* and the **Honey Model** (`HE-1` / `HE-HGA-04`: *"Many scripts, one mathematics"* — Devanagari and IAST compile bit-for-bit identically to canonical 50-element *varṇamālā* bytes).

Hosted natively on stock **Honey V1 (`hny`)** and **compiled to standalone bare-metal Linux x86-64 ELFs by the sovereign self-hosted HoneySpeakC (`मधुवाक्संकलकः` v1.5.0, 20 pure layers `C1`–`C20`, `11/11` sovereign ELFs, `95`-routine `HNY64` runtime, `17`-tool zero-Python MCP) compiler** with **zero Rust, C, C++, LLVM, Python, or JS** inside the core language and skill architecture. This repository ships the complete **46-library, 12-layer + Native Compiler Bridge** HoneySpeak stack (`libs.list` canonical manifest) — including **C16 recursive `उपयोगः`/`use` module resolution & linking (`resolve`, `compile --resolve`, diamond deduplication, `E010` cycle / `E011` missing / `E012` duplicate symbol) + bilingual desugaring & `file:line:col` caret diagnostics**, **C18 general compiled persistent `--talk` flat-RAM daemons (`compile --talk`, `talk-daemon` serving `50,000` qps Sanskrit Sandhi + `C20` `is_prime`/`twelve(2)` at flat `140 kB` `VmRSS`)**, **C20 95-routine bare-metal quasicrystals/primes/know/crystal & declarative `number`/`know`/`crystal` native compilation**, **full 18/18 pre-compiled bare-metal x86-64 native CLI execution (`./honeyspeak.sh build-native [--verify]`, `22.8×` aggregate, `100%` SHA-256 parity)**, Law-L1 gate, **Layer 12 World Engine**, portable `~/bin/hny_gpu`, the **Unified 8-Skill Architecture**, and all **4 MCP Servers**.

---

## What's New in v2.3.0 — Platform Completion (`C16` Module Linker, `C18` General `--talk` Daemons, `C20` 95-Routine Native Quasicrystals/Primes/Epistemic Codegen)

- **Real Recursive Module Linker (`resolve` / `compile --resolve`):** `उपयोगः`/`upayogaḥ`/`use` recursively resolves and links `.hny` modules across relative paths, `--lib-dir`, and the 46-lib / 20-layer trees with diamond deduplication, `Deva == IAST` canonical SHA-256 identity, and strict bilingual caret diagnostics (`E010` circular import, `E011` missing module, `E012` duplicate symbol).
- **General Persistent Flat-RAM `--talk` Servers (`compile --talk` / `talk-daemon`):** Compiles any HoneySpeak program or library stack into a bare-metal `--talk` daemon with pre-warmed 0-arg constants and turn-scoped `arena_reset` + `SYS_munmap` reclamation (`./honeyspeak.sh talk-daemon` serves live Sanskrit Sandhi + `is_prime` + `twelve(2)` at flat `VmRSS` with `0 kB` drift).
- **Unified Native Quasicrystal, Prime & Epistemic Codegen (`C20` -> `C15` `#86..#95`):** Compiled ELFs natively execute `is_prime`, `primes`, `factors`, `mod_order`, all 6 quasicrystal blocks `square`..`twelve` + general `block(n,c)`/`rank`/`index`/`rotations` (`HE-TWO-01` walls exit `3`), `know_solve`, `crystal_check`, and auto-lowered declarative `number`/`know`/`crystal`/`plant` files (`fuzz/r49_v230_platform_complete.hny`, `test_cli.sh` `38/38 PASS`, `verify_all.sh --quick` ALL PASS).

## Highlights from v2.2.0 — First-Class Bilingual Sanskrit Surface Language, `file:line:col` Diagnostics, General-AST Silicon & Bare-Metal Epistemic Verification

- **Automatic C16 Bilingual Desugaring & `file:line:col` Diagnostics:** Write natural multi-line Sanskrit programs using `स्थापय`/`let` local bindings, `उपयोगः`/`use` imports, nested `यदि...तर्हि...अन्यथा`, and 13 bilingual builtin aliases (`examples/23_bilingual_sanskrit_native.hny`, `fuzz/r48_v220_desugar_bilingual.hny`) — both `honeyspeak.sh` and `honeyspeak_gate.sh` transparently lower them to byte-exact canonical Honey V1 (`Deva == IAST`) and emit bilingual `file:line:col` caret diagnostics on syntax/lexical errors (`PASS=13/13` in `fuzz/test_gate.sh`, `PASS=37/37` in `fuzz/test_cli.sh`).
- **Four New Native CLI Front Doors (`desugar`, `diag`, `silicon-ast`, `check`):** Access all four new sovereign HoneySpeakC `v1.4.0` ELFs directly from `./honeyspeak.sh` — canonical desugaring (`out/hsc_desugar.elf`), bilingual source diagnostics, general-AST compilation to Khronos SPIR-V 1.3 / live 256-bit AVX2 ELF-64 / Verilog-2001 RTL (`out/hsc_unified_silicon.elf`), and bare-metal `--orders 12` epistemic verification (`out/hsc_check.elf`).
- **Library `#46` (`native_compiler.hny`) v2.2.0 Upgrade:** Adds Section 9 (`NK_V22_VERSION = "v2.2.0"`, `NK_HSC_LAYERS_CNT = 19`, `NK_HSC_ELFS_CNT = 10`, `nk_compile_manifest_v22`) alongside all 18/18 pre-compiled native CLI ELFs re-verified under HoneySpeakC `v1.4.0`'s 85-routine `HNY64` Arena Runtime & `hsr_opt_prog` AST optimizer.

## Highlights from v2.1.0 — 18/18 Native CLI ELFs (`crt` & `mover`), Full 46-Lib `run --native`, Cached `ask --native` & 14/14 Builtin Parity

- **18/18 Pre-Compiled Bare-Metal Linux x86-64 CLI ELFs (`out/hs_*.elf`):** Adds **`out/hs_crt.elf`** (`crt` / `घटिकाचक्रम्` / `ghaṭikācakram` — arbitrary-precision 120-bit+ CRT via unmodified Lib #30 `le_true_size`/`le_reach` & Lib #26 `mg_join`/`mg_idem` + `whole()` CRT `#78`, clean wall on inconsistent congruences) and **`out/hs_mover.elf`** (`mover` / `चक्रगतिः` / `cakragatiḥ` — exact 96-bit BigInt `ratio` rotation & analytic bounce collision via unmodified Lib #23 `hm_turn_about`/`hm_meet_bounce_1d`/`hm_wh3`) alongside all 16 existing ELFs. All 18 ELFs compile in `~0.85 s` total (`2.49 MB`) with `~19×` aggregate speedup and **100% byte-for-byte SHA-256 parity** against `~/bin/hny` (`HS_NATIVE=0`).
- **Full 46-Lib Tree-Shaken `run --native` & Cached `ask --native` + REPL:** `run --native <file.hny>` automatically detects unified-library references (standalone files compile directly with zero overhead; multi-def/multi-ask files referencing any of the 46 unified libraries auto-tree-shake via `out/hsc_treeshake.elf`, compile via `out/hsc_compile.elf`, and cache by `(src_stamp + prog_sha256)`). `ask --native '<expr>'` & REPL `:native on/off` / `:ask --native` cache bare-metal ELFs in `/tmp/honeyspeak_cache_${UID}/` (`~1 ms` direct ELF / `~4 ms` REPL warm hit) while `--orders`, `--standing`, and `HS_NATIVE=0` always route to `~/bin/hny` as independent Law L1 referee.
- **Library `#46` (`native_compiler.hny`) v2.1.0 Upgrade:** Adds `NK_V21_VERSION = "v2.1.0"`, `NK_NATIVE_ELFS_CNT = 18`, and the 14/14 bilingual Sanskrit builtin-alias verification table (`NK_BUILTIN_DEVA`/`IAST`/`EN`, `nk_builtin_parity_all == 1`, `0` `until()` loops, `0` collisions) while preserving 100% backward compatibility with Round 45.

## Core Stack Highlights (#39–#46)

| # | Library | Capability |
|---:|---|---|
| 46 | `src/unified/native_compiler.hny` | **HoneySpeakC Native Compiler Bridge (`nk_`/`NK_`, `0` `until()`):** 10/10 bilingual Sanskrit native-program keywords, 8/8 bilingual + English native compiler targets, **14/14 bilingual Sanskrit builtin-alias parity (`nk_builtin_parity_all`, `NK_V21_VERSION = "v2.1.0"`, `NK_NATIVE_ELFS_CNT = 18`)**, $O(1)$ prime-clock text fingerprinting (`HE-NLM-02`), canonical C1 IR descriptor & C7 directive emitter, and bilingual Sanskrit surface program emitter (`Deva == IAST` SHA-256 identical) |
| 39 | `src/unified/world_physics.hny` | $O(1)$ exact kinematics, collisions, Q4 stream-to-vessel containment (`ph_stream_hits_vessel`, `ph_coupled_fill_q4`, `ph_coupled_overflow_q4`), and **general coupled mechanics**: rigid drop/elastic bounce (`ph_impact_time_q4`, `ph_impact_vel_q4`, `ph_bounce_height_q4`), harmonic oscillators (`ph_osc_pos_q4`, `ph_osc_vel_q4`), and Archimedes buoyancy (`ph_buoyancy_submerge_q4`) |
| 40 | `src/unified/world_pbr.hny` | Q8 microfacet PBR, optical materials (glass/water/crystal/metals), multi-light cast shadows, 1-bounce reflections, and Sanskrit *karaṇa*/*viśeṣaṇa* material grammar |
| 41 | `src/unified/world_scene_graph.hny` | Open composable 3D CSG SDF Scene Graph DAG, instancing, automatic AABB bounds, surgical edits, and fast scalar-compiled sphere tracer |
| 42 | `src/unified/world_camera.hny` | Physical cinema camera (5 projections, 6-plane AABB frustum culling, $O(1)$ choreography, ACES filmic curve, DoF) + **ergonomic 3-arg studio builders** (`cm_look`, `cm_studio_cam`) |
| 43 | `src/unified/world_export.hny` | **Declarative N-Node World Compiler** with typed builders (`we_sphere`..`we_pool`, `we_world_from_list`), **natural-language Sanskrit sentence-to-world compiler** (`we_clause_node`, `we_sentences_world`), and unified N-node backends (`we_compile_world_wgsl`, `we_compile_world_glsl`, `we_compile_world_usda`, `we_compile_world_word`) |
| 44 | `src/unified/world_esfr.hny` | **4D Temporal-Spatial ESFR** (`कालस्थैर्यम्`, `ef_eval_tower_4d`) & 1-call-site 3-pass indirect WebGPU WGSL compiler (`ef_compile_world_esfr`, $\le 32\text{ MiB}$ VRAM, up to 64K virtual acuity) |
| 45 | `src/unified/world_audio.hny` | **8-Mode Unified Multimodal World Audio** — Helmholtz pouring (`wa_pour_wav`), rigid-body drop/impact strikes (`आघातः`/`wa_impact_wav`), swirling wind (`पवननादः`), pendulum Doppler resonance (`दोलननादः`), and multi-event soundscape (`समवायः`/`wa_world_wav`) |

---

## Repository Layout

```
HoneySpeak/
├── README.md                    # This guide
├── VERSION                      # v2.3.0
├── libs.list                    # Single canonical 46-library merge manifest (12 layers + native_compiler.hny)
├── CLAUDE.md                    # HoneySpeak-primary workspace rules
├── install.sh                   # Non-destructive installer (8 skills, CLI + hny_gpu links, .mcp.json, verification)
├── honeyspeak.sh                # Interactive CLI, 18/18 bare-metal native CLI engine, cached ask/run --native & REPL
├── honeyspeak_gate.sh           # Law L1 Epistemic Gate (--orders 12, --stepping, --fast, --assert-all, --measure)
├── verify_all.sh                # Consolidated verification runner (--quick / --full: core + 8 skills + gate + GPU)
├── out/                         # Pre-compiled 18/18 bare-metal x86-64 CLI ELFs (`./honeyspeak.sh build-native`, untracked)
├── RELEASE_v1.0.md              # v1.0 release notes
├── UPSTREAM_HANDOFF_MANIFEST.md # Upstream integration manifest (incl. honeymcp/post/ unification plan)
├── src/                         # 46 collision-free unified pure-Honey libraries (12 layers + Lib #46)
├── examples/                    # 23 verified natural-language Sanskrit programs (01..23)
│   ├── 18_vessel_living_rainbow.hny   # The Vessel of the Living Rainbow (32K lunar 96-byte WGSL world)
│   ├── 19_realistic_water_pour.hny    # Sunlit stoneware pitcher pouring crystal-clear water (96B + 4D-ESFR)
│   ├── 20_declarative_water_pour.hny  # 38-line zero-WGSL declarative N-node water pour (96B + 128B 4D-ESFR)
│   ├── 21_sanskrit_world_symphony.hny # Natural-language Sanskrit 5-node world -> WGSL/4D-ESFR/GLSL/USD + impact WAV
│   ├── 22_alien_world_vista.hny       # 21mm ultra-wide alien world vista (16K 4x AA lossless PNG in 8.0 MiB VRAM)
│   └── 23_bilingual_sanskrit_native.hny # First-class bilingual स्थापय/let + nested यदि/तर्हि/अन्यथा native example (Deva == IAST)
├── viewer/                      # Zero-dependency WebGPU Studio: 4D-ESFR Stage-Front (<= 32 MiB) & Tiled 4K/8K/16K
├── spec/                        # HONEYSPEAK_SPEC.md & HONEYSPEAK_API_REFERENCE.md
├── tests/                       # Pre-run prediction SHA-256 sheets + R40..R46 verification reports
├── fuzz/                        # Verification suites (r9..r47), CLI suite (test_cli.sh) & gate suite (test_gate.sh)
├── skills/                      # Complete Unified 8-Skill Architecture (ZERO Python)
│   ├── GLOSSARY.md              # Single-terminology glossary across all 8 skills
│   ├── verify_skills.sh         # Automated frontmatter & terminology linter (19/19 checks)
│   ├── honeyspeak/              # Primary workspace programming skill (v2.3.0)
│   ├── honeyspeakc/             # Self-hosted 20-layer compiler skill (v1.5.0)
│   ├── honeyswarm/              # Zero-Trust twelve-order proof/refutation swarm skill
│   ├── honey-lang-2/            # Host runtime & low-level engine (+ LIGHT_ENGINE, GRAPHICS_METHODS, examples/)
│   ├── honey-extract/           # Honey Extract (hx) page/DSL skill
│   ├── honey-intelligence-model/# HoneyMind (Growth Line + Flow Half) skill
│   ├── honey-auditor/           # Cross-script auditing (HE-AUD-01), canon gate & HoneyGraph
│   └── agent-checklist/         # Per-session HoneySpeak accountability checklist (सूची)
└── mcp/                         # Complete MCP Server Bundle
    ├── README.md                # MCP server setup & verification guide
    ├── mcp_config.template.json # Portable .mcp.json template
    ├── honeymcp/                # Local `honey` MCP server (server.py, method.py, post/, tests)
    ├── graphify/                # `graphify-local` prebuilt HoneySpeak code graph (6,580 nodes, 18,507 edges) + scripts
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
# 1. Build & verify all 18/18 bare-metal x86-64 native CLI ELFs, core, Law-L1 gate & 8 skills
./honeyspeak.sh build-native --verify
./verify_all.sh --quick
./honeyspeak.sh doctor
./fuzz/test_cli.sh
./fuzz/test_gate.sh
./skills/verify_skills.sh

# 2. Integrated HoneySpeakC Native Compiling, 46-Lib `ask/run --native`, `crt` & `mover` (zero Rust/C/Python)
./honeyspeak.sh ask --native 'le_true_size([[3, 2], [5, 3], [7, 2]])'
./honeyspeak.sh run --native my_46lib_program.hny
./honeyspeak.sh crt 3:2 5:3 7:2                                           # or घटिकाचक्रम् / ghaṭikācakram / "[[3, 2], [5, 3], [7, 2]]"
./honeyspeak.sh mover turn 10 0 45                                        # or चक्रगतिः भ्रमणम् / mover meet1d 0 2 5 2 0 10
./honeyspeak.sh shake 'todeva(jn(fromany("इति"), fromany("अपि"), 1))' -o /tmp/min.hny --verify
./honeyspeak.sh compile "लङ्घनम् w=64 m=65537 c0=3 cr=5 ticks=1000000000000 seed=7" --target jump -o /tmp/jump.hny
./honeyspeak.sh compile "प्रमेयम् फर्मा 101 सिद्धम् ।" --target witness --verify
./honeyspeak.sh build elf-x86 --m 1000003 --ticks 1000000000000 --c0 3 --bias 5 --seed 7 -o /tmp/jump.elf
./honeyspeak.sh audit-stepping --strict src/unified/native_compiler.hny
./honeyspeak_gate.sh fuzz/r47_v210_native_ask_run_crt.hny --orders 12 --stepping --fast --assert-all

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

# 3. One-command native GPU rendering (up to 32K + 1:1 --crop), 4D-ESFR video + coupled audio, validation & live players
./honeyspeak.sh render examples/20_declarative_water_pour.hny pour_4k.png --4k --t 4.0
./honeyspeak.sh render examples/22_alien_world_vista.hny alien_16k.png --16k --aa 4 --crop 9600,2400,1920,1080:macro.png
./honeyspeak.sh video examples/20_declarative_water_pour.hny pour.mp4 --1080p --dur 10 --with-pour-audio
./honeyspeak.sh validate-esfr examples/20_declarative_water_pour.hny
./honeyspeak.sh play examples/20_declarative_water_pour.hny               # native X11/Vulkan live player
./honeyspeak.sh studio examples/20_declarative_water_pour.hny             # live 4D-ESFR WebGPU Studio
./honeyspeak.sh pour-wav pour.wav                                         # pure-Honey Helmholtz pouring WAV
./honeyspeak.sh world-wav "आघातः" impact.wav 1 8000 128 160 440 1          # 8-mode bilingual Sanskrit world WAV
./honeyspeak_gate.sh examples/21_sanskrit_world_symphony.hny --assert-all # strict Law-L1 gate on 5-node Sanskrit world

# 4. Install skills (Antigravity + Claude), CLI symlinks, and portable .mcp.json
./install.sh --dry-run
./install.sh --verify
```

See [spec/HONEYSPEAK_API_REFERENCE.md](spec/HONEYSPEAK_API_REFERENCE.md), [mcp/README.md](mcp/README.md), and `./install.sh --help` for full API documentation and custom installation options.
