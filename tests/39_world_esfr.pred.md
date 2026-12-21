# Round 39 Pre-Run Predictions: Epistemic Stage-Front Resolution (ESFR) — Lib #44 + Path 1 Indirect GPU ESFR + Path 2 Native Honey Lang2 Sparse-Front Engine

Date: 2026-12-21
Workspace: `/home/kingchipo/AGDEV/honeyspeak/` & `/home/kingchipo/HoneyDev/Honey Lang2/`
Host Runtime: Stock Honey Lang 2 (`~/bin/hny 1.0.0`) + GPU-enabled `hny` (RTX 3050 Ti, Vulkan 1.4) — **ZERO Python** in HoneySpeak core/skills.

## 1. Deliverables
1. **Track 1 — Library #44 `src/unified/world_esfr.hny` (prefix `ef_` / `EF_`, Layer 12f):**
   - Pure Honey library (`0` collisions with `#1`–`#43`, `0` forbidden top-level statements).
   - Exact integer **cone-SDF `decided` pruner** (`ef_cone_decided`), **4-corner surface/shadow/normal/RGB standing judge** (`ef_cell_standing`), **thin-lens CoC stage capper** (`ef_coc_stage_cap` wired to Lib #42 `cm_coc_radius`), **foveated gaze-cone stage capper** (`ef_fovea_stage_cap`), **8-fold quasicrystal aperiodic front sub-sampler** (`ef_qc_offset_x`/`y` via `g_place8`/`g_depth8`), **sparse dyadic stage-tower evaluator** (`ef_eval_tower`) with exact pruning telemetry + reconstructible P6 PPM (`ef_render_ppm`/`ef_render_sha256`), Law-L1 validator (`ef_check`), bilingual Sanskrit dispatch (`स्तरावधिः`, `अग्रसीमा`, `दृष्टिकेन्द्रम्`, `कणजालम्`, `संकोचः`), AND pure-Honey 3-pass indirect GPU ESFR WGSL emitter (`ef_emit_esfr_wgsl`).
   - Verification suite `fuzz/r39_world_esfr.hny` & example `examples/17_world_esfr.hny`.
2. **Track 2 — Path 1 Unified ESFR Studio inside `viewer/index.html` + `viewer/README.md`:**
   - First-class **ESFR Stage-Front Mode** alongside Uniform Tiled 4K/8K/16K mode inside `viewer/index.html`, executing `esfr_seed` → `esfr_prep_indirect` → `esfr_refine` via **`dispatchWorkgroupsIndirect`** (zero CPU stalls between stages!) within **`<= 32 MiB`** VRAM (`2 × 8 MiB` ping-pong worklists + viewport), with live **Epistemic Standing Heatmap**, live **Mouse Gaze Fovea**, **CoC Defocus-as-Stage-Cap**, and real-time HUD (`Effective Acuity`, `Rays Used %`, `Saved %`, `Peak VRAM`).
3. **Track 3 — Path 2 Native `Honey Lang2` Sparse-Front GPU Worklist Engine (`src/program/planes/gpu_esfr.rs` + `tests/gpu_esfr_test.rs`):**
   - Native Rust/wgpu `EsfrGpuRunner` built on `BufferPool` (`<= 32 MiB` VRAM cap) executing multi-stage indirect sparse compaction on the **RTX 3050 Ti** with **0 bit differences** vs CPU reference tower + live 4K/8K/16K pruning & defocus-as-speedup benchmarks.

## 2. Falsifiable Predictions (committed BEFORE writing any Round 39 code)
- **P39.1 (Pruning Efficiency & Exactness):**
  - Pure-Honey `ef_eval_tower` prunes **`>= 75%`** of virtual cells on a multi-body PBR scene (and GPU ESFR at 16K effective acuity prunes **`>= 88%`** of rays vs uniform 16K raster) while maintaining exact sky/interior agreement and **`>= 36 dB`** PSNR on GPU against uniform reference.
- **P39.2 (Defocus-as-Speedup Inversion):**
  - Enabling shallow thin-lens Depth-of-Field (`f/1.4`) strictly **reduces** evaluated cells & GPU worklist size compared to pinhole (`f/∞`) in BOTH pure-Honey `ef_eval_tower` and native GPU `gpu_esfr_test` (proving defocus becomes a stage cap rather than a multi-tap slowdown).
- **P39.3 (Quasicrystal Aperiodic Front Sampling & Script Invariance):**
  - `ef_qc_offset_x`/`y` produces distinct, non-periodic sub-pixel offsets from `g_place8`/`g_depth8` (zero RNG, `--orders 12` invariant) and lowers diagonal edge aliasing error vs single-center Cartesian sampling.
  - All Sanskrit ESFR terms (`स्तरावधिः`, `अग्रसीमा`, `दृष्टिकेन्द्रम्`, `कणजालम्`, `संकोचः`) and rendered ESFR PPM / emitted ESFR WGSL produce **bit-for-bit identical SHA-256 digests** for Devanagari vs IAST (`HE-1`/`HE-HGA-04`).
  - `ef_check` returns `"decided"` on valid ESFR configs and `"a wall: ..."` on 3 planted faults (`max_stage > 12`, invalid root grid `<= 0`, degenerate camera or empty scene graph).
- **P39.4 (Live RTX 3050 Ti GPU Validation, `<= 32 MiB` VRAM Cap & Full Stack Integrity):**
  - HoneySpeak-emitted `ef_emit_esfr_wgsl` compiles with zero Naga/Vulkan errors and executes all 3 indirect passes (`esfr_seed` / `esfr_prep_indirect` / `esfr_refine`) on the **RTX 3050 Ti** within **`<= 32 MiB`** VRAM.
  - Path 2 `gpu_esfr_test` proves **0 bit differences** between GPU indirect sparse stage tower and CPU reference tower on the RTX 3050 Ti.
  - `DUPLICATE_SYMBOLS_44=0`, `FORBIDDEN_TOPLEVEL_11_44=0`, `PY_FILES_CORE_AND_SKILLS=0`, `./honeyspeak_gate.sh` returns **`ADMITTED`** (`--orders 12 --assert-pass`) on `fuzz/r39_world_esfr.hny` and `examples/17_world_esfr.hny`.
