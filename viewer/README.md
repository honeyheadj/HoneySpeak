# HoneySpeak WebGPU Studio (`viewer/`)

Zero-dependency, bounded-VRAM **Unified WebGPU Viewport** for HoneySpeak World Engine & Epistemic Stage-Front Resolution (ESFR) shaders — supporting **both**:

1. **Uniform Raster Mode (Tiled 4K / 8K / 16K / 32K Capture)** — exact 96-byte `Uniforms` contract (`./honeyspeak.sh export wgsl` or `./honeyspeak.sh render`), strictly `<= 16 MiB` GPU VRAM (`8.0 MiB` via native `hny_gpu`).
2. **4D-ESFR Stage-Front Mode (Native HoneySpeak, up to 16K–64K Effective Acuity)** — exact 128-byte `EsfrUniforms` 3-pass indirect contract (`./honeyspeak.sh esfr` or `ef_compile_world_esfr`), strictly `<= 32 MiB` GPU VRAM (`<= 24 MiB` active at 1080p!) with **zero CPU readback between refinement stages** and 4D temporal reuse (`flags` bit 4 = `16`, `कालस्थैर्यम्`).

- **Single self-contained HTML5/ES-module app:** [index.html](index.html) — zero external dependencies, zero CDN imports, zero build step, zero Python.
- **Works out-of-the-box:** ships with embedded HoneySpeak PBR cinema shaders for **both** Uniform Raster and ESFR Stage-Front on the **exact same camera & scene**, so you can toggle live between modes and immediately see ray savings, CoC stage-capping, gaze fovea, and bounded VRAM.
- **Automatic `.wgsl` Contract Detection:** dropping, loading, or compiling any `.wgsl` file inspects its entry points automatically:
  - Contains `fn esfr_seed` → switches to **ESFR Stage-Front** mode and compiles all 3 entry points (`esfr_seed`, `esfr_refine`, `esfr_prep_indirect`).
  - Contains `fn main` → switches to **Uniform Raster** mode and compiles `main`.

---

## Quick Start

1. **Launch directly via HoneySpeak Studio** (auto-emits `.wgsl` from any `.hny` world and serves `viewer/index.html` on `localhost`):
   ```bash
   ./honeyspeak.sh studio examples/20_declarative_water_pour.hny
   ```
   Or export standalone `.wgsl` files manually:
   ```bash
   # Uniform Raster (96-byte contract):
   ./honeyspeak.sh export wgsl /tmp/world.wgsl

   # 4D-ESFR Stage-Front (128-byte 3-pass indirect contract):
   ./honeyspeak.sh esfr /tmp/world_esfr.wgsl
   ```
   *(For headless 16K/32K stills, 4D-ESFR MP4 videos, or a native X11/Vulkan live window without a browser, use `./honeyspeak.sh render`, `video`, `validate-esfr`, or `play` backed by `~/bin/hny_gpu`.)*
2. **Or open the viewer manually** from any local static HTTP server (so WebGPU runs in a secure `localhost` context):
   ```bash
   npx serve /home/kingchipo/AGDEV/honeyspeak/viewer
   ```
   Open the printed `http://localhost:...` URL in Chrome/Edge 113+ or any WebGPU-enabled browser.
3. **Toggle Engine Mode or Drop `.wgsl`:**
   - Use the **Render Engine Mode** switcher at the top of the sidebar to flip live between **Uniform Raster** and **ESFR Stage-Front** on the exact same camera pose & optics.
   - Drag-and-drop any `.wgsl` file onto the viewport (or use **Load .wgsl** / **WGSL Editor** with `Ctrl+Enter`) — Uniform vs ESFR mode is detected automatically.

---

## Interactive Controls

| Input | Action |
|---|---|
| **Left-Drag** | Orbit camera (yaw / pitch around `target`) |
| **Shift + Drag** / **Middle-Drag** | Pan `eye` and `target` |
| **Mouse Wheel** | Dolly in / out along view axis |
| **W / A / S / D / Q / E** | Fly forward, left, back, right, down, up (`Shift` = 2.5× speed) |
| **Mouse Hover (ESFR Fovea)** | Moves the live 16K–64K gaze cone reticle across the viewport |
| **Space** | Play / Pause $O(1)$ time (`time_f`) |
| **R** | Reset camera pose & optics |
| **Drop `.wgsl`** | Auto-detect Uniform vs ESFR & hot-reload immediately |

### ESFR Stage-Front Controls & Live Telemetry HUD
- **Stage Depth (`k_max = 4..10`, default `8`):**
  - `k=4` → `960×544` (960p) · `k=5` → `1920×1088` (1080p) · `k=6` → `3840×2176` (**4K**) · `k=7` → `7680×4352` (**8K**) · `k=8` → `15360×8704` (**16K**) · `k=9` → `30720×17408` (**32K**) · `k=10` → `61440×34816` (**64K / 2.14 GP!**)
- **Epistemic Standing Heatmap (`flags` bit 0):**
  - **Green** = `decided` coarse sky & smooth interiors (Cone-SDF early-out & 4-corner judge)
  - **Cyan** = `decided_temporal` (`flags` bit 4 = `16`, 4D Temporal-ESFR Lipschitz reused cells across static camera frames)
  - **Blue** = `decided` CoC-capped out-of-focus regions
  - **Gold / Red** = high-stage `a choice` escalated fronts (silhouettes, specular edges, fine floor inlays)
  - **Magenta** = hard queue overflow-walled cells (if ever triggered; splatted cleanly with zero holes)
- **CoC Defocus-as-Stage-Cap (`flags` bit 1):** open the Cinema Camera aperture to `f/1.4` and watch **Evaluated Cells DROP** as out-of-focus regions cap at coarse stages while the focal plane remains razor sharp!
- **Live Mouse Gaze Fovea (`flags` bit 2):** hover the mouse over the canvas to steer full 16K–64K acuity inside your gaze cone while peripheral cells cap cleanly.
- **8-Fold Quasicrystal Front AA (`flags` bit 3):** applies HoneySpeak's rational `70/99` (`≈ 1/√2`, `g_place8`) quasicrystal 8-tap pattern exclusively on terminal high-stage fronts.
- **Color Standing Threshold (`0.010..0.150`):** tunes the 4-corner epistemic standing judge sensitivity (`optics.w`).
- **Live ESFR HUD Telemetry:** displays `Effective Acuity`, `Evaluated Cells`, `Pruned % (Decided)` & ray-savings multiplier, `Decided Sky / Interior / CoC`, `Front Escalated`, `Overflow Walls`, and `Active ESFR VRAM MiB (<= 32 MiB)` via non-blocking async stats readback (`~8 Hz`).

### Cinema Camera Panel (Mirrors HoneySpeak Lib #42 — Shared Across Both Modes)
- **5 Optical Projections (`proj_kind`):** `0` Perspective (`यथादृष्टिः`), `1` Orthographic (`समदृष्टिः`), `2` 180° Fisheye (`मत्स्यनेत्रम्`), `3` 360°×180° VR (`सर्वदृष्टिः`), `4` 2.39:1 Anamorphic (`विस्तृतदृष्टिः`).
- **Optics & Post:** Focal length (`14–200 mm`), Aperture (`Pinhole` or `f/1.4–f/11`), Focus distance + Autofocus lock, Dutch Roll (`-180°..+180°`), Brown-Conrady `k1`, Exposure (`ev`), Vignette, and Uniform DoF taps (`1 / 4 / 8`).
- **$O(1)$ Time Scrubber:** Play/Pause, scrub, exact numeric entry, and one-click jumps (`t = 0, 12, 10³, 10⁶`).

---

## Bounded-VRAM Architecture (`<= 32 MiB` ESFR / `<= 16 MiB` Uniform)

### 1. ESFR 3-Pass Indirect Single-Submission Pipeline (`<= 24 MiB` Active VRAM)

All refinement stages `k = 0 .. max_stage` execute inside **one single GPU `CommandEncoder` submission** with **zero CPU readback between stages**:

1. **Dynamic-Offset Uniform Buffer (`4 KiB`):** stages `k = 0..max_stage` are packed upfront into `16 × 256 B` slots and uploaded in one `writeBuffer` call; each compute pass selects stage `k` via dynamic offset `[k * stride]`.
2. **Stage 0 (`esfr_seed`):** dispatches `ceil(60/8) × ceil(34/8)` root cells, writing unresolved `a choice` children into `queueA` and incrementing `indirectA.count`, followed by `esfr_prep_indirect` (`(1,1,1)`).
3. **Stages `k = 1..max_stage` (`esfr_refine` + `esfr_prep_indirect`):** ping-pongs `queueA <-> queueB` and `indirectA <-> indirectB` using `dispatchWorkgroupsIndirect`, with hard queue capping at `1,048,576` cells (`overflow_walled` splats cleanly with zero holes).

| ESFR GPU Buffer | Size | Usage |
|---|---:|---|
| `esfrQueueA` (`1,048,576 × 8 B`) | `8.00 MiB` | Ping-pong cell front queue A |
| `esfrQueueB` (`1,048,576 × 8 B`) | `8.00 MiB` | Ping-pong cell front queue B |
| `esfrIndirectA` + `esfrIndirectB` (`2 × 16 B`) | `32 B` | Indirect dispatch args (`INDIRECT \| STORAGE`) |
| `esfrUniformBuf` (`16 × 256 B`) | `4.00 KiB` | Dynamic-offset `EsfrUniforms` for `k=0..10` |
| `esfrStatsBuf` + `esfrStatsReadback` (`2 × 24 B`) | `48 B` | Atomic counters + non-blocking HUD telemetry |
| `livePixelBuf` (`480×270` .. `1920×1080`) | `0.49 .. 7.91 MiB` | Output viewport (`ABGR8`) |
| **Total Active ESFR GPU VRAM (even at 64K / `k=10`!)** | **`16.50 .. 23.92 MiB`** | **Strictly `<= 32 MiB` cap** |

### 2. Bounded-VRAM Uniform Tiled 4K / 8K / 16K Capture (`<= 16 MiB` VRAM)

In Uniform mode, ESFR buffers are freed and tiled capture allocates a single fixed `1024 × 1024` tile storage + staging pair (`8.00 MiB` total), streaming 1080p/4K/8K PNG or 16K (`15360 × 8640`, 135 tiles) 24-bit **P6 PPM** (with optional direct-to-disk streaming via `window.showSaveFilePicker`).

---

## Exact Shared WGSL Contracts

### ESFR 3-Pass Indirect Contract (128-Byte `EsfrUniforms`)

```wgsl
struct EsfrUniforms {
    virt_w: u32,        // offset   0..3   root_w << max_stage (60 << 8 = 15360 for 16K)
    virt_h: u32,        // offset   4..7   root_h << max_stage (34 << 8 = 8704 for 16K)
    root_w: u32,        // offset   8..11  60
    root_h: u32,        // offset  12..15  34
    out_w: u32,         // offset  16..19  viewport/output width
    out_h: u32,         // offset  20..23  viewport/output height
    stage: u32,         // offset  24..27  current refinement stage k (0..max_stage)
    max_stage: u32,     // offset  28..31  4..10 (default 8 = 16K effective acuity)
    max_queue: u32,     // offset  32..35  hard cap per queue (1048576 = 8 MiB/queue)
    flags: u32,         // offset  36..39  bit0: heatmap, bit1: CoC cap, bit2: fovea, bit3: QC 8-fold AA
    time_f: f32,        // offset  40..43  animation time (O(1) periodic)
    proj_kind: u32,     // offset  44..47  0=Persp, 1=Ortho, 2=Fisheye, 3=VR, 4=Anamorphic
    eye: vec4<f32>,     // offset  48..63  xyz = eye, w = roll_deg
    look_at: vec4<f32>, // offset  64..79  xyz = target, w = focal_mm
    sensor: vec4<f32>,  // offset  80..95  x = sensor_w_mm, y = sensor_h_mm, z = aperture_f10, w = focus_dist
    optics: vec4<f32>,  // offset  96..111 x = k1, y = ev, z = vignette, w = color_thresh
    fovea: vec4<f32>,   // offset 112..127 x = gaze_u (0..1), y = gaze_v (0..1), z = inner_rad, w = outer_rad
}; // Exact 128 bytes (32 x 4 bytes, 16-byte aligned, zero padding holes)

struct CellEntry { packed_xy: u32, stage_meta: u32 }; // 8 bytes
struct IndirectArgs { x: atomic<u32>, y: u32, z: u32, count: atomic<u32> }; // 16 bytes
struct EsfrStats {
    evaluated_cells: atomic<u32>,
    decided_sky: atomic<u32>,
    decided_interior: atomic<u32>,
    decided_coc: atomic<u32>,
    front_escalated: atomic<u32>,
    overflow_walled: atomic<u32>,
}; // 24 bytes

@group(0) @binding(0) var<uniform> u: EsfrUniforms;
@group(0) @binding(1) var<storage, read> queue_in: array<CellEntry>;
@group(0) @binding(2) var<storage, read_write> queue_out: array<CellEntry>;
@group(0) @binding(3) var<storage, read_write> indirect_out: IndirectArgs;
@group(0) @binding(4) var<storage, read_write> pixels: array<u32>;
@group(0) @binding(5) var<storage, read_write> stats: EsfrStats;
// Entry points: esfr_seed (@workgroup_size(8,8,1)), esfr_refine (@workgroup_size(256,1,1)), esfr_prep_indirect (@workgroup_size(1,1,1))
```

### Uniform Raster Contract (96-Byte `Uniforms`)

```wgsl
struct Uniforms {
    res_x: u32,           // offset  0..3   Full image width
    res_y: u32,           // offset  4..7   Full image height
    tile_x: u32,          // offset  8..11  Current tile X origin in full image
    tile_y: u32,          // offset 12..15  Current tile Y origin in full image
    tile_w: u32,          // offset 16..19  Current tile width  (<= 1024 in capture)
    tile_h: u32,          // offset 20..23  Current tile height (<= 1024 in capture)
    time_f: f32,          // offset 24..27  Animation time (O(1) periodic)
    proj_kind: u32,       // offset 28..31  0=Persp, 1=Ortho, 2=Fisheye, 3=VR, 4=Anamorphic
    eye: vec4<f32>,       // offset 32..47  xyz = eye, w = roll_deg
    look_at: vec4<f32>,   // offset 48..63  xyz = target, w = focal_mm
    sensor: vec4<f32>,    // offset 64..79  x = sensor_w_mm, y = sensor_h_mm, z = aperture_f10, w = focus_dist
    optics: vec4<f32>,    // offset 80..95  x = k1, y = ev, z = vignette, w = dof_samples
}; // Exact 96 bytes (24 x 4 bytes, 16-byte aligned, zero padding holes)

@group(0) @binding(0) var<uniform> u: Uniforms;
@group(0) @binding(1) var<storage, read_write> pixels: array<u32>;
// @compute @workgroup_size(16, 16, 1) fn main(@builtin(global_invocation_id) gid: vec3<u32>)
```

The live **Uniforms / EsfrUniforms Snapshot** panel in the sidebar displays both live JSON and raw 96-byte / 128-byte hexadecimal word dumps for instant contract verification.
