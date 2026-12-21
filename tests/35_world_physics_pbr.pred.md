# Round 35 Pre-Run Predictions: Unified Physics-Geometry World (`Lib #39`) & PBR Materials / Multi-Light / Shadows / Reflections (`Lib #40`)

Date: 2026-12-21
Workspace: `/home/kingchipo/AGDEV/honeyspeak/` (all `/home/kingchipo/HoneyDev/` files strictly read-only, zero writes)
Host Runtime: Stock Honey Lang 2 (`~/bin/hny 1.0.0`) + pure bash + Markdown ONLY — **ZERO Python**, **ZERO edits** to existing Libraries `#1`–`#38`.

## 1. Deliverables
1. **Library #39 — `src/unified/world_physics.hny` (prefix `wp_` / `WP_`, Layer 12a):**
   - Pure Honey library (zero top-level `ask`/`flow`/`state`/`crystal`/`number`/`know`/`plant`/`file`; zero symbol collisions with `#1`–`#38`).
   - Wires together `tour3d.hny` (heightfield terrain), `hx_solids_waves.hny` (exact 3D CSG primitives + $O(1)$ clock-folded ocean waves), `hx_movers_exact.hny` ($O(1)$ linear jump, clock-folded wall bounce, exact 360-clock orbit, analytic `meet` collisions), and `native_physics.hny` (`fluid` shear/bulk viscosity, `channel`, `front`) into one unified dynamic 3D scene representation (`wp_body`, `wp_body_pos`, `wp_scene_hit_s`, `wp_scene_march_s`, `wp_bodies_meet_time`, `wp_bodies_meet_tick`, `wp_body_check`).
   - Bilingual Sanskrit dispatch (`Deva == IAST` via `nsa_sounds`) for motion laws (`स्थिरम्`/`गमनम्`/`प्रत्यावर्तनम्`/`भ्रमणम्`/`तरङ्गप्लवनम्`), CSG shapes (`गोलः`/`पेटी`/`वलयः`/`घनाकृतिः`/`स्तम्भः`), world modes, and physics queries.
2. **Library #40 — `src/unified/world_pbr.hny` (prefix `pm_` / `PM_`, Layer 12b):**
   - Pure Honey library implementing exact Q8 whole-number Physically Based Materials `[albedo_r, albedo_g, albedo_b, roughness, metallic, ior_q8, emission_r, emission_g, emission_b, transmittance]`, exact dielectric $F_0$ from `ior_q8`, Schlick Fresnel (`pm_fresnel_q8`), microfacet specular lobe (`pm_spec_lobe`), and energy-conserving diffuse/metallic/emissive/transmissive BRDF (`pm_brdf_light`).
   - Bilingual Sanskrit material lexicon (12 canonical materials in stem, nominative, AND instrumental *karaṇa* forms: `सुवर्णम्`/`सुवर्णेन`, `रजतम्`/`रजतेन`, `ताम्रम्`/`ताम्रेण`, `लोहम्`/`लोहेन`, `काचः`/`काचेन`, `जलम्`/`जलेन`, `स्फटिकः`/`स्फटिकेन`, `शिला`/`शिलया`, `काष्ठम्`/`काष्ठेन`, `हिमम्`/`हिमेन`, `अग्निः`/`अग्निना`, `मृत्तिका`/`मृत्तिकया`) + 4 *viśeṣaṇa* surface modifiers (`स्निग्धम्`, `रूक्षम्`, `प्रभास्वरम्`, `स्वच्छम्`), with `pm_sentence_mat(W)` and Law-L1 `pm_mat_check(W)` (surfacing conflicting materials as `"a wall: ..."`).
   - Multi-light illumination (directional sun + up to 2 local RGB point lights with inverse-square attenuation), ray-marched cast shadows (`pm_shadow_factor`) occluding against both terrain and dynamic CSG bodies from `world_physics.hny`, and 1-bounce specular reflection / dielectric Fresnel reflection (`pm_render_world_ppm` / `pm_render_world_digest`, pure scalar `after 1` fast path).
3. **CLI, Gate, Verification, Examples & Docs Integration:**
   - Upgrade `honeyspeak.sh`, `honeyspeak_gate.sh`, and `verify_all.sh` to the unified **40-library** stack (`LIBS40`), adding `./honeyspeak.sh mat` and `./honeyspeak.sh world` subcommands.
   - Verified integrated suite `fuzz/r35_world_physics_pbr.hny`, pattern example `examples/13_world_physics_pbr.hny`, and updated `spec/HONEYSPEAK_SPEC.md`, `spec/HONEYSPEAK_API_REFERENCE.md`, `README.md`, `skills/honeyspeak/SKILL.md`, and `checklist/2026-12-21_honeyspeak_world_physics_pbr_record.md`.

## 2. Falsifiable Predictions (committed BEFORE writing any Round 35 code)
- **P35.1 (Unified Physics-Geometry $O(1)$ Dynamics & Analytic Collisions):**
  - `wp_body_pos(B, 10^9)` and `wp_body_pos(B, 10^12)` evaluate exact linear, clock-bounced, orbiting, and wave-buoyant 3D positions with **zero stepping** and exact periodicity (`bounce` period `2*(hi - lo)`, `orbit` period `360`, `wave` period `420`).
  - `wp_bodies_meet_time(B1, B2)` and `wp_bodies_meet_tick(B1, B2)` solve exact 3D linear collisions and 2D walled bounce collisions analytically without simulation loops (and return `-1` on diverging bodies).
  - `wp_body_check` returns `"decided"` on valid bodies and `"a wall: ..."` on 3 planted faults (radius $\le 0$, `hi <= lo` bounce walls, initial position outside walls).
  - `wp_scene_march_s` hits both heightfield/ocean ground and dynamic moving CSG bodies at distinct ticks `t=0` vs `t=25`, proving geometry and motion are genuinely coupled in the ray marcher.
- **P35.2 (Physically Based Materials, Sanskrit *Karaṇa*/*Viśeṣaṇa* Grammar & Law L1):**
  - All 12 materials and 4 modifiers map identically between Devanagari and IAST (`Deva == IAST`, `HE-1`/`HE-HGA-04`) across nominative and instrumental *karaṇa* forms (`सुवर्णेन == suvarṇena`, `काचेन == kācena`, `शिलया == śilayā`, `अग्निना == agninā`).
  - `pm_ior_to_f0`: air (`256`) → `0`, water (`341`) → `~5`, glass (`384`) → `~10`, diamond (`619`) → `~44`; Schlick Fresnel increases monotonically as $\cos\theta \to 0$ and reaches `256` at grazing incidence (`cos = 0`).
  - Conductor (`सुवर्णम्`, `metallic=256`) suppresses diffuse and tints specular by gold albedo; dielectric glass (`काचः`, `transmittance > 200`) splits reflection/transmission by Fresnel; emissive (`अग्निः`) stays luminous even with zero external light (`shadow = 0`).
  - `pm_mat_check(W)` returns `"decided"` on valid single-material + modifier Sanskrit sentences and `"a wall: ..."` on conflicting materials (e.g., `"सुवर्णेन काचेन गोलः"`).
- **P35.3 (Multi-Light, Cast Shadows, 1-Bounce Reflections & Script-to-Pixel Invariance):**
  - Turning on a colored local point light measurably illuminates nearby shaded surfaces (RGB delta $> 0$) with inverse-square falloff.
  - Placing an occluding CSG body between a hit point and the sun reduces `pm_shadow_factor` from lit (`256`) to shadowed (`< 128`), visibly darkening the ground shadow pixel.
  - A smooth metallic/mirror sphere (`roughness <= 32, metallic == 256`) reflects an adjacent bright/emissive object or sky gradient differently than a matte stone sphere (`roughness >= 200, metallic == 0`).
  - Full rendered binary P6 PPM (`240×180`, `129,615` bytes) from Devanagari vs IAST scene specifications produces **byte-for-byte identical SHA-256 digests** (`digest == sha256sum`), while changing material (`सुवर्णेन` → `शिलया`), light, or time tick (`t=0` → `t=20`) changes the SHA-256 digest (planted faults caught).
- **P35.4 (Full Stack Integrity, Gate & Zero Regressions):**
  - `DUPLICATE_SYMBOLS_40=0`, `FORBIDDEN_TOPLEVEL_11_40=0`, `PY_FILES_CORE_AND_SKILLS=0`.
  - `./honeyspeak_gate.sh examples/13_world_physics_pbr.hny --orders 12 --assert-pass` and `./honeyspeak_gate.sh fuzz/r35_world_physics_pbr.hny --orders 12 --assert-pass` both return **`ADMITTED`**.
  - `./verify_all.sh --quick` and `./verify_all.sh --full` pass **100%** (all prior suites `r9`–`r31` + `r35` PASS, `35/35` `.pred.sha256` OK, `./fuzz/test_cli.sh` PASS, `./skills/verify_skills.sh` PASS).
