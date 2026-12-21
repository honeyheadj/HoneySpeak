# Round 42 Pre-Run Prediction Sheet — Phase 1: Sanskrit Layer 12 Ergonomics, Unified Multi-Backend N-Node Compiler, General Coupled Physics & World Audio

- **Date:** 2026-12-21
- **Status:** Pre-run immutable prediction sheet (hashed via `sha256sum` BEFORE implementing or running Round 42 code).
- **Target Libraries:**
  - `#39` `src/unified/world_physics.hny` (Part 6: rigid-body drop/bounce, harmonic oscillator, Archimedes buoyancy)
  - `#42` `src/unified/world_camera.hny` (ergonomic 3-arg `cm_look` and bilingual `cm_studio_cam`)
  - `#43` `src/unified/world_export.hny` (Part G: typed node builders, `we_world_from_list`, Sanskrit sentence-to-world compiler `we_clause_node`/`we_sentences_world`, N-node GLSL 450 `we_compile_world_glsl`, N-node OpenUSD `we_compile_world_usda`, and bilingual `we_compile_world_word`)
  - `#45` `src/unified/world_audio.hny` (Part 5: 4 new general acoustic modes `5..8` — `āghātaḥ`, `pavananādaḥ`, `dolananādaḥ`, `samavāyaḥ` — plus `wa_impact_wav` and unified `wa_world_wav`)

## Predictions (Falsifiable Before Running)

1. **Zero Regressions & Zero Collisions Across All 45 Libraries:**
   - `DUPLICATE_SYMBOLS_45 == 0`, `FORBIDDEN_TOPLEVEL_11_45 == 0`, `PY_FILES_CORE_AND_SKILLS == 0`.
   - All existing suites (`R30`, `R31`, `R35`..`R41`) and Examples `18`..`20` remain `PASS` / `ADMITTED` with identical SHA-256 outputs.

2. **General Coupled Physics (`world_physics.hny` Part 6):**
   - `ph_impact_time_q4(128, 160)` (8 m drop under 10 m/s²): $\sqrt{2 \cdot 8 / 10} = \sqrt{1.6} \approx 1.265\text{ s} \Rightarrow 20\text{ Q4}$.
   - `ph_impact_vel_q4(128, 160)`: $\sqrt{2 \cdot 160 \cdot 128} = \sqrt{40960} = 202\text{ Q4}$ (~12.6 m/s).
   - `ph_bounce_height_q4(0, 128, 160, 192) == 128`, drops to `0` at `t = 20`, rebounds strictly above `0` at `t = 30`, and settles to `0` at `t = 80`.
   - `ph_osc_pos_q4` has zero-mean symmetry (`ph_osc_pos_q4(0, 64, 64, 0) == 0`, `ph_osc_pos_q4(16, 64, 64, 0) == -64` or `+64` with `|pos| == 64` at quarter-period) and `ph_osc_vel_q4` is in quadrature (`ph_osc_pos_q4(0) == 0` while `|ph_osc_vel_q4(0)| == 64`).
   - `ph_buoyancy_submerge_q4(500, 1000, 128) == 64` (half-submerged wood in water) and `ph_buoyancy_submerge_q4(2000, 1000, 128) == 128` (sinking stone clamped at full height).

3. **Ergonomic Camera & Typed/Sanskrit World Builders (`world_camera.hny`, `world_export.hny`):**
   - `cm_check(cm_look([0, 18, 0 - 80], [0, 10, 0], 50)) == "decided"`.
   - `cm_studio_cam("यथादृष्टिः", [0, 18, 0 - 80], [0, 10, 0])` equals `cm_studio_cam("yathādṛṣṭiḥ", [0, 18, 0 - 80], [0, 10, 0])` element-for-element (`mr_list_eq == 1`).
   - `we_world_len(we_world_from_list([we_floor("काष्ठपीठम्", 0), we_sphere("सुवर्णेन", 0, 10, 0, 6), we_torus("काचः", 12, 8, 0, 5, 2), we_box("शिलया", 0 - 12, 4, 0, 4, 4, 4), we_cone("ताम्रेण", 0, 4, 14, 4, 9)])) == 5` (> 4-primitive legacy cap) and `we_world_check == "decided"`.
   - Natural Sanskrit sentence compiler `we_sentences_world` maps Devanagari sentences and IAST sentences (`HE-1`) to **bit-for-bit identical** WGSL, GLSL 450, OpenUSD `#usda 1.0`, and 4D-ESFR WGSL SHA-256 digests.

4. **Unified N-Node Multi-Backend Compilation (WGSL, 4D-ESFR, GLSL 450, OpenUSD):**
   - For a 5-node non-water world:
     - `we_compile_world_wgsl` (`जालचित्रम्`/`jālacitram`) emits valid WGSL (`length > 10000`).
     - `ef_compile_world_esfr` emits valid 3-pass 4D-ESFR WGSL (`length > 14000`) that passes `hny_gpu validate --w 640 --h 360 --stages 3` with exit code `0`.
     - `we_compile_world_glsl` (`तेजःसूत्रम्`/`tejaḥsūtram`) emits `#version 450` GLSL containing all 5 nodes (`d_0`..`d_4`, `length > 5000`).
     - `we_compile_world_usda` (`विश्वलेखः`/`viśvalekhaḥ`) emits `#usda 1.0` OpenUSD containing all 5 node prims (`Node_0`..`Node_4`, `length > 1200`).

5. **General Multimodal World Audio (`world_audio.hny` Part 5):**
   - Bilingual dispatch (`Deva == IAST`) for all 8 modes (`1..8`), including `5: आघातः/āghātaḥ`, `6: पवननादः/pavananādaḥ`, `7: दोलननादः/dolananādaḥ`, `8: समवायः/samavāyaḥ`.
   - `wa_world_wav("आघातः", 800, 8000, 128, 160, 440, 1)` produces an exact `1644`-byte (`44 + 2*800`) RIFF/WAVE file, bit-for-bit identical (`SHA-256`) to `wa_world_wav("āghātaḥ", ...)`.
   - `wa_impact_sample_i16` is `0` before the physics impact tick (`t < t_imp`) and non-zero immediately after impact (`t >= t_imp`).

6. **Example 21 & Law-L1 Gate:**
   - `examples/21_sanskrit_world_symphony.hny` passes `./honeyspeak_gate.sh examples/21_sanskrit_world_symphony.hny --orders 12 --assert-pass` (`ADMITTED`, 0 walls, 0 choices) and `fuzz/r42_general_world_ergonomics.hny` evaluates `R42_ALL_PASS == 1` with `--orders 12` invariance.
