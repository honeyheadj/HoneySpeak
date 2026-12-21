# Round 10 Pre-Run Predictions: Layer 5 3D Ray-Rule `tour` Renderer (`src/unified/tour3d.hny`)

Date: 2026-12-20
Workspace: `/home/kingchipo/AGDEV/honeyspeak/` (all `/home/kingchipo/HoneyDev/` files untouched, read-only)

## 1. Read (before building)
- `ref_bundle/index.html` §14 ("Lesson 14 · A tour in three dimensions": 7 sentences of being `अस्ति`/`सन्ति`, 6 tour motion sentences, person-as-camera, verb-as-motion, face-normal lighting, snow on gentle slopes, sunset lighting).
- `ref_bundle/honey_gfx.hny.txt` & `src/unified/gfx.hny` (`g_face`, `g_cone`, `g_norm`, `g_within`, `g_ramp`, `g_mixrgb`, `g_dim`, `g_lit`, `g_level`, `g_band`, `g_root`).
- `src/tour.hny` (15 nouns `IDs 1..15`, 7 verbs `IDs 1..7`, `tour(W)` returning `[actor, actor_num, goal, start, place, verb, person, verb_num]`).
- `src/unified/film.hny` (Honey V1 fast scalar `after 1` place-rule pattern: zero list ops inside `after 1`, pass scalar state unchanged beside `(x, y)` holdings per `HE-HLD-01`).

## 2. New file to build (strictly inside `/home/kingchipo/AGDEV/honeyspeak/`)
- `src/unified/tour3d.hny`: Pure whole-number 3D perspective ray-marching heightfield & normal-shaded renderer over a `320 × 180` plane (`57,600` pixels, `115,201` hex bytes per R/G/B channel), driven directly by `tour(W)` sentences of being (world flags) and 1st/3rd-person motion sentences (camera eye/look-at/elevation and sun elevation). Joins as library #10 with zero collisions.

## 3. Predictions (committed before building or running)
- **P10.1 (Clean 10-library merge & pure-scalar fast place-rule speed):**
  - Merging all 10 libraries (`core`, `sandhi_tools`, `rupa_engine`, `vcheck`, `speak`, `scene`, `tour`, `gfx`, `film`, `tour3d`) produces **0 symbol collisions** and **0 syntax/type errors**.
  - Rendering a full `320 × 180` 3D RGB frame (`tour3d_rgb_hex(ST)`) completes in **< 5 seconds** (confirming Honey V1's fast scalar `after 1` path stays active with 16 coarse + 4 binary-refinement ray steps).
- **P10.2 (All 13 canonical Lesson 14 Sanskrit sentences parse & drive 3D world + camera):**
  - All 7 world sentences of being (`समुद्रे द्वीपः अस्ति`, `द्वीपे पर्वताः सन्ति`, `पर्वते हिमम् अस्ति`, `वने वृक्षाः सन्ति`, `ग्रामे गृहाणि सन्ति`, `ग्रामे देवालयः अस्ति`, `द्वीपे तडागः अस्ति`) parse identically in Devanagari and IAST, setting all 7 world presence flags (`wisl=1, wmtn=1, whima=1, wtree=1, wvil=1, wtmp=1, wlake=1`).
  - All 6 motion sentences (`समुद्रात् द्वीपं गच्छामः`, `वनं पश्यामः`, `ग्रामं गच्छामः`, `देवालयं पश्यामः`, `पर्वतं रोहामः`, `सूर्यः अस्तं गच्छति`) produce exact expected camera & sun trajectories:
    - 1st-person `पर्वतं रोहामः` (`verb=3`, `person=2`) raises eye altitude `EY` strictly higher than `समुद्रात् द्वीपं गच्छामः` (`verb=1`, `person=2`).
    - 3rd-person `सूर्यः अस्तं गच्छति` (`actor=11`, `goal=12`, `person=0`) lowers sun elevation `SUNY` while keeping camera position `(EX, EY, EZ)` stationary across its shot!
- **P10.3 (End-to-end 3D Layer 1 → Layer 4 → Layer 5 script invariance `HE-1` / `HE-HGA-04`):**
  - Rendering the full 13-sentence Lesson 14 island tour (plus an expanded R9 tour using `सरः`, `नदी`, `लता`, `आगच्छामि`, `अवरोहामि`) from **Devanagari** vs **IAST** produces **byte-for-byte identical `115,201`-byte R, G, and B `320 × 180` 3D hex planes** across 3 distinct camera shots (island approach, mountain climb, sunset)!
  - 256 seeded 3D pixels across all shots have RGB channels strictly in `[0, 255]`.
- **P10.4 (5 Planted Semantic Faults — every Sanskrit sentence visibly changes the 3D world):**
  - **PF1 (Omit mountains `द्वीपे पर्वताः सन्ति`):** produces a distinct 3D RGB frame (`RGB_full != RGB_nomtn`).
  - **PF2 (Omit snow `पर्वते हिमम् अस्ति`):** produces a distinct 3D RGB frame (`RGB_full != RGB_nosnow`).
  - **PF3 (Omit temple `ग्रामे देवालयः अस्ति`):** produces a distinct 3D RGB frame (`RGB_full != RGB_notmp`).
  - **PF4 (3rd-person sun moves light, not eye):** early sunset frame vs late sunset frame of `सूर्यः अस्तं गच्छति` has identical `(EX, EY, EZ)` camera coordinates, strictly lower sun elevation, and distinct 3D RGB frames (`RGB_sun_hi != RGB_sun_lo`).
  - **PF5 (Add R9 river `द्वीपे नदी अस्ति`):** adding the river sentence produces a distinct 3D RGB frame (`RGB_no_river != RGB_with_river`).
- **P10.5 (Zero regressions & `--orders 12` invariance across all 10 merged libraries):**
  - Round 9 suite (`fuzz/r9_grammar_lexicon.hny`) remains 100% PASS alongside `tour3d.hny`.
  - `--orders 12` on the merged 10-library stack + 3D smoke render produces identical answers across all 12 shuffled orders.
