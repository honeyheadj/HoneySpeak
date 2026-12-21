# Round 37 Pre-Run Predictions: Beyond-Standard Physical Cinema & Interactive Camera Engine (`Lib #42`)

Date: 2026-12-21
Workspace: `/home/kingchipo/AGDEV/honeyspeak/` (all `/home/kingchipo/HoneyDev/` files strictly read-only, zero writes)
Host Runtime: Stock Honey Lang 2 (`~/bin/hny 1.0.0`) + pure bash + Markdown ONLY — **ZERO Python**, **ZERO edits** to existing Libraries `#1`–`#41`.

## 1. Deliverables
1. **Library #42 — `src/unified/world_camera.hny` (prefix `cm_` / `CM_`, Layer 12d):**
   - Pure Honey library (zero top-level `ask`/`flow`/`state`/`crystal`/`number`/`know`/`plant`/`file`; zero symbol collisions with `#1`–`#41`).
   - **Full Physical Cinema Camera Descriptor (`cm_cam`, 24-element exact integer optical rig):** 6-DOF pose (`eye`, `target`, exact 360-clock `roll_deg`), physical `focal_mm`, `sensor_w_mm × sensor_h_mm`, `aperture_f10`, `focus_dist`, `near_clip`/`far_clip`, 5 optical projection modes (`0`=rectilinear perspective, `1`=orthographic, `2`=180° equidistant fisheye, `3`=360°×180° equirectangular panorama, `4`=2.39:1 anamorphic cinema), Brown-Conrady radial distortion `k1_q8`, physical cinema shutter angle `shutter_deg`, exposure `ev_q8`, and lateral chromatic aberration `chroma_q8`.
   - **Thin-Lens Optics, Filmic Finishing & Frustum Math:** exact Circle-of-Confusion (`cm_coc_radius`), deterministic golden-angle/8-fold aperture DoF sampling (zero RNG, `--orders 12` invariant), ACES-inspired filmic tone mapping (`cm_tonemap_rgb`), optical vignetting, world-to-screen projection (`cm_project_point`), and exact 6-plane AABB frustum visibility culling (`cm_aabb_visible`).
   - **$O(1)$ Drift-Free Choreography & Interactive Control Algebra:** exact 360-clock turntable orbit (`cm_orbit_cam` at `t = 10^12`), Vertigo dolly-zoom invariant (`cm_dolly_zoom`), Catmull-Rom / cubic Hermite crane spline (`cm_spline_cam`), live autofocus tracking of moving `wp_body` objects (`cm_autofocus_body`), and pure functional interactive controls (`cm_move_forward`, `cm_strafe`, `cm_elevate`, `cm_yaw`, `cm_pitch`, `cm_roll`, `cm_zoom`, `cm_rack_focus`, `cm_apply_cmd`).
   - **Law-L1 Optical Validator (`cm_check`):** returns `"decided"` on valid rigs and `"a wall: ..."` on degenerate pose (`eye == target`), non-positive focal/sensor, invalid clip planes (`near <= 0` or `far <= near`), or invalid projection/shutter.
   - **Bilingual Sanskrit Cinema Dispatcher (`Deva == IAST` via `nsa_sounds`):** projection modes (`यथादृष्टिः`, `समदृष्टिः`, `मत्स्यनेत्रम्`, `सर्वदृष्टिः`, `विस्तृतदृष्टिः`), 11 interactive commands (`अग्रे`, `पृष्ठे`, `वामे`, `दक्षिणे`, `ऊर्ध्वम्`, `अधः`, `आवर्तः`, `नतिः`, `घूर्णनम्`, `सङ्कोचः`, `दृष्टिबन्धः`), and 6 physical lens presets (`विस्तारः`, `मध्यमः`, `दूरदर्शी`, `चित्रपटः`, `गोलनेत्रम्`, `विश्वचक्षुः`).
   - **Pure-Scalar `after 1` Multi-Projection + DoF + Filmic Renderer:** `cm_render_world_ppm`, `cm_render_world_sha256`, and deterministic multi-tap Depth-of-Field / motion-blur `cm_render_dof_ppm` over `240×180` (`129,615`-byte P6 PPM).

## 2. Falsifiable Predictions (committed BEFORE writing any Round 37 code)
- **P37.1 (Optical Rig, Law-L1 Validation & Frustum Culling):**
  - `cm_check` returns `"decided"` on all 6 lens presets and `"a wall: ..."` on 4 planted optical faults (zero focal length, `far <= near`, degenerate `eye == target`, out-of-range projection mode).
  - `cm_project_point` maps the camera's `target` strictly to screen center `(120, 90)` across focal lengths, and `cm_aabb_visible` returns `1` for an in-frustum box and `0` for a box behind the camera or past `far_clip`.
- **P37.2 (Physical Thin-Lens Optics, Dolly-Zoom Invariant & O(1) Choreography):**
  - `cm_coc_radius` is `0` strictly on the focus plane (`dist == focus_dist`), grows monotonically with defocus distance, and shrinks when stopping down aperture (`f/1.4` → `f/8.0`).
  - `cm_dolly_zoom` scales `focal_mm` proportionally to distance so angular subject height (`focal_mm / dist`) remains invariant while camera distance doubles!
  - `cm_orbit_cam` evaluates in $O(1)$ at `t = 10^12` with exact 360-degree periodicity (`cam(t + 360) == cam(t)`), and `cm_autofocus_body` locks `focus_dist` onto a bouncing `wp_body` at any tick `t`.
  - `cm_tonemap_rgb` compresses HDR intensities monotonically into `[0, 255]` while preserving hue ordering and never overflowing.
- **P37.3 (Interactive Control Algebra & Bilingual Sanskrit Dispatch `Deva == IAST`):**
  - Every projection word (5), lens preset word (6), and interactive command word (11) produces identical IDs and camera states for Devanagari vs IAST (`HE-1`/`HE-HGA-04`).
  - Chained interactive commands (`अग्रे` → `वामे` → `आवर्तः` → `सङ्कोचः` → `दृष्टिबन्धः`) mutate camera pose, focal length, and focus distance cleanly while remaining `cm_check == "decided"`.
- **P37.4 (Multi-Projection, Roll, Distortion, DoF & Script-to-Pixel PPM Invariance):**
  - Rendering the same unified PBR physics scene through Devanagari vs IAST lens presets (`चित्रपटः` == `citrapaṭaḥ`, `मत्स्यनेत्रम्` == `matsyanetram`, `सर्वदृष्टिः` == `sarvadṛṣṭiḥ`) produces **byte-for-byte identical `129,615`-byte P6 PPM SHA-256 digests**.
  - Switching projection mode (perspective → orthographic → fisheye → 360° VR → anamorphic), applying Dutch roll (`30°`), enabling radial barrel distortion, or enabling thin-lens DoF (`f/1.4` vs pinhole) each produce **distinct, verified SHA-256 digests** (planted optical faults caught).
  - `DUPLICATE_SYMBOLS_42=0`, `FORBIDDEN_TOPLEVEL_11_42=0`, `PY_FILES_CORE_AND_SKILLS=0`, `./honeyspeak_gate.sh` returns **`ADMITTED`** (`--orders 12 --assert-pass`) on `fuzz/r37_world_camera.hny` and `examples/15_world_camera.hny`, and `./verify_all.sh --full` passes 100%.
