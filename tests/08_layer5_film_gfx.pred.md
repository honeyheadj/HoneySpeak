# Round 8 Pre-Run Predictions: Layer 5 (`honey_gfx` & `film_lib`) Discovery Fuzz

Date: 2026-12-20
Workspace: `/home/kingchipo/AGDEV/honeyspeak/` (all `/home/kingchipo/HoneyDev/` sources read-only)

## 1. Read (before building)
- `/home/kingchipo/AGDEV/honeyspeak/ref_bundle/honey_gfx.hny.txt` (all 83 lines)
- `/home/kingchipo/AGDEV/honeyspeak/ref_bundle/film_lib.hny.txt` (all 129 lines)
- `HONEYSPEAK_REVIEW.md` §2–5 (Layer 5: 480×270 plane, 72 frames/shot, place rule, 17 ms/frame).

## 2. Existing files continued
- Continues Round 7 (`tests/07_unified_stack.md`) and probes `ref_bundle/honey_gfx.hny.txt` + `ref_bundle/film_lib.hny.txt` unmodified first before integrating into `src/unified/`.

## 3. From my hand (everything constructed here)
- `fuzz/r8_gfx_fuzz.hny`: seeded Honey V1 fuzz over `honey_gfx` primitives (`g_abs`, `g_clamp`, `g_ramp`, `g_mix`, `g_rgb`/`g_red`/`g_green`/`g_blue`, `g_mixrgb`, `g_lit`, `g_dim`, `g_dist`, `g_within`, `g_cone`, `g_face`, `g_place8`, `g_depth8`, `g_beat`) across 64 seeded points + boundary probes (`r8_gfx_walls.hny`: `g_ramp(5, 10, 10)`, `g_root(0, 0)`, `g_dim` overflow `s > 256`).
- `fuzz/r8_film_probe.hny`: tests unmodified `ref_bundle/film_lib.hny.txt` on the canonical `HONEYSPEAK_REVIEW.md` §3 shot `SHOTS = [[8, 0, 5, 4, 0, 1, 0]]` (`रामः वनात् ग्रामं गच्छति`, where `s at 4 == 0`!) and on a multi-shot film with sun continuity (`sūrya` shot 0 → `rāma` shot 1, `laṭ` vs `laṅ` `TAU` behavior).

## 4. Predictions (committed before running)
- **P8.1 (`honey_gfx` colour & math invariants):** Over 64 seeded triples `(r, g, b)` in `0..255` and weights `w` in `0..256`:
  - `g_red/g_green/g_blue(g_rgb(r, g, b)) == [r, g, b]` **64/64 PASS**.
  - `g_mixrgb(c1, c2, w)` and `g_lit(c1, l)` keep all 3 channels in `[0, 255]` **64/64 PASS**.
  - `g_abs(v) >= 0` and `g_abs(-v) == g_abs(v)` **64/64 PASS**.
  - `g_ramp(v, lo, hi)` stays in `[0, 256]` for all `lo < hi` **64/64 PASS**.
- **P8.2 (`honey_gfx` edge-case faults):**
  - `g_dim(g_rgb(255, 200, 100), 300)` will **OVERFLOW channel packing** (`g_blue` carries into `g_green`, `g_green` into `g_red`, `g_red > 255`) because `g_dim` does NOT clamp channels to `0..255` (unlike `g_lit`)!
  - `g_ramp(5, 10, 10)` and `g_root(0, 0)` will **WALL** (`division by zero`) in `r8_gfx_walls.hny`.
- **P8.3 (Unmodified `film_lib.hny.txt` eager negative-index bug on empty kāraka slot `s at 4 == 0`):**
  - On `SHOTS = [[8, 0, 5, 4, 0, 1, 0]]` (`रामः वनात् ग्रामं गच्छति`, `NSHOT = 1`, `FRAME = 0`), `stx(S, SUSX)` evaluates `ax((s at 4) - 1) = ANX at -1`.
  - **Predict:** Unmodified `film_lib.hny.txt` will **WALL (`no place -1`)** under `hny 1.0.0`! (If `hny` evaluates `at` lazily or clamps, we will report that honestly!)
- **P8.4 (`film_lib` pixel-range & `laṭ` vs `laṅ` `TAU` check):** On a fully-populated shot where all roles `0, 2, 3, 4` are `> 0` (`SHOTS = [[8, 0, 5, 4, 3, 1, 0], [8, 0, 5, 4, 3, 1, 1]]`), unmodified `film_lib` will render all three hex planes cleanly (`3` non-empty hex strings of `480*270*2` hex chars) and `TAU` will be `0` at `FRAME = 0` (`laṭ`) vs `256` at `FRAME = 72` (`laṅ`).
- **P8.5 (`--orders 12` invariance):** `r8_gfx_fuzz.hny` yields identical answers across 12 evaluation orders.
