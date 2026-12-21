# Round 38 Pre-Run Predictions: Path 1 Multi-Target GPU & Industry Scene Exporter (`Lib #43`: WGSL / GLSL / Pixar USDA) + Interactive Tiled 8K/16K WebGPU Viewer

Date: 2026-12-21
Workspace: `/home/kingchipo/AGDEV/honeyspeak/`
Host Runtime: Stock Honey Lang 2 (`~/bin/hny 1.0.0`) — **ZERO Python** inside HoneySpeak core/skills.

## 1. Deliverables
1. **Library #43 — `src/unified/world_export.hny` (prefix `we_` / `WE_`, Layer 12e):**
   - Pure Honey library (zero top-level `ask`/`flow`/`state`/`crystal`/`number`/`know`/`plant`/`file`; zero symbol collisions with `#1`–`#42`).
   - Compiles HoneySpeak World IR (`world_scene_graph` #41 + `world_pbr` #40 + `world_camera` #42 + `world_physics` #39) directly in pure Honey V1 into 3 GPU / industry formats:
     - **WGSL (`we_emit_wgsl`)**: standalone `@compute @workgroup_size(16, 16)` WebGPU shader supporting tiled 4K/8K/16K dispatch (`tile_x, tile_y, tile_w, tile_h`), exact SDF-CSG scene evaluation, PBR microfacet BRDF, multi-light + cast shadows + 1-bounce Fresnel reflections, all 5 cinema camera projections + Brown-Conrady distortion + ACES filmic tone mapping + deterministic thin-lens DoF, and $O(1)$ clock-folded movers.
     - **GLSL 450 (`we_emit_glsl`)**: valid `#version 450` Vulkan/OpenGL compute shader matching the exact same scene, PBR, and camera semantics.
     - **Pixar USDA (`we_emit_usda`)**: valid `#usda 1.0` scene exporting `UsdGeom*` primitives & transforms, `UsdShadeMaterial` / `UsdPreviewSurface` PBR fields (`diffuseColor`, `roughness`, `metallic`, `ior`, `emissiveColor`, `opacity`), `UsdLuxDistantLight`/`UsdLuxSphereLight`, and `UsdGeomCamera` physical lens optics (`focalLength`, `horizontalAperture`, `verticalAperture`, `fStop`, `focusDistance`, `clippingRange`).
   - **Law-L1 Pre-Export Gate (`we_export_check(G, cam)`):** returns `"decided"` only when both `sg_check(G) == "decided"` and `cm_check(cam) == "decided"`, otherwise returns `"a wall: ..."`.
   - **Bilingual Sanskrit Export Dispatch (`Deva == IAST` via `nsa_sounds`):** `जालचित्रम्`/`jālacitram` (WGSL), `तेजःसूत्रम्`/`tejaḥsūtram` (GLSL), `विश्वलेखः`/`viśvalekhaḥ` (USDA).
2. **Interactive Tiled 8K/16K WebGPU Viewer (`viewer/index.html` + `viewer/README.md`):**
   - Zero-dependency interactive viewport consuming HoneySpeak-emitted WGSL (with WebGL2 fallback), real-time camera/lens/projection/DoF/time controls, and memory-bounded tiled capture up to 8K (`7680×4320`) / 16K (`15360×8640`) using `< 16 MiB` GPU buffer memory per tile.
3. **CLI & Verification Integration:**
   - `./honeyspeak.sh export wgsl|glsl|usda <out>` subcommand, `fuzz/r38_world_export.hny`, `examples/16_world_export.hny`.

## 2. Falsifiable Predictions (committed BEFORE writing any Round 38 code)
- **P38.1 (Law-L1 Export Gate & Bilingual Dispatch):**
  - `we_export_check` returns `"decided"` on valid `(G, cam)` and `"a wall: ..."` when `G` is empty/invalid OR `cam` has a wall (degenerate eye==target / zero focal_mm).
  - `we_format_id` maps Devanagari and IAST identically for all 3 target formats (`जालचित्रम् == jālacitram`, `तेजःसूत्रम् == tejaḥsūtram`, `विश्वलेखः == viśvalekhaḥ`).
- **P38.2 (Structural Validity & Script-Invariance Across All 3 Export Targets):**
  - `we_emit_wgsl`, `we_emit_glsl`, and `we_emit_usda` emit non-empty, syntactically structured shaders/scenes containing the exact compiled primitives, PBR material parameters, lights, and camera intrinsics.
  - Exporting from Devanagari vs IAST scene-graph & camera inputs yields **byte-for-byte identical SHA-256 digests** across ALL 3 formats (WGSL, GLSL, USDA).
  - Mutating a node's material (`sg_set_mat`) or camera focal length (`cm_zoom`) changes all 3 exported SHA-256 digests (planted faults caught).
- **P38.3 (Real GPU Shader Compilation Validation on RTX 3050 Ti):**
  - The actual WGSL shader emitted by HoneySpeak (`we_emit_wgsl`) compiles cleanly with zero errors through `wgpu`/Naga on the local NVIDIA GeForce RTX 3050 Ti Vulkan backend!
- **P38.4 (Full Stack Integrity & Gate):**
  - `DUPLICATE_SYMBOLS_43=0`, `FORBIDDEN_TOPLEVEL_11_43=0`, `PY_FILES_CORE_AND_SKILLS=0`, `./honeyspeak_gate.sh` returns **`ADMITTED`** (`--orders 12 --assert-pass`) on `fuzz/r38_world_export.hny` and `examples/16_world_export.hny`.
