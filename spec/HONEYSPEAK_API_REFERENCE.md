# HoneySpeak — Complete API Reference (v2.3.0)

- **Role:** Primary programming and agent-communication language across the Honey workspace (`CLAUDE.md`, `GEMINI.md`)
- **Compiler & Host Runtime:** Self-hosted **HoneySpeakC (`मधुवाक्संकलकः` v1.5.0, 20 pure `.hny` layers `C1`–`C20`, `11/11` sovereign ELFs, `95`-routine `HNY64` runtime, `17`-tool zero-Python MCP)** + stock **Honey V1 (`hny`)** independent Law-L1 referee (`~/bin/hny`) + portable native `hny_gpu` production GPU binary (`~/bin/hny_gpu` / `$HNY_GPU`)
- **Unified Stack:** **46** collision-free pure-Honey libraries across **12** layers + Library `#46` (`native_compiler.hny` v2.3.0) via canonical manifest `libs.list` (`10,116` source lines, `0` duplicate symbols across `30,601` ecosystem symbols, `0` Python in core & skills), backed by **18/18 pre-compiled bare-metal x86-64 native CLI ELFs** (`./honeyspeak.sh build-native --verify`, `22.8×` aggregate, `100%` SHA-256 parity with `HS_NATIVE=0`) + persistent `talk-daemon`
- **Core Invariant (`HE-1` / `HE-HGA-04`):** *"Many scripts, one mathematics."* Devanagari and IAST compile bit-for-bit identically to canonical 50-element Pāṇinian *varṇamālā* codes (`0..49` stored as bytes `48..97`). Use explicit middle dot `·` (`U+00B7`) in IAST only to separate adjacent colliding *varṇas* (`a·i`, `a·u`, `k·ha`).
- **Source Verification:** Every symbol signature documented below is verified directly against the 46 `.hny` libraries listed in `libs.list`.

---

## 1. Interactive CLI & REPL (`honeyspeak.sh`)

`honeyspeak.sh` dispatches transparently to pre-compiled bare-metal x86-64 ELFs (`out/hs_*.elf`, `HS_NATIVE=auto|1|0`), auto-desugars `C16` bilingual Sanskrit syntax (`स्थापय`/`let`, `उपयोगः`/`use`, multi-line defs), auto-tree-shakes all 46 unified libraries via `out/hsc_treeshake.elf`, and routes `--orders`/`--standing`/`HS_NATIVE=0` to stock `~/bin/hny` as independent Law L1 referee.

### Subcommands

| Command | Description |
|---|---|
| `./honeyspeak.sh` | Open interactive REPL (`honeyspeak>`) with `:native on/off`, `:crt`, `:mover` |
| `./honeyspeak.sh build-native [--verify]` | Build all `18/18` bare-metal x86-64 CLI ELFs (`out/hs_*.elf`) & verify SHA-256 parity vs `HS_NATIVE=0` |
| `./honeyspeak.sh ask [--native] <expr> [--values] [--orders N]` | Evaluate any HoneySpeak expression (cached bare-metal ELF under `--native`) |
| `./honeyspeak.sh run [--native] <file.hny> [--values] [--orders N] [-- args...]` | Run a `.hny` file (auto-desugars `C16`; `--native` compiles standalone or 46-lib tree-shaken ELFs) |
| `./honeyspeak.sh resolve <file.hny> [--lib-dir <dir>]... [-o out.hny]` | C16 recursive `उपयोगः`/`upayogaḥ`/`use` module linker (diamond dedup, `E010` cycle / `E011` missing / `E012` dup) |
| `./honeyspeak.sh desugar <file.hny> [--resolve] [-o out.hny]` | C16 bilingual Sanskrit desugarer (`स्थापय`/`let`, `उपयोगः`/`use`, multi-line -> canonical `Deva == IAST` Honey V1) |
| `./honeyspeak.sh diag <file.hny>` | C16 bilingual `file:line:col` caret diagnostics (`E001–E012`, `W008–W009`) |
| `./honeyspeak.sh talk-daemon [--build-only] [-o out.elf]` | C18 persistent flat-RAM bare-metal Sanskrit+`C20` `--talk` server (`50,000` qps Sandhi + `is_prime` + `twelve(2)`) |
| `./honeyspeak.sh silicon-ast <file.hny> --target avx2\|spirv\|verilog -o <out>` | C17 unified general-AST silicon compiler (`out/hsc_unified_silicon.elf`) |
| `./honeyspeak.sh check <file.hny> [--orders 12] [...]` | C19 bare-metal Honey V1 semantic & epistemic verifier (`out/hsc_check.elf`) |
| `./honeyspeak.sh crt <m1:r1> <m2:r2> ...` (`घटिकाचक्रम्`) | Arbitrary-precision 120-bit+ CRT solver (`out/hs_crt.elf`, `join`/`idem`/list modes) |
| `./honeyspeak.sh mover <turn\|meet1d\|wh3> ...` (`चक्रगतिः`) | Exact 96-bit rational rotation & analytic bounce collision (`out/hs_mover.elf`) |
| `./honeyspeak.sh compile <src> [--resolve] [--talk] --target native\|jump\|spirv\|witness -o <out> [--verify] [--run]` | Integrated HoneySpeakC `v1.5.0` 95-routine native compiler bridge (incl. C20 quasicrystals/primes/know & declarative ELFs) |
| `./honeyspeak.sh shake <expr> -o <out.hny> [--verify]` | Tree-shake all 46 libraries down to minimal reachable closure via `out/hsc_treeshake.elf` |
| `./honeyspeak.sh audit-stepping [--strict] [path]` | Zero-slow-stepping linearity audit (`out/hsc_audit_stepping.elf`) |
| `./honeyspeak.sh doctor` | Instant ecosystem health check (`v2.2.0`, `46` libs, `0` collisions, `18/18` ELFs, `HoneySpeakC v1.4.0`, `skills_ok=1`) |
| `./honeyspeak.sh word <deva\|iast>` | Reverse-analyze a Sanskrit word across all 7 strata (`paricaya_any`) |
| `./honeyspeak.sh parse "<sentence>"` | Parse Sanskrit sentence (`scene_check` + `tour_check`) |
| `./honeyspeak.sh sandhi <w1> <w2>` | External Pāṇinian sandhi in both Devanagari & IAST (`jn`) |
| `./honeyspeak.sh meter "<verse>"` | 16-syllable Anuṣṭubh meter weights, cadence & wall check (`sd_anustubh_*`) |
| `./honeyspeak.sh next <n1> <n2> ...` | 4-form modular sequence induction (`lean` / `even` / `none`, `ir_*`) |
| `./honeyspeak.sh stem <name>` | Foreign-name-to-Sanskrit stemmer (`in_skt_stem`) |
| `./honeyspeak.sh mat "<sentence>" [--values]` | PBR material & *karaṇa*/*viśeṣaṇa* standing check (`pm_mat_check`, `pm_sentence_mat`) |
| `./honeyspeak.sh wav "<text>" <out.wav> [N=2000] [Hz=8000]` | Pure-Honey 16-bit PCM RIFF/WAVE `.wav` export (`sd_sanskrit_tone_wav`) |
| `./honeyspeak.sh pour-wav <out.wav> [dur_s=10] [hz=16000] [hits=1]` | Pure-Honey physics-coupled Helmholtz water-pour 16-bit PCM `.wav` export (`wa_pour_wav`, Lib #45) |
| `./honeyspeak.sh world-wav <mode> <out.wav> [dur_s=2] [hz=8000] [p0..p3]` | Pure-Honey 8-mode bilingual Sanskrit world audio `.wav` (`wa_world_wav`, Lib #45: pour/fill/overflow/silence/impact/wind/oscillator/samavāya) |
| `./honeyspeak.sh film "<sent>" <out.ppm> [--480p\|--hd\|--1080p] [frame=36]` | 2D Sanskrit film frame P6 PPM (`nm_film_ppm*` / `nf_film_ppm_1080p`) |
| `./honeyspeak.sh shape <word> <out.ppm> [tick=0]` | 3D CSG solid or $O(1)$ wave P6 PPM (`गोलः`/`golaḥ`/`घनः`/`तरङ्गः`) |
| `./honeyspeak.sh world <shape> <material> <out.ppm> [tick=0]` | Unified physics + PBR + cast-shadow + 1-bounce reflection 240×180 P6 PPM (`pm_render_world_ppm`) |
| `./honeyspeak.sh cam <preset> <out.ppm> [tick=0] [--dof]` | Physical cinema camera preset render (`cm_lens_preset` + `cm_render_world_ppm` / `cm_render_dof_ppm`) |
| `./honeyspeak.sh export <wgsl\|glsl\|usda\|sanskrit> <out> [shape] [mat] [preset] [tick=0]` | Export WGSL / GLSL 450 compute shader or Pixar OpenUSD `#usda 1.0` (`we_export_word`) |
| `./honeyspeak.sh esfr <out.wgsl> [shape] [mat] [preset] [tick=0]` | Export 3-pass indirect 4D-ESFR WebGPU WGSL (`ef_emit_esfr_wgsl`) |
| `./honeyspeak.sh render <scene.hny\|shader.wgsl> <out.png\|out.ppm> [flags]` | Native `hny_gpu` GPU still render (`--hd`/`--1080p`/`--4k`/`--8k`/`--16k`/`--32k`, `--w`/`--h`, `--aa`, `--t`, `--expr`, `--eye`, `--look`, `--focal`, `--ev`, `--crop`) |
| `./honeyspeak.sh video <scene.hny\|shader.wgsl> <out.mp4> [flags]` | Native `hny_gpu` 4D Temporal-ESFR MP4 render (`--720p`..`--16k`, `--fps`, `--dur`/`--frames`, `--aa`, `--t0`, `--no-temporal`, `--audio WAV`, `--with-pour-audio`, `--expr`, `--eye`/`--look`/`--focal`/`--ev`, `--no-gate`) |
| `./honeyspeak.sh validate-esfr <scene.hny\|shader_esfr.wgsl> [--expr SYM] [flags]` | Validate 4D-ESFR WGSL shader via `hny_gpu validate` (`--w`, `--h`, `--stages`, `--t0`, `--t1`, `--out`) |
| `./honeyspeak.sh play <scene.hny\|shader.wgsl> [flags]` | Native X11/Vulkan live interactive player via `hny_gpu play` (`--esfr`, `--expr SYM`, `--w`, `--h`, `--stages`, `--dur`, `--speed`, `--eye`, `--look`, `--focal`, `--ev`, `--smoke-frames`; drag orbit, wheel zoom, Space pause, `R` reset, `T` temporal, `H` heatmap, `Q`/`Esc` quit) |
| `./honeyspeak.sh studio [scene.hny\|shader_esfr.wgsl] [--port P] [--no-open] [--check]` | Launch local Node.js static server for the live WebGPU 4D-ESFR Studio (`viewer/index.html`) |
| `./honeyspeak.sh libs` | List all 46 unified libraries in canonical `libs.list` merge order |
| `./honeyspeak.sh help` | Print CLI and REPL help |

### REPL Colon Commands

`:ask [--native] <expr>` (or `= <expr>`), `:native on|off`, `:crt <args>`, `:mover <args>`, `:word <w>`, `:parse <sent>`, `:sandhi <w1> <w2>`, `:meter <verse>`, `:next <n1 n2 ...>`, `:stem <name>`, `:mat <sent>`, `:wav <out.wav> <text>`, `:pour-wav <out.wav> [dur_s] [hz] [hits]`, `:world-wav <mode> <out.wav> [dur_s] [hz] [p0..p3]`, `:film <out.ppm> <sent>`, `:shape <word> <out.ppm> [tick]`, `:world <shape> <mat> <out.ppm> [tick]`, `:cam <preset> <out.ppm> [tick] [--dof]`, `:export <fmt> <out> [shape] [mat] [preset] [tick]`, `:esfr <out.wgsl> [shape] [mat] [preset] [tick]`, `:render <in> <out> [flags]`, `:video <in> <out.mp4> [flags]`, `:play <in> [flags]`, `:validate-esfr <in> [flags]`, `:studio [in] [flags]`, `:values on|off`, `:libs`, `:help`, `:quit`.

---

## 2. Law L1 Epistemic Gate (`honeyspeak_gate.sh`) & Verifier (`verify_all.sh`)

### Law L1 Gate

```bash
./honeyspeak_gate.sh <candidate.hny> [--orders N] [--pure-lib] [--stepping] [--fast] [--assert-pass] [--assert-all] [--measure] [--verbose]
```

- **Exit codes:** `0` = `ADMITTED`, `1` = `REFUSED (<reason>)`.
- **Flags:**
  - `--orders N` (default `12`): checks line-order invariance across `N` permutations (`--orders 0` skips).
  - `--pure-lib`: enforces zero top-level side-effect keywords (`ask`, `flow on`, `state`, `crystal`, `number`, `know`, `plant`, `file`) and accepts clean merge + `hny check` without requiring `ask`.
  - `--assert-pass`: refuses if any `*_PASS` or `*_OK` tagged `ask` evaluates to `0`.
  - `--assert-all`: strict assertion check — refuses if **any** decided `ask` evaluates to `0` (or `[..., 0]`), closing the `_PASS`/`_OK` naming loophole.
  - `--measure`: prints Honey V1's own yield, locality, and invariance metrics via `hny measure`.
  - `--verbose`: prints full `hny run` output before gating.
- **Refusal classes (9):** `missing-file`, `bad-args`, `pure-lib-violation`, `symbol-collision`, `merge-error`, `check/syntax`, `no-asks`, `problem` / `wall` / `choice` / `not-all-decided`, `assertion-zero`, `order-drift`.

### Consolidated Verification Runner & Automated Suites

```bash
./verify_all.sh --quick   # Zero-Python core+skills audit, 0 collisions across 45 libs (libs.list), 42 .pred.sha256 (>=R42 enforced), R30/R31/R35..R42 masters, Ex18..Ex22 gate, skills linter, test_gate.sh, hny_gpu validate & world-wav Deva==IAST parity
./verify_all.sh --full    # Everything in --quick PLUS all unified suites (r9..r42) on all 45 libraries
./fuzz/test_cli.sh        # Automated CLI wrapper verification suite (honeyspeak.sh)
./fuzz/test_gate.sh       # Automated Law L1 gate refusal & --assert-all regression suite (7/7 checks)
./skills/verify_skills.sh # Unified 6-skill architecture frontmatter & terminology audit (16/16 checks)
```

---

## 3. 45-Library Summary Index

| # | Library | Layer | Prefix | Lines | Symbols |
|---:|---|---|---|---:|---:|
| 1 | `src/unified/core.hny` | 1–2: Varṇamālā, Sandhi, Declensions, Samāsa, Taddhita | *(core)* | 335 | 285 |
| 2 | `src/unified/sandhi_tools.hny` | 1–2: Sandhi Decompile (`undo`/`undo1`), Padapāṭha, `parse3` | *(core)* | 134 | 119 |
| 3 | `src/unified/rupa_engine.hny` | 2: 2,229-Root Dhātupāṭha, 10 Classes, 10 Lakāras, Kṛdanta/Kṛtya | *(core)* | 1044 | 689 |
| 4 | `src/vcheck.hny` | 2–3: Verb Form Verification (`vreal`) | `v*` | 80 | 47 |
| 5 | `src/speak.hny` | 3: Bilingual `vkvak` Builder & Pāṇinian Sūtra Compiler (`vkr`) | `vk*` | 220 | 190 |
| 6 | `src/scene.hny` | 4: 2D Kāraka Scene Discourse & Gerund Chaining (`scene_seq`) | `sc*` | 200 | 144 |
| 7 | `src/tour.hny` | 4: 3D Kāraka Tour Discourse & `paricaya_any` / `paricaya_vakya` | `tu*`/`pany*` | 200 | 138 |
| 8 | `src/unified/gfx.hny` | 5a: Pure-Arithmetic Graphics Primitives | `g_` | 53 | 45 |
| 9 | `src/unified/film.hny` | 5b: 480×270 2D Sanskrit Film Renderer | `fl_`/`film_` | 97 | 78 |
| 10 | `src/unified/tour3d.hny` | 5c: 320×180 3D Perspective Ray-Marcher | `t3_`/`tour3d_` | 119 | 75 |
| 11 | `src/unified/native_crystal.hny` | 6a: Native Honey V1 Crystals, Standings & Certificates | `nc_` | 164 | 98 |
| 12 | `src/unified/native_media.hny` | 6b: Binary P6 PPM, HD 640×360 & SHA-256 Digest | `nm_` | 85 | 46 |
| 13 | `src/unified/native_sound_agent.hny` | 6c: Acoustic Sthāna/Chandas & Agent Carry/Digest/Mark | `nsa_` | 163 | 103 |
| 14 | `src/unified/native_frontier.hny` | 6d: Flow/Next Learning, Quasicrystals & 1080p PPM | `nf_` | 107 | 62 |
| 15 | `src/unified/native_physics.hny` | 6e: Icosahedral Waves, Leech Rounding, Fluid & 1080p Clip | `np_` | 88 | 46 |
| 16 | `src/unified/api_object_closure.hny` | 7a: Honey Object & 10 Laws of a Closure (`HE-RTR-01`) | `ao_` | 136 | 85 |
| 17 | `src/unified/api_ganita_proofs.hny` | 7b: Modular Solvers, Universal Gaṇita Proofs & p-adic Math | `ag_` | 191 | 125 |
| 18 | `src/unified/api_algebra_dynamics.hny` | 7c: Cyclotomic Gluing, Holonomy, Harper/Hall & Dynamics | `aa_` | 246 | 149 |
| 19 | `src/unified/api_primes_spectral.hny` | 7d: Zero-Loop Primes, Mirror-Meeting & Sound-Chord Spectra | `ap_` | 148 | 93 |
| 20 | `src/unified/api_panini_discover.hny` | 7e: Varṇamālā 6-Axis Metric, Mora Ledger & 8.2.1 Order | `av_` | 280 | 152 |
| 21 | `src/unified/api_panini_compile.hny` | 7f: 294 Śiva Sūtra Classes & Vowel-Fusion Maximality | `ac_` | 241 | 126 |
| 22 | `src/unified/hx_trust_laws.hny` | 8a: N-1 Witness Trust, Drift, Seal Laws & `प्रत्याशा` (`expect`) | `ht_` | 216 | 105 |
| 23 | `src/unified/hx_movers_exact.hny` | 8b: Exact Rational/Trig, $O(1)$ Movers, Meet & Convergents | `hm_` | 227 | 140 |
| 24 | `src/unified/hx_crystal_memory.hny` | 8c: Multi-Region Crystal Memory, Spare, Walls & Dyadic Tower | `hc_` | 153 | 71 |
| 25 | `src/unified/hx_solids_waves.hny` | 8d: Exact 3D CSG Solids, $O(1)$ Waves & Reference Table | `hs_` | 162 | 89 |
| 26 | `src/unified/mem_geom_ntt.hny` | 9a: Geometric RAM, Turn-Keys, CRT Isolation, Halving NTT | `mg_` | 165 | 95 |
| 27 | `src/unified/mem_curve_interval.hny` | 9b: Digit-Product Interval Curves & `HE-SIL-35` Pruning | `mc_` | 212 | 131 |
| 28 | `src/unified/mem_rank_plan.hny` | 9c: Sort-Free Ring-Product Top-K & Sanskrit Sthāna Ranker | `mr_` | 139 | 60 |
| 29 | `src/unified/snd_pcm_dict.hny` | 10a: Pure-Honey PCM WAV, Sound Dictionary & Anuṣṭubh Meter | `sd_` | 245 | 119 |
| 30 | `src/unified/lt_engine_clocks.hny` | 10b: Linear-Light Jumps, `le_day`, Text Diff & Affine Scan | `le_` | 172 | 95 |
| 31 | `src/unified/pc_light_circuits.hny` | 10c: Multi-Clock Phase Calculator, Tropical & Optical Circuits | `ph_` | 214 | 102 |
| 32 | `src/unified/bp_save_audit.hny` | 10d: Stage-2 64-Bit GF(2)/CSP & 3-Closure CSV/TSV Auditor | `bp_` | 232 | 117 |
| 33 | `src/unified/im_plane_search.hny` | 11a: HPLANE Jump Search, Prefix Sums & 64-Bit Tree Reduce | `ip_` | 215 | 109 |
| 34 | `src/unified/im_context_tower.hny` | 11b: 256-Adic Context Tower & Salience Past Rest | `ic_` | 152 | 72 |
| 35 | `src/unified/im_flow_epistemic.hny` | 11c: Flow-Half Gate (Law L1), Holdings, Rest & Lean Scoring | `ie_` | 227 | 95 |
| 36 | `src/unified/im_rule_induce.hny` | 11d: 4-Form Modular Rule Induction & `.hny` Emitter | `ir_` | 195 | 105 |
| 37 | `src/unified/im_plant_measure.hny` | 11e: 6-Axis Semantic Fidelity & `HE-OLN-01` Alignment | `im_` | 220 | 96 |
| 38 | `src/unified/im_memory_near.hny` | 11f: MEM3 Firewall Crystals, `samīpe`, Kinship & Stemmer | `in_` | 227 | 111 |
| 39 | `src/unified/world_physics.hny` | 12a: Unified $O(1)$ Kinematics, Collisions, Pure-Scalar Ray-Marcher, Q4 Containment & General Coupled Mechanics | `wp_`/`WP_`/`ph_` | 227 | 119 |
| 40 | `src/unified/world_pbr.hny` | 12b: Q8 Microfacet PBR, Sanskrit Material Grammar, Shadows & 1-Bounce Reflections | `pm_`/`PM_` | 344 | 210 |
| 41 | `src/unified/world_scene_graph.hny` | 12c: Open Composable 3D CSG SDF DAG, Instancing, AABBs & Fast Sphere Tracer | `sg_`/`SG_` | 432 | 262 |
| 42 | `src/unified/world_camera.hny` | 12d: Physical Cinema Camera, 5 Projections, Frustum Culling, Filmic, 4-Tap DoF & 3-Arg Studio Builders | `cm_`/`CM_` | 284 | 164 |
| 43 | `src/unified/world_export.hny` | 12e: Pure-Honey Declarative N-Node World & Sanskrit Sentence Compiler + WGSL / GLSL 450 / OpenUSD (`#usda 1.0`) | `we_`/`WE_` | 464 | 265 |
| 44 | `src/unified/world_esfr.hny` | 12f: 4D Temporal-Spatial ESFR (`कालस्थैर्यम्`), Dyadic Stage-Tower & 1-Call-Site 3-Pass Indirect WGSL | `ef_`/`EF_` | 309 | 174 |
| 45 | `src/unified/world_audio.hny` | 12g: Unified 8-Mode Multimodal World Audio — Helmholtz, Impact, Wind, Oscillator & Samavāya 16-Bit PCM WAV | `wa_`/`WA_` | 158 | 69 |
| **Total** | **45 Unified Libraries** | **12 Layers (0 Collisions, `libs.list`)** | — | **9,922** | **5,870** |

---

## 4. Bilingual Sanskrit Dispatch Index (`Deva == IAST`)

Every Layer 6–12 dispatcher resolves Devanagari and IAST identically via `nsa_sounds(w)`:

| Layer / Lib | Dispatcher | Sanskrit Keywords (Devanagari / IAST) |
|---|---|---|
| L6d (`nf_`) | `nf_blk_rank`, `nf_blk_rotations`, `nf_blk_index` | `चतुरस्र`/`caturasra`, `पञ्चकोण`/`pañcakoṇa`, `षट्कोण`/`ṣaṭkoṇa`, `अष्टकोण`/`aṣṭakoṇa`, `दशकोण`/`daśakoṇa`, `द्वादशकोण`/`dvādaśakoṇa` |
| L7a (`ao_`) | `ao_obj`, `ao_blk`, `ao_family` | `युग्म`/`yugma`, `चतुरस्र`/`caturasra`, `षट्कोण`/`ṣaṭkoṇa` |
| L7b (`ag_`) | `ag_ganita_holds_all`, `ag_ganita_count` | `सम`/`sama`, `षट्`/`ṣaṭ`, `सप्त`/`sapta`, `पञ्च`/`pañca`, `अष्ट`/`aṣṭa`, `त्रय`/`traya` |
| L8a (`ht_`) | `ht_dispatch_scalar`, `ht_cmd_id` | `साक्षी`/`sākṣī`, `विश्वासः`/`viśvāsaḥ`, `प्रत्याशा`/`pratyāśā`, `चलनम्`/`calanam` |
| L8b (`hm_`) | `hm_motion_dispatch` | `गमनम्`/`gamanam`, `प्रत्यावर्तनम्`/`pratyāvartanam`, `भ्रमणम्`/`bhramaṇam`, `मेलनम्`/`melanam` |
| L8c (`hc_`) | `hc_query_mem`, `hc_query_stage`, `hc_query_wall_sym` | `क्षेत्रम्`/`kṣetram`, `सीमा`/`sīmā`, `स्मृतिः`/`smṛtiḥ`, `भित्तिः`/`bhittiḥ` |
| L8d (`hs_`) | `hs_shape_id`, `hs_render_word_ppm` | `गोलः`/`golaḥ`, `घनः`/`ghanaḥ`, `संयोगः`/`saṃyogaḥ`, `तरङ्गः`/`taraṅgaḥ` |
| L9a (`mg_`) | `mg_dispatch` | `कोशः`/`kośaḥ`, `परिवर्तनम्`/`parivartanam`, `भेदः`/`bhedaḥ`, `व्युत्क्रमः`/`vyutkramaḥ` |
| L9b (`mc_`) | `mc_dispatch` | `वक्रम्`/`vakram`, `अन्तरालम्`/`antarālam`, `छन्दनम्`/`chandanam` |
| L9c (`mr_`) | `mr_query_plan`, `mr_query_list`, `mr_query_count` | `क्रमः`/`kramaḥ`, `धारणम्`/`dhāraṇam`, `आनयनम्`/`ānayanam` |
| L10a (`sd_`) | `sd_query`, `sd_query_sound` | `स्वरः`/`svaraḥ`, `नादकोशः`/`nādakośaḥ`, `छन्दः`/`chandaḥ`, `तरङ्गध्वनिः`/`taraṅgadhvaniḥ` |
| L10b (`le_`) | `le_dispatch` | `प्रकाशः`/`prakāśaḥ`, `कालचक्रम्`/`kālacakram`, `अन्तरम्`/`antaram` |
| L10c (`ph_`) | `ph_query`, `ph_query_pair` | `कला`/`kalā`, `द्वारम्`/`dvāram`, `परिपथः`/`paripathaḥ`, `पारगमनम्`/`pāragamanam` |
| L10d (`bp_`) | `bp_query`, `bp_query_csv` | `द्व्यङ्कः`/`dvyaṅkaḥ`, `शोधनम्`/`śodhanam`, `साक्ष्यत्रयम्`/`sākṣyatrayam` |
| L11a (`ip_`) | `ip_dispatch`, `ip_dispatch_pair` | `अन्वेषणम्`/`anveṣaṇam`, `सङ्कलनम्`/`saṅkalanam`, `न्यूनतमम्`/`nyūnatamam` |
| L11b (`ic_`) | `ic_dispatch` | `स्तम्भः`/`stambhaḥ`, `अनुगामी`/`anugāmī`, `प्राधान्यम्`/`prādhānyam` |
| L11c (`ie_`) | `ie_dispatch`, `ie_query` | `द्वारपरीक्षा`/`dvāraparīkṣā`, `विश्रामः`/`viśrāmaḥ`, `निर्णयफलम्`/`nirṇayaphalam` |
| L11d (`ir_`) | `ir_query` | `अनुक्रमः`/`anukramaḥ`, `नियमः`/`niyamaḥ`, `आगामि`/`āgāmi` |
| L11e (`im_`) | `im_query` | `मापनम्`/`māpanam`, `भेदः`/`bhedaḥ`, `क्रमसमता`/`kramasamatā` |
| L11f (`in_`) | `in_dispatch`, `in_dispatch_count`, `in_query_num` | `समीपे`/`samīpe`, `बन्धुत्वम्`/`bandhutvam`, `प्रातिपदिकम्`/`prātipadikam` |
| L12a (`wp_`) | `wp_motion_id`, `wp_shape_id`, `wp_wmode_id`, `wp_body_sanskrit` | Motions: `स्थिरम्`/`sthiram`, `गमनम्`/`gamanam`, `प्रत्यावर्तनम्`/`pratyāvartanam`, `भ्रमणम्`/`bhramaṇam`, `तरङ्गप्लवनम्`/`taraṅgaplavanam` · Shapes: `गोलः`/`golaḥ`, `पेटी`/`peṭī`, `वलयः`/`valayaḥ`, `घनाकृतिः`/`ghanākṛtiḥ`, `रन्ध्रघनः`/`randhraghanaḥ`, `स्तम्भः`/`stambhaḥ` · Worlds: `समभूमिः`/`samabhūmiḥ`, `पर्वतलोकः`/`parvatalokaḥ`, `समुद्रलोकः`/`samudralokaḥ`, `द्वीपलोकः`/`dvīpalokaḥ` |
| L12b (`pm_`) | `pm_mat_id`, `pm_mod_id`, `pm_sentence_mat`, `pm_mat_check` | Materials (stem/nom/acc/*karaṇa*): `सुवर्ण`/`suvarṇa` (`सुवर्णेन`), `रजत`/`rajata`, `ताम्र`/`tāmra`, `लोह`/`loha`, `काच`/`kāca`, `जल`/`jala`, `स्फटिक`/`sphaṭika`, `शिला`/`śilā`, `काष्ठ`/`kāṣṭha`, `हिम`/`hima`, `अग्नि`/`agni`, `मृत्तिका`/`mṛttikā` · *Viśeṣaṇas*: `स्निग्ध`/`snigdha`, `रूक्ष`/`rūkṣa`, `प्रभास्वर`/`prabhāsvara`, `स्वच्छ`/`svaccha` |
| L12c (`sg_`) | `sg_op_id`, `sg_prim_sanskrit`, `sg_add_inst_sanskrit`, `sg_add_op_sanskrit`, `sg_op_sanskrit` | Primitives: `गोलः`/`golaḥ`, `पेटी`/`peṭī`, `वलयः`/`valayaḥ`, `कङ्कणम्`/`kaṅkaṇam`, `शङ्कुः`/`śaṅkuḥ`, `तलम्`/`talam`, `संपुटः`/`saṃpuṭaḥ` · CSG: `योगः`/`yogaḥ`, `छेदः`/`chedaḥ`, `अन्तरम्`/`antaram`, `सन्धिः`/`sandhiḥ` · Transforms/Instance: `न्यासः`/`nyāsaḥ`, `आवर्तनम्`/`āvartanam`, `मानम्`/`mānam`, `आवृत्तिः`/`āvṛttiḥ`, `दर्पणम्`/`darpaṇam`, `गतिः`/`gatiḥ`, `प्रतिरूपम्`/`pratirūpam` |
| L12d (`cm_`) | `cm_proj_id`, `cm_cmd_id`, `cm_apply_cmd`, `cm_preset_id`, `cm_lens_preset`, `cm_studio_cam` | Projections: `यथादृष्टिः`/`yathādṛṣṭiḥ`, `समदृष्टिः`/`samadṛṣṭiḥ`, `मत्स्यनेत्रम्`/`matsyanetram`, `सर्वदृष्टिः`/`sarvadṛṣṭiḥ`, `विस्तृतदृष्टिः`/`vistṛtadṛṣṭiḥ` · Commands: `अग्रे`/`agre`, `पृष्ठे`/`pṛṣṭhe`, `वामे`/`vāme`, `दक्षिणे`/`dakṣiṇe`, `ऊर्ध्वम्`/`ūrdhvam`, `अधः`/`adhaḥ`, `आवर्तः`/`āvartaḥ`, `नतिः`/`natiḥ`, `घूर्णनम्`/`ghūrṇanam`, `सङ्कोचः`/`saṅkocaḥ`, `दृष्टिबन्धः`/`dṛṣṭibandhaḥ` · Lens Presets: `विस्तारः`/`vistāraḥ`, `मध्यमः`/`madhyamaḥ`, `दूरदर्शी`/`dūradarśī`, `चित्रपटः`/`citrapaṭaḥ`, `गोलनेत्रम्`/`golanetram`, `विश्वचक्षुः`/`viśvacakṣuḥ` |
| L12e (`we_`) | `we_format_id`, `we_export_word`, `we_export_sha256`, `we_shape_id`, `we_mat_style_id`, `we_node_skt`, `we_cop_id`, `we_clause_node`, `we_sentences_world`, `we_compile_world_word` | Formats: `जालचित्रम्`/`jālacitram` (WGSL), `तेजःसूत्रम्`/`tejaḥsūtram` (GLSL 450), `विश्वलेखः`/`viśvalekhaḥ` (`#usda 1.0`) · Declarative Shapes (1..12): `गोलः`/`golaḥ`, `घनः`/`पेटी`, `स्तम्भः`, `वलयः`/`कङ्कणम्`, `शङ्कुः`, `तलम्`, `संपुटः`, `कलशः`/`kalaśaḥ` (lathe vessel), `दण्डः`/`daṇḍaḥ` (Bezier handle), `धारा`/`dhārā` (ballistic stream), `तरङ्गः`/`taraṅgaḥ` (rippling pool + overflow), `भित्तिः`/`bhittiḥ` (wall) · Procedural Optical Materials (13..18 + 1..12): `मृत्तिका`/`mṛttikā`, `स्वच्छजलम्`/`svacchajalam`, `काचः`/`kācaḥ`, `काष्ठपीठम्`/`kāṣṭhapīṭham`, `सुधाभित्तिः`/`sudhābhittiḥ`, `इन्द्रधनुष्पात्रम्`/`indradhanuṣpātram` · Clause Modifiers: Locations `उपरि`/`अधः`/`वामे`/`दक्षिणे`/`अग्रे`/`पृष्ठे`/`मध्ये`, Sizes `बृहत्`/`महान्`/`लघु`/`अल्पम्`, Motion `चलति`/`पतति`/`भ्रमति`/`प्रवहति` (dynamic) vs `तिष्ठति`/`अस्ति` (static) |
| L12f (`ef_`) | `ef_term_id` | ESFR Terms: `स्तरावधिः`/`starāvadhiḥ` (stage depth), `अग्रसीमा`/`agrasīmā` (active front), `दृष्टिकेन्द्रम्`/`dṛṣṭikendram` (gaze fovea), `कणजालम्`/`kaṇajālam` (quasicrystal lattice), `संकोचः`/`सङ्कोचः`/`saṃkocaḥ`/`saṅkocaḥ` (pruning savings, 8.4.58 parity), `कालस्थैर्यम्`/`kālasthairyam` (4D temporal stability/reuse) |
| L12g (`wa_`) | `wa_sound_id`, `wa_sound_deva`, `wa_sound_iast`, `wa_mode_holding`, `wa_mode_wav`, `wa_mode_wav_sha256`, `wa_world_holding`, `wa_world_wav`, `wa_world_wav_sha256` | 8 World Audio Modes: `1` `जलनादः`/`jalanādaḥ` (pouring water), `2` `पूरणस्वरः`/`pūraṇasvaraḥ` (Helmholtz cavity fill chirp), `3` `प्रवाहध्वनिः`/`pravāhadhvaniḥ` (overflow cascade & tabletop splash), `4` `स्थिरमौनम्`/`sthiramaunam` (ambient room silence), `5` `आघातः`/`āghātaḥ` (physics-coupled rigid drop/impact strike), `6` `पवननादः`/`pavananādaḥ` (swirling band-filtered wind), `7` `दोलननादः`/`dolananādaḥ` (pendulum/spring Doppler resonance), `8` `समवायः`/`samavāyaḥ` (multi-event world soundscape) |

---

## 5. Layer-by-Layer Verified API Reference (Libraries #1–#45)

### Layers 1–2: Varṇamālā, Sandhi & Pāṇinian Morphology (Libs #1–#3)

#### #1 `src/unified/core.hny` (335 lines, 285 symbols)
Single shared foundation for script conversion, Śiva Sūtra classes, patched external sandhi, declensions, compounds (*samāsa*), and secondary derivatives (*taddhita*).
- **Varṇamālā & Śiva Sūtras:** `rw(s)`, `stop(s)`, `cm(s)`, `mk(r, c)`, `sb(s)`, `sv(s)`, `cls(s, a, b)` (membership in pratyāhāra `[a..b]`).
- **Word-level script conversion ($\le 64$ bytes, strict Sanskrit):** `fromiast(t)`, `fromdeva(t)`, `fromany(t)`, `toiast(s)`, `todeva(s)`, `ji(a, b)`, `jd(a, b)`.
- **Message-level script conversion ($\le 2048$ bytes, supports `·` separator & punctuation):** `sounds(t)`, `iast(s)`, `devanagari(s)`, `msg_to_iast(t)`, `todevanagari(t)`, `onemessage(a, b)`, `sw(t)`, `wl(s)`.
- **External Sandhi Engine:** `jn(a, b, pd)` (join sound strings `a`, `b`; `pd=1` word boundary), `jnp(a, b, pd, p)`, `pause(s)`, plus rule stages `vjn(a, b, x, y, ra, rb, pd)`, `mjn(...)`, `sjn(...)`, `hjn(...)`, `njn(...)`, `rjn(...)`.
- **Declensions, Compounds & Taddhita:** `noun(...)`, `neut(...)`, `dvandva(a, b, k, g)`, `tad_tva(s)`, `tad_ta(s)`, `tad_matup(s)`, `tad_matup_m(s)`, `tad_an(s)`, `tad_in(s)`, `tad_dhak(s)`, `tad_cha(s)`, `adivrd(s)`.

#### #2 `src/unified/sandhi_tools.hny` (134 lines, 119 symbols)
- **Sentence & paradigm helpers:** `sent2(sub, root, n)`, `sent3(sub, obj, root, n)`, `sentv2(sub, gs, root, n, v)`, `sentv3(sub, gs, obj, go, root, n, v)`, `joiniast(a, b)`, `joindevanagari(a, b)`, `presentiast(t)`, `presentdevanagari(t)`, `presentmiddleiast(t)`, `presentmiddledevanagari(t)`, `declineiast(t)`, `declinedevanagari(t)`, `declineneuteriast(t)`, `declineneuterdevanagari(t)`, `sentenceiast(s, o, r, n)`, `sentencedevanagari(s, o, r, n)`, `sentencefulliast(s, gs, o, go, r, n, v)`, `sentencefulldevanagari(s, gs, o, go, r, n, v)`.
- **Reverse analysis & sandhi decompilation:** `analyze(f, NS, NG, NLAB, RS, RLAB)`, `whatis(t)`, `pada(L)`, `decomp(A, B)`, `undo(a, b)` (2-token sandhi decompiler), `decomp1(W)`, `undo1(w)` (single-token fused vowel sandhi decompiler).

#### #3 `src/unified/rupa_engine.hny` (1,044 lines, 689 symbols)
Complete 2,229-root *Dhātupāṭha* reader (SLP1), all 10 verb classes (*gaṇas*), all 10 classical *lakāras*, passive, causative (*ṇic*), desiderative (*san*), intensive (*yaṅ*), 9 *kṛdanta*/*kṛtya* categories, and reverse morphological parser.
- **Root & form generation:** `codes(s)`, `root(s)`, `pres(r, g)`, `form(r, g, v, k)`.
- **Extended reverse analysis:** `pe_hits(f)`, `paricaya_ext(t)` (full derived-verb & *kṛdanta*/*kṛtya* reverse parser for Devanagari or IAST).

---

### Layers 3–4: Declarative Builder, Sūtra Compiler & Discourse (Libs #4–#7)

#### #4 `src/vcheck.hny` (80 lines, 47 symbols)
- **Verb authenticity verifier:** `vreal(w)` (accepts sound string from `fromiast`/`fromdeva`; decides whether `w` is a valid Pāṇinian verb form), `tails(w)`, `unaug(s)`, `unaug2(s)`.

#### #5 `src/speak.hny` (220 lines, 190 symbols)
Operates on 8-slot Sanskrit word arrays `W = [w0, w1, ..., w7]` (padded with `""`).
- **Declarative form builder:** `vkvak(W)` (builds verb/noun/compound forms from Sanskrit grammatical descriptors, Deva == IAST).
- **Pāṇinian Sūtra Compiler:** `vkr(W)` (compiles a Sanskrit sūtra such as `["इको", "यण्", "अचि", "", "", "", "", ""]` into a 14-element rule tuple), `vfires(R, A, B)`, `vout(R, A, B)`, `vstep(R, A, B)`, `vklw(R, lab, A, B, prev)`, `vknone(A, B)`, `vkroles(W)`, `vkmembers(a, b)`, `vkread(R)`.

#### #6 `src/scene.hny` (200 lines, 144 symbols)
- **2D Kāraka scene parser & gerund discourse:** `sninfo(w)`, `snoun(w)`, `sverb(w)`, `sger(w)`, `sc_all(W)`, `scene_seq(W)` (parses *ktvā* gerund `3.4.21` into multi-shot sequences), `scene_seq_check(W)`.

#### #7 `src/tour.hny` (200 lines, 138 symbols)
- **3D existential/camera tour parser:** `tninfo(w)`, `tverb(w)`, `tu_all(W)`.
- **Universal 7-stratum reverse analyzer:** `paricaya_any(t)` (single entry point analyzing any Devanagari/IAST word across all 10 *lakāras*, derived verbs, *kṛdanta*/*kṛtya*, 8 pronouns, 10 numerals, 35-stem noun lexicon, and dynamic *tatpuruṣa* compounds) and `paricaya_vakya(W)` (full 8-slot sentence analysis).

---

### Layer 5: Pure-Arithmetic 2D/3D Graphics & Film (Libs #8–#10)

#### #8 `src/unified/gfx.hny` (53 lines, 45 symbols)
- **Scalar math & SDF primitives:** `g_abs(v)`, `g_pos(v)`, `g_top(a, b)`, `g_low(a, b)`, `g_clamp(v, lo, hi)`, `g_between(v, lo, hi)`, `g_ramp(v, lo, hi)`, `g_mix(a, b, w)`, `g_root(s, above)`, `g_dist(a, b)`, `g_box(d, v, hd, hv)`, `g_round(d, v, r)`, `g_wedge(d, v, hd, hv)`, `g_lens(d, v, r, c)`, `g_arcwall(d, v, r, t)`, `g_cone(dist, reach, height)`.
- **Color & shading:** `g_rgb(r, g, b)`, `g_red(k)`, `g_green(k)`, `g_blue(k)`, `g_mixrgb(a, b, w)`, `g_lit(k, l)`, `g_dim(k, s)`, `g_face(a, b, unit, pi, pj, pk, plen)`.

#### #9 `src/unified/film.hny` (97 lines, 78 symbols)
- **2D Sanskrit film renderer (480×270):** `film_state(sh, ns, fr)`, `film_pixel(st, fr, x, y)`, `film_plane(st, fr)`, `film_rgb_hex(st, fr)`.

#### #10 `src/unified/tour3d.hny` (119 lines, 75 symbols)
- **3D perspective ray-marcher (320×180):** `tour3d_world(wl, nw)`, `tour3d_state(wl, nw, sh, ns, fr)`, `tour3d_pixel(st, x, y)`, `tour3d_plane(st)`, `tour3d_rgb_hex(st)`.

---

### Layer 6: Native Honey V1 Standings, Media, Acoustics, Quasicrystals & Physics (Libs #11–#15)

#### #11 `src/unified/native_crystal.hny` (164 lines, 98 symbols)
Bridges Layer 4 Sanskrit scenes/tours to native Honey V1 `whole(R)`, `newcomer(6, R)`, conflict certificates, and clocks.
- **Scene & tour judges:** `nc_scene_turn(W)`, `nc_tour_turn(W)`, `nc_scene_status(W)`, `nc_tour_status(W)`, `nc_scene_whole(W)`, `nc_tour_whole(W)`, `nc_scene_judge(W)`, `nc_tour_judge(W)`, `nc_scene_standing(W)`, `nc_tour_standing(W)`, `nc_scene_decided(W)`, `nc_tour_decided(W)`, `nc_scene_options(W)`, `nc_tour_options(W)`.
- **Certificates, choices & clocks:** `nc_scene_cert(W)`, `nc_tour_cert(W)`, `nc_scene_refused(W)`, `nc_tour_refused(W)`, `nc_scene_off(W)`, `nc_tour_off(W)`, `nc_scene_choice(W)`, `nc_tour_choice(W)`, `nc_clock_holding(t)`.

#### #12 `src/unified/native_media.hny` (85 lines, 46 symbols)
- **Binary P6 PPM & SHA-256 hex:** `nm_ppm_header(w, h)`, `nm_plane_ppm(pl, w, h)`, `nm_digest_hex(d)`, `nm_sha256_hex(t)`.
- **Standard (480×270 / 320×180) & HD (640×360) renderers:** `nm_film_ppm(st, fr)`, `nm_tour3d_ppm(st)`, `nm_film_plane_hd(st, fr)`, `nm_film_ppm_hd(st, fr)`, `nm_tour3d_plane_hd(st)`, `nm_tour3d_ppm_hd(st)`, `nm_film_digest(st, fr)`, `nm_tour3d_digest(st)`, `nm_film_digest_hd(st, fr)`, `nm_tour3d_digest_hd(st)`.

#### #13 `src/unified/native_sound_agent.hny` (163 lines, 103 symbols)
- **Varṇamālā sthāna & Piṅgala chandas:** `nsa_sounds(t)` (fast canonical encoder used across Layers 6–11), `nsa_sthana(s)`, `nsa_sthana_name(k)`, `nsa_sthana_iast(k)`, `nsa_matra(s)`, `nsa_chandas_weight(t)`, `nsa_chandas_matras(t)`, `nsa_chandas_syllables(t)`, `nsa_chandas_pattern(t)`, `nsa_sthana_counts(t)`, `nsa_dominant_sthana(t)`, `nsa_phase(t)`, `nsa_phase_at(t, r)`.
- **Native Honey V1 acoustics:** `nsa_orders(t)`, `nsa_audible_orders(t)`, `nsa_pitch(t, tick)`, `nsa_pitch_hertz(t, tick)`, `nsa_pitch_period(t, tick)`, `nsa_sound_gas(t)`, `nsa_sound_c2(t)`, `nsa_sound_damping(t)`, `nsa_beat(t)`, `nsa_beat_period(t)`, `nsa_figures(t, hertz)`.
- **Native agent messaging & `hny carry`:** `nsa_canonical(t)`, `nsa_msg_digest(t)`, `nsa_msg_digest_hex(t)`, `nsa_msg_agree(t1, t2)`, `nsa_msg_mark(shared, t)`, `nsa_msg_mark_agree(sh1, t1, sh2, t2)`, `nsa_carry_len(h, p, n)`, `nsa_carry_read(h, p, n)`.

#### #14 `src/unified/native_frontier.hny` (107 lines, 62 symbols)
- **Sanskrit corpus `flow`/`next` learning (`HE-NLM-01`/`02`):** `nf_next_snd(prompt, corpus, k)`, `nf_next_byte(prompt, corpus, k)`, `nf_next_count(prompt, corpus, k)`, `nf_next_total(prompt, corpus, k)`, `nf_next_iast(prompt, corpus, k)`.
- **Bilingual quasicrystal symmetry blocks (4/5/6/8/10/12-fold):** `nf_blk_id(w)`, `nf_blk_rank(w)`, `nf_blk_rotations(w)`, `nf_blk_index(w)`, `nf_lay_words(w1, w2, k, sc)`, `nf_ico_cut(win, rad)`, `nf_ico_zoom(x)`, `nf_ico_point(x, win)`, `nf_golden_tile(x, e)`, `nf_golden_tiles(rad)`, `nf_five_world(n)`.
- **Full 1080p (`1920×1080`) binary PPM:** `nf_film_plane_1080p(st, fr)`, `nf_film_ppm_1080p(st, fr)`, `nf_film_digest_1080p(st, fr)`, `nf_tour3d_plane_1080p(st)`, `nf_tour3d_ppm_1080p(st)`, `nf_tour3d_digest_1080p(st)`.

#### #15 `src/unified/native_physics.hny` (88 lines, 46 symbols)
- **Icosahedral Space-A waves & Leech rounding:** `np_ico_origin(pts, a)`, `np_ico_spread(o)`, `np_ico_wave(pts, a)`, `np_ico_wall_at(pts, pt)`, `np_leech_round(v, d)`, `np_leech_point(v, d)`, `np_leech_dist2(v, d)`, `np_coarsen_sq(fine, m)`, `np_coarsen_conserved(fine, m)`.
- **Engine physics & 1080p 3D clip:** `np_front_places(w, k)`, `np_rest_norm(w, v)`, `np_fluid_shear(n)`, `np_fluid_bulk(n)`, `np_fluid_keeps(n)`, `np_channel_plane(h, f, u, y)`, `np_channel_open_24(h, f, u, y)`, `np_sthana_flux(t)`, `np_flux_split(orders)`, `np_model_status(id)`, `np_clip3d_frame_ppm(wl, nw, sh, ns, fr)`, `np_clip3d_frame_digest(wl, nw, sh, ns, fr)`.

---

### Layer 7: `honeyapi` Mathematical Capabilities (Libs #16–#21)

#### #16 `src/unified/api_object_closure.hny` (136 lines, 85 symbols)
- **Honey Object & Growth:** `ao_obj_id(w)`, `ao_obj(w)`, `ao_blk(w)`, `ao_family(w, m)`, `ao_order(w, m)`, `ao_complete(w, m)`, `ao_obj_wholes(w, m)`, `ao_obj_decides(w, m, r)`, `ao_link(r, s)`, `ao_wholes(f)`, `ao_growth(w, m)`, `ao_growth_ok(w, m)`, `ao_grows(w, m)`, `ao_light(w, m)`, `ao_light_energy(w, m, pt)`, `ao_lines(n, divs)`.
- **The 10 Laws of a Closure (`HE-RTR-01`):** `ao_law1_perm_decided(r, p1, p2)`, `ao_law2_kept(prem)`, `ao_law3_mono(r, p_base, p_ext)`, `ao_law3_family_mono(f_sub, f_sup, r)`, `ao_law3_depth_mono(h_shallow, h_deep, mask)`, `ao_law4_idemp(r, p_base, p_with_reply)`, `ao_law4_holding_idemp(n, h)`, `ao_law5_altered_walls(r, p_bad)`, `ao_law5_altered_parts(h_good, h_bad, mask)`, `ao_law6_survives(r, p_all, p_drop1, p_drop2)`, `ao_law6_single_witness(h, mask, thresh)`, `ao_law7_choice_decides(r, p_open, expected_opts, p_decided)`, `ao_law8_same_script(w_deva, w_iast, m)`, `ao_law8_same_plane(h1, h2, mask)`, `ao_law9_depth_alone(w, m)`, `ao_law10_conserved(fine, m)`, `ao_law10_tick_conserved(h, k)`, `ao_law10_period_invariant(h, period)`.

#### #17 `src/unified/api_ganita_proofs.hny` (191 lines, 125 symbols)
- **Modular equation & universal rule proofs:** `ag_eq_sq2(a)`, `ag_eq_neg1(a)`, `ag_eq_cube1(a)`, `ag_eq_idem(a)`, `ag_eq_circle(x, y)`, `ag_eq_unit(x, y)`, `ag_rule_even(a)`, `ag_rule_six(a)`, `ag_rule_fermat7(a)`, `ag_rule_never5(a)`, `ag_rule_some5(a)`, `ag_rule_odd_sq8(a)`, `ag_rule_sum2sq3(x, y)`.
- **Bilingual Gaṇita dispatcher:** `ag_ganita_id(w)`, `ag_ganita_domain(w)`, `ag_ganita_count(w)`, `ag_ganita_holds_all(w)`, `ag_ganita_holds_none(w)`.
- **$p$-adic & classical arithmetic:** `ag_read(n, p, k)`, `ag_carry(n, p, k)`, `ag_delta(a, p)`, `ag_lift(n, p, k)`, `ag_nearest_12(p)`, `ag_precision(p, k)`, `ag_convergents(r)`.

#### #18 `src/unified/api_algebra_dynamics.hny` (246 lines, 149 symbols)
- **Cyclotomic gluing & obstructions:** `aa_engine(ords)`, `aa_parts(ords)`, `aa_parts_glued(ords)`, `aa_parts_defect(ords)`, `aa_gluing(ords)`, `aa_idempotents(ords)`, `aa_pieces(ords)`, `aa_seams(h)`, `aa_grades(ms)`, `aa_spare(m)`, `aa_meets(a, b)`, `aa_agree(r, s)`, `aa_closes(m, n)`, `aa_clocks(p)`, `aa_readings(sp, p)`, `aa_observe(m, p1, p2)`.
- **Holonomy & dynamics:** `aa_holonomy(mat)`, `aa_mat_order(mat)`, `aa_same(m1, m2)`, `aa_periods(mat, p, ks)`.
- **Bilingual dispatcher:** `aa_dispatch(w)`, `aa_dispatch_val(w)`, `aa_dispatch_aux(w)`, `aa_dispatch_agree(w1, w2)`.

#### #19 `src/unified/api_primes_spectral.hny` (148 lines, 93 symbols)
- **Zero-loop prime sieve & finite-depth mirror-meeting (depth 128/256 only; general conjecture remains open `a choice`):** `ap_mirror_chord_128(n)`, `ap_mirror_meet_128(n)`, `ap_goldbach_ways_128(n)`, `ap_goldbach_parity_128(n)`, `ap_clock_sieve_128(n)`, `ap_crt_completions(n)`, `ap_c2_clock_ways_256(n)`.
- **Parseval energy, 4th moment & Sanskrit sound-chord spectra:** `ap_prime_energy_128(r)`, `ap_prime_f4_128(r)`, `ap_prime_peakedness_128(r)`, `ap_prime_noise_128(r)`, `ap_sound_chord(t, r)`, `ap_sound_count(t)`, `ap_sound_energy(t, r)`, `ap_sound_f4(t, r)`, `ap_sound_peakedness(t, r)`, `ap_sthana_gather(t)`, `ap_sthana_energy(t)`, `ap_sthana_f4(t)`.

#### #20 `src/unified/api_panini_discover.hny` (280 lines, 152 symbols)
- **6-axis 1.1.9 coordinate space & step metrics:** `av_sound_coords(s)`, `av_dist_raw(s1, s2)`, `av_dist_6vv(s1, s2)`, `av_dist_119(s1, s2)`, `av_rule_range(r)`, `av_word_step_info(a, b)`, `av_word_step_raw(a, b)`, `av_word_step_119(a, b)`.
- **Mora conservation, ambiguity & precision duality:** `av_mora_str(s)`, `av_mora_delta(a, b)`, `av_vowel_mora_audit_pd(pd)`, `av_vowel_collision_count(s)`, `av_vowel_collisions_pd(pd)`, `av_prec_newcomer(erased_bits)`, `av_prec_options(erased_bits)`, `av_undo_count(w1, w2)`, `av_order_pair(w1, w2, ord)`, `av_order_821_check`.

#### #21 `src/unified/api_panini_compile.hny` (241 lines, 126 symbols)
- **294 Śiva Sūtra `1.1.71` pratyāhāra algebra & verifier:** `ac_in_praty(s, a, b)`, `ac_praty_valid(a, b)`, `ac_praty_mask(a, b)`, `ac_praty_size(a, b)`, `ac_verify_rule_reach(W)`.
- **Row-escaping & 196-pair vowel-fusion maximality:** `ac_escapes_row(final_s, init_s)`, `ac_class_has_row(a, b, r)`, `ac_noclass_cause(ga, gb, la, lb)`, `ac_vowel_fusion_audit`, `ac_vf_holds(gi, li, op)`.

---

### Layer 8: Honey Extract (`hx`) Capabilities (Libs #22–#25)

#### #22 `src/unified/hx_trust_laws.hny` (216 lines, 105 symbols)
- **Multi-agent N-1 witness trust (`HE-AUD-01`, zero failure simulation):** `ht_texture(w, known_mod, target_mod)`, `ht_texture_deva(t)`, `ht_texture_iast(t)`, `ht_fact(name, w, known_mod, target_mod)`, `ht_fact_dark(e, ag)`, `ht_lose_count(facts, ag)`, `ht_lose_dark_names(facts, ag)`, `ht_lose_dark(facts, ag)`.
- **Timeline drift & 3-peer outlier repair (`HE-RQA-01`):** `ht_drift_first(tl, ref)`, `ht_drift_last(tl, ref)`, `ht_drift_count(tl, ref)`, `ht_drift_span(tl, ref)`, `ht_since_counts(cs, t0)`, `ht_majority_val(a, b, c)`, `ht_outlier_idx(a, b, c)`, `ht_tl_outlier_first(a, b, c)`.
- **Closure law predicates & Sanskrit `प्रत्याशा` (`expect`):** `ht_laws_same(r1, m1, r2, m2)`, `ht_laws_more(r1, m1, r2, m2)`, `ht_laws_wall(m2)`, `ht_laws_lost(m, m2, p)`, `ht_laws_kept(c, ok)`, `ht_laws_choice(n, cnt, nopt, d, dv, r, m, q, o, c)`, `ht_expect_deva(actual, expected)` (`"सिद्धम्"`/`"भग्नम्"`), `ht_expect_iast(actual, expected)`, `ht_expect_all(flags)`, `ht_dispatch_scalar(w, a, b, c)`.

#### #23 `src/unified/hx_movers_exact.hny` (227 lines, 140 symbols)
- **Exact rational/integer math:** `hm_fl(x)`, `hm_ce(x)`, `hm_rd(x)`, `hm_den(x)`, `hm_over(x, y)`, `hm_rem(x, p)`, `hm_root(n)` (wall-verified integer `isqrt`), `hm_cos_deg(deg)`, `hm_sin_deg(deg)`.
- **$O(1)$ jump movers, bounce & rotation:** `hm_pos1(p0, v0, t)`, `hm_pos_planted(p0, v0, dv, m, t)`, `hm_vel_planted(v0, dv, m, t)`, `hm_jump(d, m, c, t)`, `hm_gain(d, m, c, t)`, `hm_bounce(p, v, t, lo, hi)`, `hm_turn_orbit(pt, start_center, now_center, deg)`, `hm_turn_about(pt, center, deg)`.
- **Bilingual motion dispatcher:** `hm_motion_dispatch(w, args)`, `hm_motion_deva(id)`, `hm_motion_iast(id)`.

#### #24 `src/unified/hx_crystal_memory.hny` (153 lines, 71 symbols)
- **Multi-region crystal memory (`HE-MEM-05`/`06`):** `hc_mem_row_ok(regions, borders)`, `hc_mem_row_product(regions, borders)`, `hc_mem_conditions_ok(regions, borders)`, `hc_mem_verified(regions, borders, judge_count)`, `hc_mem_summary(regions, borders, judge_count)`.
- **Spare memory (`HE-GAP-06`), symmetric walls (`HE-TSD-04`) & dyadic tower (`HE-SAR-04`):** `hc_spare_wholes(m)`, `hc_spare_clocks(m)`, `hc_spare_factor(m)`, `hc_has_spare(m)`, `hc_spare_report(m)`, `hc_wall_inv(g, ck)`, `hc_wall_sym(g, ck)`, `hc_wall_sym_eq(g1, g2, ck)`, `hc_wall_mul(g1, s1, g2, s2, ck)`, `hc_is_dyadic_down(hi, lo)`, `hc_dyadic_steps(hi, lo)`, `hc_tower_agree(c_read_lo, c_grown_lo)`.
- **Bilingual dispatch:** `hc_query_mem(w, regions, borders, judge_count)`, `hc_query_stage(w, m, g, ck)`, `hc_query_wall_sym(w, g, ck)`.

#### #25 `src/unified/hx_solids_waves.hny` (162 lines, 89 symbols)
- **Exact 3D CSG solids & $O(1)$ ocean waves:** `hs_ball(x, y, z, cx, cy, cz, r)`, `hs_block(x, y, z, x0, y0, z0, x1, y1, z1)`, `hs_round_cube(x, y, z, cx, cy, cz, s, r)`, `hs_union(a, b)`, `hs_inter(a, b)`, `hs_diff(a, b)`, `hs_solid_plane(kind, ca, sa, h)`, `hs_solid_ppm(kind, ca, sa, h)`, `hs_solid_digest(kind, ca, sa, h)`, `hs_wave_plane(t)`, `hs_wave_ppm(t)`, `hs_wave_digest(t)`.
- **Bilingual shape dispatcher & self-reference:** `hs_shape_id(w)`, `hs_render_word_ppm(w, t)`, `hs_render_word_digest(w, t)`, `hs_reference_table`.

---

### Layer 9: HoneyMem Geometric RAM, NTT, Curves & Top-K (Libs #26–#28)

#### #26 `src/unified/mem_geom_ntt.hny` (165 lines, 95 symbols)
- **Geometric RAM & turn-keys (`HE-FLR-01`, `HE-HLD-01`):** `mg_hold(n, p)`, `mg_lay(n, p, vs)`, `mg_dump(h)`, `mg_get(h, i)`, `mg_put(h, n, p, i, v)`, `mg_turn(h, k)`, `mg_unturn(h, n, k)`, `mg_km_turn(k, n)`, `mg_km_compose(a, b, n)`, `mg_km_undo(a, n)`, `mg_km_view(h, a)`, `mg_km_get(h, a, n, p, i)`.
- **CRT prime-split isolation (`HE-JON-02`):** `mg_join(pa, a, pb, b)`, `mg_idem(pa, pb)`, `mg_on(h, p)`, `mg_put_on(h, n, i, pa, pb, v)`, `mg_differ(a, b, n, p)`.
- **Halving NTT & bilingual dispatch (`HE-FLR-02`/`03`, `HE-SIL-22`):** `mg_row(n, p, vs)`, `mg_place(h, n, p)`, `mg_powrow(n, p, w, m)`, `mg_ray(n, p, w)`, `mg_reading(h, n, p, w)`, `mg_mpow(b, e, p)`, `mg_rev(q, n)`, `mg_dispatch(w, h, n, p, a, b)`.

#### #27 `src/unified/mem_curve_interval.hny` (212 lines, 131 symbols)
- **Digit-product interval-exact curves (`HE-HGA-03`, `HE-SHR-02`):** `mc_silu_lo(g)`, `mc_silu_hi(g)`, `mc_silu_width(g)`, `mc_silu_interval(g)`, `mc_sig_lo(g)`, `mc_sig_hi(g)`, `mc_sig_interval(g)`, `mc_first(g, u)`, `mc_next(g, u)`, `mc_decided_at_first(g, u)`.
- **`HE-SIL-35` winner pruning & bilingual dispatch:** `mc_vakram(g)`, `mc_antaralam(g)`, `mc_chandanam(hi_scores, win)`, `mc_dispatch(w, args)`.

#### #28 `src/unified/mem_rank_plan.hny` (139 lines, 60 symbols)
- **Sort-free ring-product Top-K & residency planner (`HE-SIL-29`):** `mr_kept(n, heat, b)`, `mr_bring(n, used, kept)`, `mr_kept_at(k_hld, i)`, `mr_kept_count(n, heat, b)`, `mr_bring_count(n, used, kept)`, `mr_kept_list(n, heat, b)`, `mr_bring_list(n, used, kept)`, `mr_list_eq(a, b)` *(reusable list-equality helper)*.
- **Sanskrit sthāna Top-K & bilingual dispatch:** `mr_sthana_heat(t)`, `mr_sthana_topk(t, b)` *(returns 5-bit residency mask, e.g. `[1, 0, 1, 0, 0]`)*, `mr_sthana_topk_count(t, b)`, `mr_query_plan(w, t, n, heat, b, used)`, `mr_query_list(w, n, heat, b, used)`, `mr_query_count(w, n, heat, b, used)`.

---

### Layer 10: HoneySound PCM WAV, Clocks, Circuits & 3-Closure Audit (Libs #29–#32)

#### #29 `src/unified/snd_pcm_dict.hny` (245 lines, 119 symbols)
- **Pure-Honey PCM oscillator & RIFF/WAVE `.wav` encoder:** `sd_wheel(n, r)`, `sd_wav_header(n_samples, rate)`, `sd_peak(h, n)`, `sd_peak_norm(h, n, target)`, `sd_wav_encode(h, n_samples, rate)`, `sd_tone_holding(period, n_samples)`, `sd_tone_wav(period, n_samples, rate)`, `sd_sanskrit_period(t)`, `sd_sanskrit_holding(t, n_samples)`, `sd_sanskrit_tone_wav(t, n_samples, rate)`.
- **Closed-form Acoustic Sound Dictionary:** `sd_lpf(n)`, `sd_phi(n)`, `sd_kind(n)`, `sd_kept_chars(n)`, `sd_cut_count(n)`, `sd_sound_pairs(n)`, `sd_has_heat(n)`, `sd_dir_order(n)`, `sd_c2_even(n)`, `sd_r2_even(n)`, `sd_r_rest_even(n)`, `sd_gamma_even(n)`, `sd_exchanges(n)`, `sd_kept_qty(n)`, `sd_two_suffice(n)`, `sd_frozen_shear(n)`.
- **16-syllable Anuṣṭubh meter & bilingual dispatch:** `sd_anustubh_weights(t)`, `sd_anustubh_count(t)`, `sd_anustubh_cadence(t)`, `sd_anustubh_wall(t)`, `sd_anustubh_ok(t)`, `sd_query(w, n, r, t)`, `sd_query_sound(w, n, r, t, rate)`.

#### #30 `src/unified/lt_engine_clocks.hny` (172 lines, 95 symbols)
- **Linear-light jumps & clock primitives:** `le_plane(w, h)`, `le_source(pl, x, y, v)`, `le_superpose(a, b)`, `le_at_prime(s, p)`, `le_true_size(rs)`, `le_reach(rs)`, `le_age(k, p)`, `le_gpow(g, k, p)`, `le_day(p)`, `le_gday(g, p)`, `le_lucas_trinomial_odd(t)`, `le_tri_coeff(t, dx, dy, p)`.
- **$O(\log N)$ clock text diff & affine scan:** `le_text_hash(t, p)`, `le_joined_hash(ha, b, p)`, `le_joined(a, b, p)`, `le_first_diff(t1, t2, p)`, `le_first_diff_steps(t1, t2, p)`, `le_mem_day(ps)`, `le_affine_compose(a1, b1, a2, b2, p)`, `le_affine_apply(f, x, p)`, `le_ctx_hash_from_prefixes(h_end, h_start, k, p)`, `le_dispatch(w, a, b, c)`.

#### #31 `src/unified/pc_light_circuits.hny` (214 lines, 102 symbols)
- **Multi-clock (3, 4, 5, 7) phase calculator mod 420 (`HE-TIM-01`, `HE-BEA-02`):** `ph_clk(r, x)`, `ph_read_clk(h, r)`, `ph_add_clk(a, b)`, `ph_add420(x, y)`, `ph_mul_clk(r, x, y)`, `ph_mul420(x, y)`, `ph_at_rest(h)`, `ph_beat_ticks(r, q)`.
- **Tropical light logic & optical circuits (`HE-LFR-01`/`02`, `HE-WAL-01`):** `ph_trop_add(a, b)`, `ph_trop_min(a, b)`, `ph_trop_meet(p1, a, p2, b)`, `ph_trop_sub(p1, a, p2, b)`, `ph_trop_wave_min(p1, a, p2, b, probe, steps)`, `ph_trop_wave_sub(p1, a, p2, b, steps)`, `ph_nor(a, b)`, `ph_nor_wave(a, b)`, `ph_not(a)`, `ph_or(a, b)`, `ph_and(a, b)`, `ph_xor(a, b)`, `ph_ha(a, b)`, `ph_fa(a, b, cin)`, `ph_add4(x, y)`, `ph_add4_sum(x, y)`, `ph_circuit_run(p, q, k)`, `ph_circuit_and(p, q)`, `ph_list_lcm(cs)`, `ph_query(w, x, y, clocks, d)`, `ph_query_pair(w, x, y, clocks, d)`.

#### #32 `src/unified/bp_save_audit.hny` (232 lines, 117 symbols)
- **Stage-2 64-case bit-packed GF(2) boolean algebra (`HE-EPO-03`, `HE-SIL-29`):** `bp_yes(h)`, `bp_both(a, b)`, `bp_either(a, b)`, `bp_differ(a, b)`, `bp_not(a)`, `bp_unless(a, b)`, `bp_choose(c, a, b)`, `bp_all3(a, b, c)`, `bp_any3(a, b, c)`, `bp_one3(a, b, c)`, `bp_none3(a, b, c)`, `bp_equiv(a, b)`, `bp_how_many(h)`, `bp_bit_at(h, i)`, `bp_lane(vs)`, `bp_lane_to_list(h, n)`, `bp_mod_sols_mask(n, p, target)`, `bp_count_mod_sols(n, p, target)`.
- **Parallel CSP & 3-closure CSV/TSV cross-auditor:** `bp_csp_alive(c0, c1, c2)`, `bp_csp_contradiction(c0, c1, c2)`, `bp_csp_decided(c0, c1, c2)`, `bp_csp_open(c0, c1, c2)`, `bp_csp_propagate_pair(a0, a1, a2, b0, b1, b2)`, `bp_csp_stand(c0, c1, c2)`, `bp_tsv_uniform(txt)`, `bp_audit3(f, b, c, m)`, `bp_audit_label(code)`, `bp_audit_deva(code)`, `bp_audit_iast(code)`, `bp_csv_audit3(txt, m)`, `bp_query(w, h, pr, f, b, c, m)`, `bp_query_csv(w, h, pr, txt, m)`.

---

### Layer 11: HoneyMind Intelligence Model Primitives (Libs #33–#38)

#### #33 `src/unified/im_plane_search.hny` (215 lines, 109 symbols)
- **HPLANE zero-walk search & prefix sums:** `ip_text_bytes_hld(txt)`, `ip_plane_hits(txt, nd)`, `ip_plane_count(txt, nd)`, `ip_prefix_sums(h, n)`, `ip_prefix_at(rs, p)`, `ip_bisect_hit(rs, n, tgt)`, `ip_plane_find_first(txt, nd)`, `ip_plane_find_all(txt, nd)`, `ip_sanskrit_count(txt, nd)`, `ip_sanskrit_find(txt, nd)`, `ip_sanskrit_find_all(txt, nd)`.
- **Scatter-add histogram, argmin & 64-bit halving tree reduction:** `ip_hist_scatter(vals, n, r)`, `ip_argmin(vals, n)`, `ip_min_val(vals, n)`, `ip_pack64(cnt, sum)`, `ip_unpack_cnt(v)`, `ip_unpack_sum(v)`, `ip_unpack_pair(v)`, `ip_tree_reduce(vals, n)`, `ip_tree_sum_cnt(vals, n)`, `ip_dispatch(w, a, b)`, `ip_dispatch_pair(w, a, b)`.

#### #34 `src/unified/im_context_tower.hny` (152 lines, 72 symbols)
- **256-adic context tower (`HE-NLM-02`, `HE-SAR-04`):** `ic_tower_build(txt, max_k)`, `ic_tower_pack(tw, q_txt, k)`, `ic_tower_count(tw, q_txt, k, b)`, `ic_tower_total(tw, q_txt, k)`, `ic_pack_get(packed, byte_val)`, `ic_pack_total(packed)`, `ic_follower_count(txt, q_txt, k, b)`, `ic_follower_total(txt, q_txt, k)`, `ic_best_follower(packed)`.
- **Sanskrit varṇa tower & salience past rest (`HE-HLD-03`, `HE-RPL-01`):** `ic_skt_tower_build(corpus_txt, max_k)`, `ic_skt_tower_pack(corpus_txt, prompt_txt, k)`, `ic_skt_follower_count(corpus_txt, prompt_txt, k, sound_idx)`, `ic_skt_follower_total(corpus_txt, prompt_txt, k)`, `ic_skt_next_sound(corpus_txt, prompt_txt, k)`, `ic_salience_ratio(c_word, len_all, c_total, len_focus)`, `ic_salience_past_k(c_word, len_all, c_total, len_focus, factor)`, `ic_salience_past(c_word, len_all, c_total, len_focus)`, `ic_word_salience_past(w, focus_txt, all_txt)`, `ic_dispatch(w, a, b, c, d)`.

#### #35 `src/unified/im_flow_epistemic.hny` (227 lines, 95 symbols)
- **Law L1 gate, ask-back & mutual-wall rejection:** `ie_back_line(lhs, rhs, mod_p)`, `ie_back_expr(lhs, rhs, mod_p)`, `ie_gate_verdict(n_asks, n_decided, n_walls, n_choices, n_probs)`, `ie_gate_standing(n_asks, n_decided, n_walls, n_choices, n_probs)`, `ie_gate_kept_standing(admitted)`, `ie_mutual_wall(has_wall, keep_a, keep_b)`, `ie_mutual_wall_pair(wall_joint, wall_alone, keep_a, keep_b)`.
- **Order-independent witness holdings & rest:** `ie_wit_key(wtx)`, `ie_wit_keys(ws)`, `ie_sort_keys(ks)`, `ie_sort_witnesses(ws)`, `ie_holding_join(h1, h2)`, `ie_holding_join_counts(c1, c2)`, `ie_holding_count(counts)`, `ie_holding_max(counts)`, `ie_holding_ties(counts)`, `ie_holding_rest(counts)`, `ie_holding_lean(counts)`, `ie_holding_standing(counts)`.
- **Sealed lean scoring, rotation & LOO:** `ie_score_lean(pred_val, has_pred, truth_val, has_wall)`, `ie_score_label(code)`, `ie_witness_after_score(code)`, `ie_rot_shift(xs, shift)`, `ie_rot_matches(preds, truths, shift)`, `ie_loo_needed(base_decided, loo_decided_flags)`, `ie_loo_count(base_decided, loo_decided_flags)`, `ie_query(w, n_asks, n_decided, n_walls, n_choices, n_probs, counts, pred_val, has_pred, truth_val, has_wall)`, `ie_dispatch(w, gate_args, counts, score_args)`.

#### #36 `src/unified/im_rule_induce.hny` (195 lines, 105 symbols)
- **Centered-residue modular arithmetic (`mod 1,000,003`):** `ir_modp(x)`, `ir_center(x)`, `ir_is_small(x)`, `ir_addp(a, b)`, `ir_subp(a, b)`, `ir_mulp(a, b)`, `ir_powp(base, exp)`, `ir_invp(a)`, `ir_divp(a, b)`.
- **4-form rule induction, adjudication & `.hny` emitter:** `ir_fit_f1(seq)` ($a + d(n-1)$), `ir_fit_f2(seq)` (quadratic), `ir_fit_f3(seq)` ($p s_{n-1} + q$), `ir_fit_f4(seq)` ($p s_{n-1} + r s_{n-2}$), `ir_induce_all(seq)`, `ir_adjudicate(seq)`, `ir_standing(seq)` (`"lean"`/`"even"`/`"none"`), `ir_next_val(seq)`, `ir_emit_form_hny(form_id, seq)`, `ir_standing_deva(st)`, `ir_standing_iast(st)`, `ir_query(w, seq)`.

#### #37 `src/unified/im_plant_measure.hny` (220 lines, 96 symbols)
- **6-axis semantic fidelity holding (`HE-HLD-01`, `HE-JON-02`, `HE-RJW-01`):** `im_fidelity_vec(said, kept, lost, brought, open, turned, reworded)`, `im_fidelity_holding(said, kept, lost, brought, open, turned, reworded)`, `im_fidelity_dist(h)`, `im_fidelity_amount(h)`, `im_fidelity_exact(said, kept, lost, brought, open, turned, reworded)`, `im_fidelity_verdict(said, kept, lost, brought, open, turned, reworded)`, `im_kept_said_clock(kept, said)`, `im_kept_said_agree(kept, said)`.
- **Order-invariant set distance & `HE-OLN-01` alignment:** `im_set_apart(a, b)`, `im_reverse_list(xs)`, `im_turn_clauses(cs, sep)`, `im_lines_apart(t1, t2)`, `im_skt_set_apart(words_a, words_b)`, `im_bag_hash(words)`, `im_commute_shadow(words, neg_parity)`, `im_order_sig(left_words, right_words)`, `im_order_shadow_same(l1, r1, l2, r2)`, `im_order_strict(l1, r1, l2, r2)`, `im_order_audit(l1, r1, l2, r2)`, `im_seq_same(a, b)`, `im_query(w, h, wa, wb, l1, r1, l2, r2)`.

#### #38 `src/unified/im_memory_near.hny` (227 lines, 111 symbols)
- **MEM3 firewall crystal & MEM2 tick coordinates (`HE-TIM-02`):** `in_firewall_width(n_blocks)`, `in_firewall_is_wall_col(idx)`, `in_firewall_col_at(idx, clk_block)`, `in_firewall_block_of(idx)`, `in_firewall_cols(n_blocks, clk_block)`, `in_firewall_isolated(col_a, col_b)`, `in_tick_encode(v, t, mod_p)`, `in_tick_read(f, t, mod_p)`, `in_tick_diff(v1, v2, t, mod_p)`, `in_tick_invariant(v1, v2, t, mod_p)`.
- **Circular modular proximity (`samīpe` / `समीपे`):** `in_mod_dist(a, b, p)`, `in_samipe_mask(vals, target, radius, p)`, `in_samipe_count(vals, target, radius, p)`, `in_samipe_ring_mask(vals, target, exact_d, p)`, `in_samipe_ring(vals, target, radius, p)`, `in_nearest_idx(vals, target, p)`.
- **7-bit Pāṇinian phonetic kinship & Sanskrit stemmer:** `in_phon_class(s)`, `in_phon_sig(t)`, `in_phon_counts(t)`, `in_phon_kin(t)`, `in_phon_kin_shared(m1, m2)`, `in_phon_near(t1, t2)`, `in_skt_stem(w)`, `in_dispatch(w, a, b, p, t1, t2, name)`, `in_dispatch_count(w, vals, target, radius, p, t1, t2, name)`, `in_query_num(w, a, b, p, t1, t2, name)`.

---

### Layer 12: Unified 3D World Engine — Physics, PBR, Scene Graph, Cinema Camera, Declarative World Compiler, 4D-ESFR & World Audio (Libs #39–#45)

#### #39 `src/unified/world_physics.hny` (227 lines, 119 symbols)
Wires exact $O(1)$ movers, clock-folded bouncing, 360-clock orbits, wave buoyancy, analytic 3D & bouncing-wall collisions (`hx_movers_exact.hny`), 3D CSG solids & ocean waves (`hx_solids_waves.hny`), 3D terrain heightfields (`tour3d.hny`), native engine physics (`native_physics.hny`), **Q4 fixed-point coupled stream-to-vessel collision & containment physics**, and **general coupled mechanics (rigid drop/bounce, harmonic oscillators & Archimedes buoyancy)** into a unified pure-scalar dynamic 3D world with `Deva == IAST` Sanskrit dispatch.
- **Dynamic body tuple (18 elements), $O(1)$ kinematics & Law-L1 check:** `wp_body(shape_kind, mat_id, p0x, p0y, p0z, vx, vy, vz, motion_kind, r, hy, hz, lo_x, lo_y, lo_z, hi_x, hi_y, hi_z)` *(shapes `0..6`: inactive, sphere, box, cylinder_y, round_cube, hollow_cube, pillar; motions `0..4`: static, linear jump, clock-folded 3D bounce, 360-clock XZ orbit, wave-buoyant)*, `wp_body_pos(B, t)` *($O(1)$ integer `[px, py, pz]` at any tick `t`)*, `wp_body_eval(B, t)` *(`[shape_kind, mat_id, px, py, pz, r, hy, hz]`)*, `wp_body_check(B)` *(`"decided"` or `"a wall: ..."` via `WP_CHK_MSGS`)*.
- **Pure-scalar 3D geometry, ray-marcher, normals & occlusion (ZERO list literals/indexing — safe inside `after 1`):** `wp_hit_pillar_s(cx, cy, cz, r, hy, x, y, z)`, `wp_body_hit_s(k, cx, cy, cz, r, hy, hz, x, y, z)`, `wp_ground_h_s(wmode, t1, t2, t3, wisl, wmtn, wtree, wvil, wtmp, wlake, wriver, x, z)` *(`wmode`: `0` flat, `1` terrain, `2` ocean waves, `3` island+waves)*, `wp_scene_hit_s(...)` *(returns hit tag `0..4`: miss, ground, body1..3)*, `wp_scene_march_s(...)` *(16 coarse steps `t = 8..340` + 4 binary halving steps; returns packed `t_hit + 1024 * hit_tag`)*, `wp_ground_nx_s(...)`, `wp_ground_ny_s` (`4`), `wp_ground_nz_s(...)`, `wp_body_nx_s(k, cx, cy, cz, r, hy, hz, px, py, pz)`, `wp_body_ny_s(...)`, `wp_body_nz_s(...)`, `wp_occluded_s(ox, oy, oz, lx, ly, lz, max_t, ...)` *(8-step shadow occlusion ray marcher)*.
- **Analytic collisions & native engine physics bridges:** `wp_bodies_meet_time(B1, B2)` *(exact rational meeting time via `hm_meet_time_3d` / `hm_meet_bounce_2d` / `hm_meet_bounce_1d`; `-1` if never)*, `wp_bodies_meet_tick(B1, B2)` *(exact first whole collision tick; `-1` if never)*, `wp_wave_buoyancy_y(x, z, t)`, `wp_fluid_info(n)` *(`[shear, bulk, keeps]`)*, `wp_front_radius_word(w, k)`.
- **Bilingual Sanskrit physics-world dispatch (`Deva == IAST` via `nsa_sounds`):** `wp_motion_id(w)`, `wp_shape_id(w)`, `wp_wmode_id(w)`, `wp_body_sanskrit(shape_w, mat_id, p0x, p0y, p0z, vx, vy, vz, motion_w, r, hy, hz, lo_x, lo_y, lo_z, hi_x, hi_y, hi_z)`.
- **Coupled stream-to-vessel collision & containment physics (Q4 fixed-point, shared with Lib #45 `world_audio.hny`):**
  - Exact integer square roots & rounding: `ph_cp_isqrt_s(n)` *(pure-scalar $O(1)$ exact `isqrt` for $0 \le n < 2^{52}$, safe inside `after 1`)*, `ph_isqrt(n)` *(arbitrary-precision exact `floor(sqrt(n))` for all $n \ge 0$)*, `ph_cp_div16(v)` *(symmetric round-to-nearest division by 16)*.
  - Ballistic trajectory & vessel rim containment: `ph_fall_time_q4(dy_q4, vy0_q4, g_q4)` *(exact Q4 flight time solving $v_{y0} t + \frac{1}{2} g t^2 = \Delta y$)*, `ph_stream_landing_x_q4(sx_q4, sy_q4, vx_q4, vy0_q4, g_q4, target_y_q4)`, `ph_stream_hits_vessel(sx_q4, sy_q4, sz_q4, vx_q4, vy0_q4, g_q4, gx_q4, gz_q4, gr_q4, gh_q4)` *(`1` iff stream lands within vessel rim $(l_x - g_x)^2 + (s_z - g_z)^2 \le g_r^2$ from above $s_y > g_h$, else `0`)*.
  - Coupled fill & overflow clocks (pure scalar, safe inside `after 1`): `ph_coupled_fill_q4(t_q4, h_start_q4, rim_h_q4, rate_q4, hits_vessel)` *(rises smoothly from `h_start_q4` to `rim_h_q4` when `hits_vessel == 1`, else flat)*, `ph_coupled_overflow_q4(t_q4, h_start_q4, rim_h_q4, rate_q4, hits_vessel)` *(elapsed Q4 overflow time past rim saturation; `0` when miss or pre-full)*.
- **General coupled mechanics (Part 6, v1.6.0 — pure scalar, safe inside `after 1`):**
  - Rigid drop & elastic bounce: `ph_impact_time_q4(h0_q4, g_q4)` *(exact Q4 drop time $\sqrt{2 h_0 / g}$)*, `ph_impact_vel_q4(h0_q4, g_q4)` *(exact Q4 impact velocity $\sqrt{2 g h_0}$)*, `ph_bounce_height_q4(t_q4, h0_q4, g_q4, rest_q8)` *($O(1)$ drop + primary elastic rebound with restitution `rest_q8` in `[0..256]`)*.
  - Harmonic oscillators & Archimedes buoyancy: `ph_osc_pos_q4(t_q4, amp_q4, period_q4, phase_q4)`, `ph_osc_vel_q4(t_q4, amp_q4, period_q4, phase_q4)` *(exact $O(1)$ pendulum/spring position & velocity via `g_arc`)*, `ph_buoyancy_submerge_q4(body_rho, fluid_rho, height_q4)` *(exact Q4 equilibrium submerged depth)*.

#### #40 `src/unified/world_pbr.hny` (344 lines, 210 symbols)
Exact integer Q8 (`0..256`) physically based material model, Sanskrit *karaṇa*/*viśeṣaṇa* material grammar, GGX microfacet BRDF, multi-light (sun + 2 inverse-square point lights), cast shadows, 1-bounce reflections, refracted glass/water transmission, and single-pass `after 1` 240×180 P6 PPM + SHA-256 world renderer.
- **12 canonical Q8 materials & pure-scalar accessors:** `pm_mat(ar, ag, ab, rough, metal, ior_q8, er, eg, eb, trans)`, `pm_mat_by_id(id)` *(`1` gold, `2` silver, `3` copper, `4` iron, `5` glass, `6` water, `7` crystal, `8` stone, `9` wood, `10` snow, `11` fire, `12` terracotta; fallback `8`)*, `pm_mid_s(id)`, `pm_mat_ar_s(id)`, `pm_mat_ag_s(id)`, `pm_mat_ab_s(id)`, `pm_mat_rough_s(id)`, `pm_mat_metal_s(id)`, `pm_mat_ior_s(id)`, `pm_mat_er_s(id)`, `pm_mat_eg_s(id)`, `pm_mat_eb_s(id)`, `pm_mat_trans_s(id)`.
- **Bilingual Sanskrit material & *karaṇa*/*viśeṣaṇa* grammar (`Deva == IAST`):** `pm_mat_id(w)` *(stem/nom/acc/instrumental for all 12 materials)*, `pm_mod_id(w)` *(`1` smooth `स्निग्ध`, `2` rough `रूक्ष`, `3` luminous `प्रभास्वर`, `4` clear `स्वच्छ`)*, `pm_apply_mod(M, mod_id)`, `pm_sentence_mat(W)` *(extracts base material & applies all modifiers across 8-slot line `W[0..7]`)*, `pm_mat_check(W)` *(`"decided"`, `"silent: no material word found"`, or `"a wall: conflicting materials on one line"`)*.
- **Exact integer microfacet PBR BRDF & attenuation (pure scalar):** `pm_ior_to_f0(ior_q8)`, `pm_fresnel_q8(cos_q8, f0)`, `pm_spec_lobe(ndoth_q8, rough)`, `pm_brdf_light_s(ar, ag, ab, rough, metal, ior_q8, nx, ny, nz, vx, vy, vz, lx, ly, lz, lr, lg, lb, atten)`, `pm_pt_atten(px, py, pz, lx, ly, lz, intensity)`.
- **Multi-light, cast shadows, 1-bounce reflections, transmission & 240×180 world renderer:** `pm_world_cfg(wmode, wflags9, body1, body2, body3, cam_eye, cam_tgt, sun_dir, sun_rgb, pt1, pt2)`, `pm_sky_s(...)`, `pm_ground_mat_s(...)`, `pm_shadow_s(...)`, `pm_direct_m_s(...)`, `pm_direct_id_s(...)`, `pm_refl_ray_s(...)`, `pm_trans_ray_s(...)`, `pm_shade_hit_s(...)`, `pm_pack_scene(SC, t)`, `pm_world_pixel(SC, t, x, y)`, `pm_world_plane(SC, t)`, `pm_render_world_ppm(SC, t)` *(129,615-byte binary P6 PPM)*, `pm_render_world_digest(SC, t)`, `pm_render_world_sha256(SC, t)`.

#### #41 `src/unified/world_scene_graph.hny` (432 lines, 262 symbols)
Open composable 3D scene graph & CSG SDF DAG with instancing, automatic AABB propagation, incremental surgical editing, Law-L1 validation, general iterative sphere tracing + PBR shading, fast scalar-compiled `after 1` 240×180 P6 PPM rendering, and bilingual Sanskrit scene-graph language.
- **Constants & 16-element node format (Q4 scale `SG_SCALE = 16`):** `SG_SCALE`, `SG_INF`, `SG_DAG_TAG`, `SG_ZERO_NODE`, `SG_EMPTY_SLOT`, `SG_CHK_MSGS`, `SG_OP_SPHERE`..`SG_OP_CAPSULE_Y` (`1..7`), `SG_OP_UNION`..`SG_OP_SMOOTH_UNION` (`10..13`), `SG_OP_TRANSLATE`..`SG_OP_MOVER` (`20..25`), `SG_OP_INSTANCE` (`30`), `sg_node(op, mat_id, c0, c1, p0, p1, p2, p3, p4, p5, bx0, by0, bz0, bx1, by1, bz1)`.
- **Pure-scalar Q4 SDF primitives & CSG combinators:** `sg_sdf_sphere_s(x, y, z, r)`, `sg_sdf_box_s(x, y, z, hx, hy, hz)`, `sg_sdf_cyl_y_s(x, y, z, r, hy)`, `sg_sdf_torus_y_s(x, y, z, R, r)`, `sg_sdf_cone_y_s(x, y, z, r, h)`, `sg_sdf_plane_y_s(y, y0)`, `sg_sdf_capsule_y_s(x, y, z, r, hh)`, `sg_eval_prim_s(op, x, y, z, p0, p1, p2)`, `sg_smin_s(d0, d1, k)`, `sg_csg_d_s(op, k, d0, d1)`, `sg_csg_m_s(op, d0, m0, d1, m1)`.
- **Unbounded DAG container, builders, automatic AABBs, surgical edits & Law-L1 validator:** `sg_empty`, `sg_len(G)`, `sg_add(G, nd)`, `sg_node_at(G, idx)`, `sg_bounds(G, idx)` *(`[bx0, by0, bz0, bx1, by1, bz1]`)*, `sg_sphere(mat_id, r)`, `sg_box(mat_id, hx, hy, hz)`, `sg_cyl_y(mat_id, r, hy)`, `sg_torus_y(mat_id, R, r)`, `sg_cone_y(mat_id, r, h)`, `sg_plane_y(mat_id, y0)`, `sg_capsule_y(mat_id, r, hh)`, `sg_add_prim(G, nd)`, `sg_add_union(G, c0, c1)`, `sg_add_inter(G, c0, c1)`, `sg_add_diff(G, c0, c1)`, `sg_add_smooth(G, c0, c1, k)`, `sg_add_translate(G, c0, tx, ty, tz)`, `sg_add_rot_y(G, c0, ca, sa, h)`, `sg_add_scale(G, c0, num, den)`, `sg_add_repeat_xz(G, c0, cx, cz)`, `sg_add_mirror_x(G, c0)`, `sg_add_mover(G, c0, mkind, vx, vy, vz, lo, hi)`, `sg_add_instance(G, target_idx, mat_id, tx, ty, tz)`, `sg_replace_node(G, idx, new_nd)`, `sg_set_mat(G, idx, new_mat_id)`, `sg_set_pos(G, idx, tx, ty, tz)`, `sg_check(G)` *(`"decided"` or `"a wall: ..."` diagnostic)*.
- **Iterative DAG evaluator, sphere tracer, PBR shader & fast scalar-compiled 240×180 PPM renderer:** `sg_eval_sdf(G, root, x_q4, y_q4, z_q4, t)` *(`[dist_q4, mat_id]`)*, `sg_sdf_at(G, root, x, y, z, t)`, `sg_eval_normal(G, root, x_q4, y_q4, z_q4, t)`, `sg_sphere_trace_q4(...)`, `sg_sphere_trace(G, root, ex, ey, ez, dx, dy, dz, t, max_steps, max_dist)` *(`[hit, dist_world, mat_id, hx_q4, hy_q4, hz_q4]`)*, `sg_shadow(G, root, hx_q4, hy_q4, hz_q4, lx, ly, lz, max_dist, t)`, `sg_pbr_shade_ray(G, root, ex, ey, ez, dx, dy, dz, t, sun_dir, sun_rgb, pt1)`, `sg_compile_fast(G, root, t)`, `sg_fast_pixel(G, root, cam_eye, cam_tgt, sun_dir, sun_rgb, pt1, t, x, y)`, `sg_render_fast_plane(...)`, `sg_render_fast_ppm(...)` *(129,615-byte binary P6 PPM)*, `sg_render_fast_digest(...)`, `sg_render_fast_sha256(...)`.
- **Bilingual Sanskrit scene-graph builders (`Deva == IAST` via `nsa_sounds`):** `sg_op_id(w)`, `sg_prim_sanskrit(shape_w, mat_w, p0, p1, p2)`, `sg_inst_sanskrit(target_idx, mat_w, tx, ty, tz)`, `sg_add_inst_sanskrit(G, target_idx, mat_w, tx, ty, tz)`, `sg_add_op_sanskrit(G, op_w, c0, c1, p0, p1, p2)`, `sg_op_sanskrit(G, op_w, c0, c1, p0, p1, p2)`.

#### #42 `src/unified/world_camera.hny` (284 lines, 164 symbols)
Physical cinema camera rig (20-element tuple), 5 optical projections, 6-plane AABB frustum culling (`sg_bounds` compatible), interactive Sanskrit camera control algebra, $O(1)$ choreography, ACES filmic curve, radial vignetting, deterministic 4-tap thin-lens Depth-of-Field rendering, and **ergonomic 3-argument studio camera builders**.
- **Cinema rig, Law-L1 validator & updaters:** `cm_cam(ex, ey, ez, tx, ty, tz, roll_deg, focal_mm, sensor_w_mm, sensor_h_mm, aperture_f10, focus_dist, near_clip, far_clip, proj_kind, ortho_w, k1_q8, shutter_deg, ev_q8, vignette_q8)`, `CM_CHK_MSGS`, `cm_check(cam)` *(`"decided"` or `"a wall: ..."`)*, `cm_set_eye_tgt(...)`, `cm_set_eye(C, ex, ey, ez)`, `cm_set_tgt(C, tx, ty, tz)`, `cm_dist3(x0, y0, z0, x1, y1, z1)`.
- **Ergonomic 3-argument studio camera builders (Part F, v1.6.0):** `cm_look(eye3, tgt3, focal_mm)` *(full-frame 36×24mm cinema rig with auto-focus, f/2.8, soft vignette)*, `cm_studio_cam(w, eye3, tgt3)` *(accepts any bilingual Sanskrit lens preset `विस्तारः`..`विश्वचक्षुः` or projection word `यथादृष्टिः`..`विस्तृतदृष्टिः`, Deva == IAST)*.
- **Orthonormal basis, projection & 6-plane AABB frustum culling:** `cm_basis(cam)` *(`[fx, fy, fz, rx, ry, rz, ux, uy, uz, dist]` with exact 360-clock Dutch roll)*, `cm_focal_px(cam, w)`, `cm_focal_py(cam, h)`, `cm_focal_px_eff(cam, w)`, `cm_project_point(cam, w, h, px, py, pz)` *(`[sx, sy, depth, in_view]`)*, `cm_aabb_visible(cam, w, h, aabb6)`.
- **Thin-lens optics, ACES filmic curve, vignetting & $O(1)$ choreography:** `cm_coc_radius(dist, focus_dist, focal_mm, aperture_f10)`, `cm_tonemap_ch_s(c, ev_q8)`, `cm_tonemap_rgb_s(rgb, ev_q8)`, `cm_vignette_s(rgb, u_q8, v_q8, vig_q8)`, `cm_orbit_cam(cam, cx, cz, deg_per_tick, t)`, `cm_dolly_zoom(cam, new_dist)`, `cm_spline_cam(c0, c1, c2, c3, tau_q8)`, `cm_autofocus_body(cam, body, t)`.
- **Interactive camera algebra & bilingual Sanskrit dispatch (`Deva == IAST`):** `cm_move_forward(cam, step)`, `cm_strafe(cam, step)`, `cm_elevate(cam, step)`, `cm_yaw(cam, deg)`, `cm_pitch(cam, deg)`, `cm_roll(cam, deg)`, `cm_zoom(cam, delta_mm)`, `cm_rack_focus(cam, new_focus)`, `cm_proj_id(w)`, `cm_cmd_id(w)`, `cm_apply_cmd(cam, cmd_w, amt)`, `cm_preset_id(w)`, `cm_lens_preset(w, eye, target)`.
- **Pure-scalar multi-projection & deterministic 4-tap DoF 240×180 PPM renderer:** `cm_sin_q8_s(a)`, `cm_cos_q8_s(a)` *(Bhāskara I)*, `cm_dist_q8_s(u_q8, v_q8, k1_q8)`, `cm_ray_org_x_s`/`y_s`/`z_s`, `cm_ray_dir_x_s`/`y_s`/`z_s`, `cm_world_pixel(SC, cam, t, x, y)`, `cm_world_plane(SC, cam, t)`, `cm_render_world_ppm(SC, cam, t)`, `cm_render_world_digest(SC, cam, t)`, `cm_render_world_sha256(SC, cam, t)`, `cm_dof_pixel(SC, cam, t, x, y)`, `cm_dof_plane(SC, cam, t)`, `cm_render_dof_ppm(SC, cam, t)`, `cm_render_dof_digest(SC, cam, t)`, `cm_render_dof_sha256(SC, cam, t)`.

#### #43 `src/unified/world_export.hny` (464 lines, 265 symbols)
Pure-Honey **Declarative N-Node World & Sanskrit Sentence-to-World Compiler** (arbitrary $N$ nodes, typed builders, natural-language Sanskrit clauses, 12 shapes, 18 procedural optical materials, auto-generated `cell_hits_dynamic_4d` & `ray_hits_dynamic_4d` envelopes, Snell refraction, Beer-Lambert absorption & caustics) compiling cleanly to **all 4 backends** (96-byte WGSL, 128-byte 4D-ESFR WGSL via Lib #44, GLSL `#version 450`, and Pixar OpenUSD `#usda 1.0`), plus direct 4-slot Scene-Graph DAG export.
- **Formatting & Law-L1 pre-export gate:** `WE_NL`, `WE_Q`, `we_f2(v_scaled, scale)` *(exact 2-decimal integer formatter)*, `we_i_s(v)`, `we_rgb_f(r, g, b)`, `we_v3_f(x, y, z, s)`, `we_v4_f(x, y, z, w, sx, sy, sz, sw)`, `we_export_check(G, cam)` *(`"decided"` iff both `sg_check(G)` and `cm_check(cam)` are `"decided"`)*, `we_cam_fdist(cam)`.
- **Direct Scene-Graph target exporters:** `we_emit_wgsl(G, root, cam, sun_dir, sun_rgb, pt1, t)`, `we_emit_glsl(G, root, cam, sun_dir, sun_rgb, pt1, t)`, `we_emit_usda(G, root, cam, sun_dir, sun_rgb, pt1, t)`.
- **Bilingual Sanskrit export dispatcher (`Deva == IAST` via `nsa_sounds`):** `we_format_id(w)` *(`1` `जालचित्रम्`/`jālacitram` WGSL, `2` `तेजःसूत्रम्`/`tejaḥsūtram` GLSL, `3` `विश्वलेखः`/`viśvalekhaḥ` USDA)*, `we_export_word(fmt_w, G, root, cam, sun_dir, sun_rgb, pt1, t)` *(Law-L1 gated, lazy `until`-guarded)*, `we_export_sha256(fmt_w, G, root, cam, sun_dir, sun_rgb, pt1, t)`.
- **Declarative N-Node World IR & Photorealistic GPU WGSL Compiler (Part F — zero 4-primitive cap, zero hand-written WGSL):**
  - Arbitrary-length cons-list World IR (16-int node tuples): `we_world_empty`, `we_node(shape_id, mat_id, is_dyn, cx, cy, cz, p0, p1, p2, p3, p4, p5, b_rad, cop, ck, aux)`, `we_world_add(W, node)`, `we_world_len(W)`, `we_world_rev(W)`.
  - Bilingual Sanskrit shape & procedural optical material resolvers (`Deva == IAST`): `we_shape_id(w)` *(`1..7` base SDFs + `8` `कलशः` hollow lathe vessel, `9` `दण्डः` 4th-degree Bezier handle, `10` `धारा` continuity-equation ballistic fluid stream + droplets, `11` `तरङ्गः` rising rippling pool + overflow curtain & tabletop puddle, `12` `भित्तिः` back studio wall)*, `we_mat_style_id(w)` *(`13` `मृत्तिका` artisan dual-glaze stoneware, `14` `स्वच्छजलम्` optical water IOR 1.333, `15` `काचः` crystal glass IOR 1.52, `16` `काष्ठपीठम्` walnut tabletop + caustics, `17` `सुधाभित्तिः` sunlit Venetian plaster wall, `18` `इन्द्रधनुष्पात्रम्` luminous alabaster, plus canonical `1..12` fallback via `pm_mat_id`)*, `we_node_skt(shape_w, mat_w, is_dyn, cx, cy, cz, p0, p1, p2, p3, p4, p5, b_rad, cop, ck, aux)`.
  - Law-L1 validator & WGSL compiler: `we_world_check(W, cam)` *(`"decided"` or `"a wall: ..."`)*, `we_cw_body(W, cam, sun_dir, sun_rgb, env_kind)` *(shared compiled SDF + 4D dynamic envelope + optical shader body reused by Lib #44 `ef_compile_world_esfr`)*, `we_compile_world_wgsl(W, cam, sun_dir, sun_rgb, env_kind)` *(emits complete 96-byte `Uniforms` WGSL with `proj_kind == 16u` 4D Temporal-ESFR fast path; `env_kind`: `0` sunlit studio, `1` daylight sky, `2` night sky)*, `we_compile_world_sha256(W, cam, sun_dir, sun_rgb, env_kind)`.
- **Ergonomic Typed Builders, Sanskrit Sentence-to-World Compiler & Multi-Backend N-Node Exporters (Part G, v1.6.0):**
  - Typed constructors (zero 16-int boilerplate): `we_floor(mat_w, y)`, `we_wall(mat_w, z)`, `we_sphere(mat_w, x, y, z, r)`, `we_box(mat_w, x, y, z, hx, hy, hz)`, `we_cylinder(mat_w, x, y, z, r, hh)`, `we_torus(mat_w, x, y, z, big_r, sm_r)`, `we_cone(mat_w, x, y, z, r, h)`, `we_capsule(mat_w, x, y, z, r, hh)`, `we_kalasha(mat_w, x, y, z, rf_q4, rb_q4, rn_q4, hh_q4, tilt, spout_q4, wall_q4, dyn)`, `we_handle(mat_w, x, y, z, rt_q4, span_q4, top_q4, bot_q4, tilt, dyn)`, `we_stream(mat_w, sx, sy, sz, tx, ty, tz, r0_q4, grav, drops, dyn)`, `we_pool(mat_w, x, y, z, r_q4, h_q4, hs_q4, he_q4, fsec_q4, ov, dyn)`.
  - Modifiers & list builder: `we_cop_id(w)` *(`योगः`/`छेदः`/`अन्तरम्`/`सन्धिः`)*, `we_with_dyn(nd, is_dyn)`, `we_with_csg(nd, cop_w, ck_q4)`, `we_with_bounds(nd, brad)`, `we_world_from_list(L)`.
  - Natural-language Sanskrit sentence-to-world compiler (`Deva == IAST`, `HE-1`): `we_clause_node(W8)` *(parses shape, material, location `उपरि`/`अधः`/`वामे`/`दक्षिणे`/`अग्रे`/`पृष्ठे`/`मध्ये`, size `बृहत्`/`महान्`/`लघु`/`अल्पम्`, and motion verb `चलति`/`पतति`/`भ्रमति`/`प्रवहति` vs `तिष्ठति`/`अस्ति`)*, `we_sentences_world(S_list)`.
  - Unified N-node GLSL 450, OpenUSD & bilingual dispatcher: `we_compile_world_glsl(W, cam, sun_dir, sun_rgb, env_kind)`, `we_compile_world_usda(W, cam, sun_dir, sun_rgb)`, `we_compile_world_word(fmt_w, W, cam, sun_dir, sun_rgb, env_kind)` *(Law-L1 gated, lazy `until` dispatch across WGSL/GLSL/USDA)*, `we_compile_world_word_sha256(fmt_w, W, cam, sun_dir, sun_rgb, env_kind)`.

#### #44 `src/unified/world_esfr.hny` (309 lines, 174 symbols)
4D Temporal-Spatial Epistemic Stage-Front Resolution (**4D-ESFR**, `कालस्थैर्यम्`): sparse dyadic stage-tower, exact integer 4D temporal Lipschitz reuse certificates, optical defocus & fovea stage caps, aperiodic 8-fold quasicrystal sub-sampler (`HE-QPO-07`), and both Scene-Graph and 1-call-site Declarative N-Node World 3-pass indirect WebGPU WGSL emitters (128-byte `EsfrUniforms` contract, $\le 32\text{ MiB}$ VRAM, up to 64K virtual acuity).
- **Configuration, flags, virtual acuity & Law-L1 validator:** `EF_FLAG_HEATMAP` (`1`), `EF_FLAG_COC` (`2`), `EF_FLAG_FOVEA` (`4`), `EF_FLAG_QC_AA` (`8`), `EF_FLAG_TEMPORAL` (`16`), `EF_POW2`, `ef_pow2(k)`, `ef_cfg(root_w, root_h, max_stage, color_thresh, max_cells, fovea_u_q8, fovea_v_q8, fovea_rad_q8, flags)`, `ef_effective_w(cfg)`, `ef_effective_h(cfg)`, `EF_CHK_STAGE`, `EF_CHK_GRID`, `ef_check(cfg, G, cam)`.
- **Core exact integer ESFR & 4D Temporal Lipschitz primitives:** `ef_ilog2(n)`, `ef_coc_stage_cap_raw(dist, focus_dist, focal_mm, ap_f10, sw, max_stage, virt_w)`, `ef_coc_stage_cap(dist, cam, max_stage, virt_w)`, `ef_fovea_stage_cap(u_q8, v_q8, cfg)`, `ef_qc_offset_x(idx, span_q8)`, `ef_qc_offset_y(idx, span_q8)`, `ef_cone_decided(G, root, ex, ey, ez, dx, dy, dz, cell_tan_q8, max_dist, t)`, `ef_temp_disp_q4(vmax_q4, dt_q4)`, `ef_temp_decided(d_dyn_q4, r_cone_q4, vmax_q4, dt_q4, cam_static)`, `ef_cell_standing(c00, c10, c01, c11, m00, m10, m01, m11, thresh)` *(`0` `decided`, `1` `a choice` active front)*, `ef_cell_heatmap_rgb(standing, stage, max_stage)` *(`0` green decided, `1` gold→red front, `2` blue CoC-capped, `3` cyan `decided_temporal`)*.
- **Sparse Dyadic Stage-Tower Evaluators:** `ef_eval_tower(cfg, G, root, cam, sun_dir, sun_rgb, pt1, t)` *(`[eval_cells, d_sky, d_int, d_coc, f_esc, virt_px, savings_pct]`)*, `ef_eval_tower_4d(cfg, G, root, cam, sun_dir, sun_rgb, pt1, t, vmax_q4, dt_q4, cam_static)` *(`[eval_cells, d_sky, d_int, d_coc, d_temp, f_esc, virt_px, savings_pct]`)*.
- **Bilingual Sanskrit ESFR dispatcher (`Deva == IAST` via `nsa_sounds`):** `ef_term_id(w)` *(`1` `स्तरावधिः`/`starāvadhiḥ`, `2` `अग्रसीमा`/`agrasīmā`, `3` `दृष्टिकेन्द्रम्`/`dṛṣṭikendram`, `4` `कणजालम्`/`kaṇajālam`, `5` `संकोचः`/`सङ्कोचः`/`saṃkocaḥ`/`saṅkocaḥ` with Pāṇini 8.4.58 parity, `6` `कालस्थैर्यम्`/`kālasthairyam`)*.
- **3-Pass Indirect 128-Byte GPU 4D-ESFR WGSL Emitters (`esfr_seed` / `esfr_refine` / `esfr_prep_indirect`):**
  - Scene-Graph DAG target: `ef_emit_esfr_wgsl(G, root, cam, sun_dir, sun_rgb, pt1, t)`, `ef_emit_esfr_sha256(G, root, cam, sun_dir, sun_rgb, pt1, t)`, `ef_emit_esfr_checked(cfg, G, root, cam, sun_dir, sun_rgb, pt1, t)`.
  - Declarative N-Node World target (1-call-site `trace_and_shade` in `esfr_refine`, 0 in `esfr_seed`, auto-generated `cell_hits_dynamic_4d`): `ef_compile_world_esfr(W, cam, sun_dir, sun_rgb, env_kind)`, `ef_compile_world_esfr_sha256(W, cam, sun_dir, sun_rgb, env_kind)`, `ef_compile_world_esfr_checked(W, cam, sun_dir, sun_rgb, env_kind)`.

#### #45 `src/unified/world_audio.hny` (158 lines, 69 symbols)
Unified 8-Mode Multimodal World Audio Synthesis — pure-Honey physics-coupled acoustic synthesis driven by the exact same coupled world physics clock & mechanics (`ph_coupled_fill_q4`, `ph_coupled_overflow_q4`, `ph_cp_isqrt_s`, `ph_osc_vel_q4` in Lib #39) as the visual renderer, reusing RIFF/WAVE 16-bit PCM framing (`sd_wav_encode` in Lib #29) and native SHA-256 digesting (`nm_sha256_hex` in Lib #12). All sample synthesizers are strictly pure-scalar (zero list literals/indexing/`until`), executing in one parallel native `after 1` pass over `[n_samples, 1]`.
- **Constants, 8-mode bilingual Sanskrit acoustics dispatch (`Deva == IAST`) & Law-L1 validator:** `WA_MAX_AMP` (`32767`), `WA_BASE_HZ` (`320`), `WA_TERMS_DEVA`, `WA_TERMS_IAST`, `WA_CHK_MSGS`, `wa_sound_id(w)` *(`1` `जलनादः`/`jalanādaḥ`, `2` `पूरणस्वरः`/`pūraṇasvaraḥ`, `3` `प्रवाहध्वनिः`/`pravāhadhvaniḥ`, `4` `स्थिरमौनम्`/`sthiramaunam`, `5` `आघातः`/`āghātaḥ`, `6` `पवननादः`/`pavananādaḥ`, `7` `दोलननादः`/`dolananādaḥ`, `8` `समवायः`/`samavāyaḥ`)*, `wa_sound_deva(k)`, `wa_sound_iast(k)`, `wa_check(n_samples, hz, rim_h_q4)` *(`"decided"` or `"a wall: ..."` diagnostic)*.
- **Physical Helmholtz Cavity Resonance (coupled to `ph_coupled_fill_q4`):** `wa_isqrt_s(n)`, `wa_air_col_q4(water_h_q4, rim_h_q4)` *(end-corrected air column depth $\max(16, h_{\text{rim}} - h_{\text{water}} + 16)$)*, `wa_helmholtz_hz(water_h_q4, rim_h_q4, base_hz)` *(rises physically from `base_hz` at empty to $\sim 3\times$ at brim)*.
- **Pure-scalar deterministic DSP synthesizers (Modes 1–4 pouring & Helmholtz, safe inside `after 1`):** `wa_helm_phase(i, hz_s, r_s, hs, rt)` *(analytical phase-continuous Helmholtz chirp integral — zero phase clicks)*, `wa_helm_wave(ph)`, `wa_hash(x)`, `wa_noise(k)`, `wa_bubbles(i, hz_s)` *(two staggered upward-chirping Minnaert micro-oscillators)*, `wa_rush(i)`, `wa_fizz(i)`, `wa_patter(i, hz_s)`, `wa_env(i, n_samples, hz_s)` *(smooth 50ms fade-in/out envelope, strictly 0 at endpoints)*, `wa_pour_sample_i16(i, n_samples, hz, rim_h_q4, h_start_q4, rate_q4, hits_vessel)`, `wa_mode_sample_i16(mode_id, i, n_samples, hz, rim_h_q4, h_start_q4, rate_q4, hits_vessel)`.
- **General Multimodal World Audio Synthesizers (Part 5, Modes 5–8, v1.6.0 — safe inside `after 1`):**
  - `wa_impact_sample_i16(i, n_samples, hz, h0_q4, g_q4, pitch_hz)` *(Mode 5 `आघातः`: strictly `0` before exact ballistic impact tick `wa_imp_tick`, followed by damped 3-partial metallic/ceramic strike + contact transient scaled by impact speed)*.
  - `wa_wind_sample_i16(i, n_samples, hz, strength)` *(Mode 6 `पवननादः`: swirling low-pass filtered atmospheric wind with slow LFO gust)*.
  - `wa_osc_sample_i16(i, n_samples, hz, period_q4, pitch_hz)` *(Mode 7 `दोलननादः`: harmonic pendulum/spring Doppler-modulated resonance via `ph_osc_vel_q4`)*.
  - `wa_samavaya_sample_i16(i, n_samples, hz, h0_q4, g_q4, pitch_hz)` *(Mode 8 `समवायः`: combined impact + pendulum resonance + gentle breeze soundscape)*.
  - `wa_world_sample_i16(mode_id, i, n_samples, hz, p0, p1, p2, p3)` *(unified dispatcher across all 8 modes)*.
- **Pure-Honey RIFF/WAVE 16-bit PCM Exporters & SHA-256 Digests (`44 + 2 * n_samples` bytes, `Deva == IAST`):** `wa_pour_holding(...)`, `wa_pour_wav(...)`, `wa_pour_wav_sha256(...)`, `wa_mode_holding(...)`, `wa_mode_wav(...)`, `wa_mode_wav_sha256(...)`, `wa_impact_holding(n_samples, hz, h0_q4, g_q4, pitch_hz)`, `wa_impact_wav(n_samples, hz, h0_q4, g_q4, pitch_hz)`, `wa_world_holding(mode_w, n_samples, hz, p0, p1, p2, p3)`, `wa_world_wav(mode_w, n_samples, hz, p0, p1, p2, p3)`, `wa_world_wav_sha256(mode_w, n_samples, hz, p0, p1, p2, p3)`.

---

## 6. 22 Verified Sanskrit Examples (`examples/01..22`)

All 22 examples pass `./honeyspeak_gate.sh <file> --assert-pass` (`ADMITTED`, order-invariant):

| Example | Layers | Demonstrates |
|---|---|---|
| `examples/01_grammar_vkvak.hny` | 1–3 | `vkvak`, `jn`, `paricaya_any` (Deva == IAST) |
| `examples/02_panini_sutras.hny` | 3 | `vkr`, `vstep`, `vklw` (6.1.77 *iko yaṇ aci*, 6.1.87 *ād guṇaḥ*) |
| `examples/03_scene_film_2d.hny` | 4–5b | `scene_seq`, `scene_seq_check`, `film_state` (2-shot *ktvā* gerund) |
| `examples/04_tour_world_3d.hny` | 4–5c | `tu_all`, `tour3d_world`, `tour3d_state` (3D existential camera tour) |
| `examples/05_native_quasicrystal.hny` | 6a/6d | `nf_blk_rank`, `nf_blk_rotations`, `nc_scene_standing` |
| `examples/06_honeyapi_ganita.hny` | 7a–7b | `ag_ganita_holds_all`, `ao_family`, `ao_law1_perm_decided` |
| `examples/07_hx_pratyasa_csg.hny` | 8a/8d | `ht_dispatch_scalar`, `ht_expect_deva`, `hs_shape_id` (`गोलः`/`तरङ्गः`) |
| `examples/08_honeymem_ntt_curve_topk.hny` | 9a–9c | `mg_lay`, `mg_dispatch`, `mc_dispatch`, `mr_sthana_topk` |
| `examples/09_honeysound_meter_circuits.hny` | 10a–10d | `sd_anustubh_ok`, `ph_add420`, `bp_csv_audit3` |
| `examples/10_honeymind_search_tower.hny` | 11a–11b | `ip_sanskrit_find`, `ic_skt_next_sound`, `ic_dispatch` |
| `examples/11_honeymind_epistemic_induce.hny` | 11c–11e | `ie_dispatch`, `ir_query`, `im_order_audit` |
| `examples/12_honeymind_samipe_stem.hny` | 11f | `in_query_num`, `in_skt_stem`, `in_phon_near` (`समीपे`/`बन्धुत्वम्`) |
| `examples/13_world_physics_pbr.hny` | 12a–12b | `wp_body_sanskrit`, `wp_bodies_meet_time`, `pm_mat_check`, `pm_sentence_mat`, `pm_render_world_sha256` |
| `examples/14_world_scene_graph.hny` | 12c | `sg_prim_sanskrit`, `sg_add_inst_sanskrit`, `sg_add_op_sanskrit`, `sg_set_mat`, `sg_render_fast_sha256` |
| `examples/15_world_camera.hny` | 12d | `cm_lens_preset`, `cm_apply_cmd`, `cm_dolly_zoom`, `cm_orbit_cam`, `cm_aabb_visible`, `cm_render_world_sha256` |
| `examples/16_world_export.hny` | 12e | `we_export_check`, `we_export_sha256` (`जालचित्रम्` WGSL / `तेजःसूत्रम्` GLSL / `विश्वलेखः` OpenUSD, Deva == IAST) |
| `examples/17_world_esfr.hny` | 12f | `ef_cfg`, `ef_check`, `ef_eval_tower`, `ef_eval_tower_4d`, `ef_term_id` (`कालस्थैर्यम्`), `ef_emit_esfr_sha256` |
| `examples/18_vessel_living_rainbow.hny` | 12a–12e | *The Vessel of the Living Rainbow* (`जीवेंद्रधनुषः कलशः`): Law-L1 materials/camera/DAG + 32K lunar 96-byte WGSL |
| `examples/19_realistic_water_pour.hny` | 12a–12f | *Sunlit Stoneware Pitcher Pouring Water* (`शुद्धजलधारा घटः`): 10s fill-to-overflow Snell glass/water 96B WGSL + 128B 4D-ESFR |
| `examples/20_declarative_water_pour.hny` | 12e–12g | 38-line zero-WGSL declarative 7-node water pour (`we_node_skt`, `we_compile_world_wgsl`, `ef_compile_world_esfr`) |
| `examples/21_sanskrit_world_symphony.hny` | 12a–12h | Natural-language Sanskrit 5-node non-water world (`we_sentences_world`, `cm_studio_cam`, WGSL/4D-ESFR/GLSL/OpenUSD + `आघातः` impact WAV) |
| `examples/22_alien_world_vista.hny` | 12a–12e | *World Beyond the Horizon* (`अन्यलोकस्य महादर्शनम्`): 21mm ultra-wide alien world (spiraling mineral peaks, arches, temples, celestial bodies, volumetric clouds, ecosystem; 16K 4× AA in 8.0 MiB VRAM) |

---

## 7. Native GPU Production Binary (`hny_gpu`) & Shared WGSL Contracts

Invoked seamlessly through `./honeyspeak.sh` (or directly via `~/bin/hny_gpu`), the native Honey V1 Vulkan/wgpu binary provides four bounded-VRAM subcommands:

| Subcommand | Contract & Memory Budget | Key Capabilities |
|---|---|---|
| `hny_gpu render` | 96-byte `Uniforms` · **`8.0 MiB` GPU VRAM** (`1024×1024` tiles) | Streams lossless PNG via built-in `libz` up to **32K / 64K** (`--16k`, `--32k`, `--aa N`), auto-parses `DEFAULT_EYE`/`DEFAULT_TARGET`/`DEFAULT_SENSOR`/`DEFAULT_OPTICS`, and slices simultaneous 1:1 native-pixel `--crop x,y,w,h:out.png` macro crops in the same pass |
| `hny_gpu video` | 96-byte `Uniforms` + `proj_kind == 16u` 4D Temporal-ESFR fast path · **`8.0 MiB` GPU VRAM** | Pipes tiles directly into `ffmpeg` (`sliced-threads=1:rc-lookahead=0`, `-tune fastdecode -bf 0 -g <fps>`), optional `--audio WAV` / `--with-pour-audio` AAC muxing, and automatic `ffprobe` smooth-playback regression gate |
| `hny_gpu validate` | 128-byte `EsfrUniforms` 3-pass indirect · **`<= 24 MiB` GPU VRAM** | Validates `esfr_seed` / `esfr_refine` / `esfr_prep_indirect`, verifies `0` overflow walls, checks 4D temporal cell reuse across `t0 -> t1`, and optionally saves preview PNG |
| `hny_gpu play` | 96-byte dense or 128-byte 4D-ESFR · **`<= 32 MiB` GPU VRAM** | Live native X11/Vulkan windowed interactive player with mouse orbit/zoom, Space pause, `R` reset, `T` temporal toggle, `H` heatmap, and headless `--smoke-frames N` CI check |

See [viewer/README.md](file:///home/kingchipo/AGDEV/honeyspeak/viewer/README.md) for byte-level layouts of the shared **96-byte `Uniforms`** and **128-byte `EsfrUniforms`** WGSL structs.


---

## 8. Library #46 — Native Compiler Bridge (`src/unified/native_compiler.hny`, `nk_` / `NK_`, `v1.7.0`)

Zero `until()` loops (`Nothing stepped.`), `0` symbol collisions across all 46 HoneySpeak + 13 HoneySpeakC + HoneySwarm unified libraries.

| Symbol | Signature / Value | Purpose |
|---|---|---|
| `NK_VERSION`, `NK_LIBS_CNT` | `"v1.7.0"`, `46` | Library version and unified manifest count |
| `nk_kw_id(w)` | `w -> 1..10` (`0` unknown) | Bilingual `Deva == IAST` keyword classifier (`कार्यम्`, `पृच्छ`, `यदि`, `अन्यथा`, `लङ्घनम्`, `धारणम्`, `संकलय`, `शिला`, `कणकूटः`, `परिपथजालम्`) |
| `nk_kw_deva/iast/en(id)`, `nk_kw_parity_all` | `1..10 -> text`, `1` | Canonical keyword accessors & `nsa_sounds` script-invariance verifier |
| `nk_target_id(w)`, `nk_target_cli(id)`, `nk_target_parity_all` | `w -> 1..8 -> cli`, `1` | Bilingual Sanskrit + English target router (`शिला`→`elf-x86`, `कणकूटः`→`spirv`, `परिपथजालम्`→`netlist`, `लङ्घनम्`→`jump`, `वृक्षशोधनम्`→`treeshake`, `साक्ष्यसंकलकः`→`compile-witness`, `शिलावेगः`→`scout-silicon`, `क्षेत्रगणितम्`→`model-physics`) |
| `nk_clock_fp(t)`, `nk_clock_eq(a, b)` | `[t mod P1, t mod P2]`, `0/1` | $O(1)$ prime-clock text fingerprinting (`HE-NLM-02`, zero byte walk) |
| `nk_ir(...)`, `nk_ir_stencil(...)`, `nk_ir_affine(...)`, `nk_ir_gate(...)`, `nk_ir_valid(ir)`, `nk_ir_directive(ir)` | 10-field IR -> `C7` directive text | Canonical HoneySpeakC C1 IR constructor, validator & C7 directive emitter |
| `nk_if_expr(c, t, e)`, `nk_fn_def(n, p, b)`, `nk_ask_stmt(e)`, `nk_stmt_emit(stmt)`, `nk_prog_emit4(...)`, `nk_prog_emit6(...)`, `nk_prog_valid_stmt(stmt)` | Bilingual statements -> Law-L1 `.hny` | Emits byte-for-byte identical `.hny` from Devanagari or IAST declarations (`Deva == IAST` SHA-256 parity) |
| `nk_compile_manifest` | JSON string | Self-describing v1.7.0 native compiler bridge summary |
