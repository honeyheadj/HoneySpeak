# Round 17 Pre-Run Predictions: Layer 4 Gerundial Action Chaining (`ktvā`/`lyap` → Multi-Shot 2D Film & 3D Tour)

Date: 2026-12-20
Workspace: `/home/kingchipo/AGDEV/honeyspeak/` (all `/home/kingchipo/HoneyDev/` files untouched, read-only)

## 1. Read (before building)
- `src/scene.hny` (`SCN`, `SCU`, `SCV`, `sc_all`, `scene`, `scene_check`, `scsay`)
- `src/tour.hny` (`TVN`, `TVU`, `TVR`, `TVC`, `tu_all`, `tour`, `tour_check`)
- `src/unified/rupa_engine.hny` (`ktva`, `lyap` verified on all 10 `scene` verbs & 7 `tour` verbs via `r17_probe.hny`)
- `src/unified/film.hny` (`film_state`, `film_rgb_hex`)
- `src/unified/tour3d.hny` (`tour3d_state`, `tour3d_rgb_hex`)

## 2. Existing files extended (strictly inside `/home/kingchipo/AGDEV/honeyspeak/`)
- `src/scene.hny`: add Layer 4 gerundial sequence parser (`sger`, `scene_seq(W)`, `scene_seq_check(W)`) implementing Pāṇini `3.4.21` (`samānakartṛkayoḥ pūrvakāle`) using `ktva`/`lyap` directly from `rupa_engine.hny` across all 10 `scene` verbs (`gatvā, sthitvā, caritvā, patitvā, rūḍhvā, utthāya, utpatya, āgamya, avaruhya, āruhya`), supporting both subject-before-gerund and subject-after-gerund word orders, neuter goals (`वनम्`), `1.4.21–22` agreement walls, duplicate-gerund walls, and gerund-without-main-verb walls, feeding directly into Layer 5 `film_state` / `film_rgb_hex`.
- `src/tour.hny`: add Layer 4 → 5c 3D tour gerundial sequence parser (`tger`, `tour_seq(W)`, `tour_seq_check(W)`) using `ktva`/`lyap` across all 7 `tour` verbs (`gatvā, dṛṣṭvā, rūḍhvā, bhūtvā, sthitvā, āgamya, avaruhya`), inheriting 1st-person camera eye or 3rd-person world/sun actor across both shots, feeding directly into `tour3d_state` / `tour3d_rgb_hex`.

## 3. Predictions (committed before implementing or running)
- **P17.1 (2D Gerundial Parsing `scene_seq` — 5/5 classical sentences, both word orders, Devanagari == IAST):**
  1. `["वनम्", "गत्वा", "मुनिः", "ग्रामम्", "आगच्छति", "", "", ""]` (subject after gerund, neuter goal `वनम्`) → Shot 1 `[18, 0, 4, 0, 0, 1, 1]`, Shot 2 `[18, 0, 5, 0, 0, 8, 0]`, identical in IAST.
  2. `["मुनिः", "वनम्", "गत्वा", "ग्रामम्", "आगच्छति", "", "", ""]` (subject before gerund) → **identical** `[S1, S2]` to #1!
  3. `["पर्वतात्", "उत्पत्य", "हंसः", "तडागम्", "पतति", "", "", ""]` (`lyap` `utpatya`) → Shot 1 `[9, 0, 0, 3, 0, 7, 1]`, Shot 2 `[9, 0, 6, 0, 0, 4, 0]`.
  4. `["पर्वतम्", "आरुह्य", "रामः", "ग्रामम्", "अवरोहति", "", "", ""]` (`lyap` `āruhya`) → Shot 1 `[8, 0, 3, 0, 0, 10, 1]`, Shot 2 `[8, 0, 5, 0, 0, 9, 0]`.
  5. `["पर्वतात्", "उत्थाय", "सूर्यः", "अस्तम्", "गच्छति", "", "", ""]` (`lyap` `utthāya`, `8.4.61`) → Shot 1 `[1, 0, 0, 3, 0, 6, 1]`, Shot 2 `[1, 0, 11, 0, 0, 1, 0]`.
- **P17.2 (2D Gerundial Film Script-to-Pixel Invariance + 4 Planted Faults):**
  - Feeding `scene_seq(W)` directly into `film_state` / `film_rgb_hex` produces **byte-for-byte identical 259,201-byte R, G, B 480×270 hex planes** from Devanagari vs IAST on BOTH Shot 1 (frame 36) AND Shot 2 (frame 108) (`HE-1` / `HE-HGA-04`).
  - **4 planted faults caught:** (1) duplicate gerund (`गत्वा` + `स्थित्वा`) walls in `scene_seq_check`; (2) gerund with no finite main verb walls in `scene_seq_check`; (3) subject-verb number disagreement (`मुनयः` pl + `आगच्छति` sg, tested both before and after gerund) walls in `scene_seq_check`; (4) swapping gerund goal (`वनम्` → `तडागम्`) changes rendered 480×270 RGB pixels of Shot 1!
- **P17.3 (3D Gerundial Tour `tour_seq` → `tour3d_rgb_hex` Script-to-Pixel Invariance + 3 Planted Faults):**
  - 3 classical 3D gerundial tours parse identically in Devanagari & IAST:
    1. `["ग्रामम्", "आगम्य", "अहम्", "देवालयम्", "पश्यामि", "", "", ""]` (`lyap` `āgamya`, 1st-person camera eye) → Shot 1 `goal=5, root=6, pers=2`, Shot 2 `goal=6, root=2, pers=2`.
    2. `["पर्वतम्", "रूढ्वा", "अहम्", "तडागम्", "गच्छामि", "", "", ""]` (`ktvā` `rūḍhvā` with `6.3.111`+`8.2.40`) → Shot 1 `goal=3, root=3, pers=2`, Shot 2 `goal=7, root=1, pers=2`.
    3. `["पर्वतात्", "अवरुह्य", "अहम्", "वनम्", "गच्छामि", "", "", ""]` (`lyap` `avaruhya`, neuter goal `वनम्`) → Shot 1 `start=3, root=7, pers=2`, Shot 2 `goal=4, root=1, pers=2`.
  - Feeding `tour_seq(W)` directly into `tour3d_state` / `tour3d_rgb_hex` produces **byte-for-byte identical 115,201-byte R, G, B 320×180 3D hex planes** from Devanagari vs IAST on BOTH Shot 1 (frame 71) AND Shot 2 (frame 143).
  - **3 planted faults caught:** (1) duplicate gerund in `tour_seq_check`; (2) gerund without finite verb in `tour_seq_check`; (3) swapping gerund destination (`ग्रामम्` → `तडागम्` in `"ग्रामम् आगम्य अहम् देवालयम् पश्यामि"`) changes rendered 320×180 3D RGB pixels of Shot 1!
- **P17.4 (Zero regressions across Rounds 9–16 + `--orders 12` invariance across all 10 merged libraries):**
  - Rounds 9–16 all remain 100% PASS; `--orders 12` across all 10 merged libraries passes cleanly.
