# Round 8 Report: Layer 5 (`honey_gfx` & `film_lib`) Discovery, Patching, and 9-Library Unified Verification

Date: 2026-12-20
Workspace: `/home/kingchipo/AGDEV/honeyspeak/` (all `/home/kingchipo/HoneyDev/` sources untouched, read-only)
Pre-run prediction sheet: [08_layer5_film_gfx.pred.md](file:///home/kingchipo/AGDEV/honeyspeak/tests/08_layer5_film_gfx.pred.md)
Pre-run SHA-256: `2d16bc3bf3943ccb11caabddcaffd2696ca06d5ccae8164e44a972006ba2fba0` — **VERIFIED OK** (`sha256sum -c`)

---

## 1. Prediction Scorecard (Committed Before Running)

| ID | Prediction | Result | Evidence (ran) |
|---|---|---|---|
| **P8.1** | `honey_gfx` colour & math invariants pass 64/64 seeded triples | **CONFIRMED** | [r8_gfx_fuzz.log](file:///home/kingchipo/AGDEV/honeyspeak/fuzz/out/r8_gfx_fuzz.log): `64/64` on all 5 invariants in `4 ms` |
| **P8.2** | `g_dim` overflows packed RGB when `s > 256`; `g_ramp(5,10,10)`, `g_root(0,0)`, `g_face(0,0,0,...)` wall div-by-zero | **CONFIRMED** | [r8_gfx_fuzz.log](file:///home/kingchipo/AGDEV/honeyspeak/fuzz/out/r8_gfx_fuzz.log) (`g_dim(g_rgb(255,200,100),300) = [298, 234, 117]`, `fz_chok = 0` vs `g_lit` `1`); [r8_gfx_walls.log](file:///home/kingchipo/AGDEV/honeyspeak/fuzz/out/r8_gfx_walls.log) (3/3 walls: `got 0`, `HE-HLD-01`) |
| **P8.3** | Unmodified `film_lib.hny.txt` walls (`no place -1`) on empty kāraka slot `s at 4 == 0` | **FAILED PREDICTION** | [r8_film_empty_role.log](file:///home/kingchipo/AGDEV/honeyspeak/fuzz/out/r8_film_empty_role.log): rendered full 480×270 RGB hex planes cleanly in **`11 ms`**! **Why my prediction failed (ran):** In Honey V1 (`hny 1.0.0`), `[a, b] at cond` evaluates ONLY the chosen arm lazily, so when `s at 4 == 0`, the unselected arm `ax((s at 4) - 1)` is never evaluated. (Only arithmetic operators `*`, `+` evaluate both operands eagerly.) |
| **P8.4** | Populated 2-shot film renders 3 full 480×270 hex planes and `TAU = 256` on `laṅ` shot 1 | **CONFIRMED** | [r8_film_full_shot.log](file:///home/kingchipo/AGDEV/honeyspeak/fuzz/out/r8_film_full_shot.log): `12 ms`, `[SHOT, TAU, PX, PY, SUNX, SUNY, DL, WM] = [1, 256, 370, 206, 380, 230, 256, 0]` |
| **P8.5** | `r8_gfx_fuzz` invariant across `--orders 12` | **CONFIRMED** | [r8_gfx_fuzz.orders.log](file:///home/kingchipo/AGDEV/honeyspeak/fuzz/out/r8_gfx_fuzz.orders.log): `The same answers in 12 other orders of the 58 lines.` |

---

## 2. Reduced Layer 5 Findings (Discovery on Unmodified `ref_bundle/`)

### F8.1 — `g_dim` RGB channel overflow / cross-channel bleed (`honey_gfx.hny.txt`)
- **Minimal witness (ran):** `g_dim(g_rgb(255, 200, 100), 300)` returns packed integer whose channels decode to `[298, 234, 117]` (`g_red > 255`); for any `(g * s) div 256 >= 256` or `(b * s) div 256 >= 256`, the carry silently corrupts the next higher colour channel, unlike `g_lit(k, l)` in the same file which clamps all three channels to `[0, 255]`.
- **Classification:** Arithmetic / packing fault (fixed in [src/unified/gfx.hny](file:///home/kingchipo/AGDEV/honeyspeak/src/unified/gfx.hny)).

### F8.2 — Unprotected division-by-zero walls on degenerate geometry (`honey_gfx.hny.txt`)
- **Minimal witnesses (ran):**
  - `g_ramp(5, 10, 10)` → wall `a whole quotient shares in a whole number of parts, at least 1; got 0` (`HE-HLD-01`).
  - `g_root(0, 0)` → wall `got 0` (`HE-HLD-01`).
  - `g_face(0, 0, 0, 1, 1, 0 - 1, 443)` → wall `got 0` (`HE-HLD-01`).
  - Same structural divisor pattern in `g_cone(d, 0, h)`, `g_cell(x, 0)`, `g_seed(i, 0, h)`, `g_lag(g, d, 0)`.
- **Classification:** Total-function boundary fault (fixed in [src/unified/gfx.hny](file:///home/kingchipo/AGDEV/honeyspeak/src/unified/gfx.hny)).

### Integration Finding — Symbol Collisions & Honey V1 Place-Rule Fast Path (ran)
1. **Symbol collisions:** Merging `ref_bundle/film_lib.hny.txt` onto the 7-library unified stack produced exactly **2 name collisions** (`hs`, `pr`). Renamed all film helpers to `fl_*` and exported clean library entry points (`film_state`, `film_pixel`, `film_pixel_s`, `film_plane`, `film_rgb_hex`) in [src/unified/film.hny](file:///home/kingchipo/AGDEV/honeyspeak/src/unified/film.hny).
2. **Honey V1 place-rule fast-path constraint (discovered & verified by controlled probe):**
   - Initially patching `g_ramp`/`g_root`/`g_face` with list-indexing `[a, b] at cond`, or passing list `ST` into `after 1` (`st at 13`), caused a **>1,000× slowdown** (timed out at `60 s` and `15 s` vs `12 ms` baseline).
   - Replacing `[a, b] at cond` inside `gfx.hny` with pure whole-number arithmetic (`g_pick`, `g_clamp`, `g_top`) AND passing the 23 scalar film state integers as pass-through arguments to `fl_col_p(x, y, kid, ..., fr) after 1` (returned unchanged per Honey V1's `HE-HLD-01` scalar-beside-holding rule) restored full native place-rule speed: **0.655 s** total for the entire 9-library parse + Sanskrit `scene` compilation + **two** full 480×270 RGB frames (**6 planes**, 777,600 pixel channels)!

---

## 3. Unified 9-Library Stack Verification (Layers 1 → 5 End-to-End)

### Stack Composition (1,528 source lines / 1,074 active merged lines, **0 collisions**)
1. [src/unified/core.hny](file:///home/kingchipo/AGDEV/honeyspeak/src/unified/core.hny) (193 lines) — Layer 1 varṇamālā codec (`sounds`, `fromdeva`, `fromiast`, `fromany`, `toiast`, `todeva`, `onemessage`, `·` explicit separator)
2. [src/unified/sandhi_tools.hny](file:///home/kingchipo/AGDEV/honeyspeak/src/unified/sandhi_tools.hny) (134 lines) — Layer 1 sandhi join/undo (`joiniast`, `decomp`, `undo`, `undo1`)
3. [src/unified/rupa_engine.hny](file:///home/kingchipo/AGDEV/honeyspeak/src/unified/rupa_engine.hny) (630 lines) — Layer 2 Pāṇinian morphology (`nn`, `pform`, `mform`, `cform`, `pasg`, `paricaya`, `whatis`)
4. [src/vcheck.hny](file:///home/kingchipo/AGDEV/honeyspeak/src/vcheck.hny) (80 lines) — Layer 2 Dhātupāṭha verb verifier (`vreal`, `vrslot`, 8.4.1–2 `āṇi`/`āni`)
5. [src/speak.hny](file:///home/kingchipo/AGDEV/honeyspeak/src/speak.hny) (144 lines) — Layer 3 Sanskrit program & sūtra interpreter (`vkvak`, `vkr`)
6. [src/scene.hny](file:///home/kingchipo/AGDEV/honeyspeak/src/scene.hny) (114 lines) — Layer 4 kāraka scene parser (`scene`, `scene_check`, `scsay`)
7. [src/tour.hny](file:///home/kingchipo/AGDEV/honeyspeak/src/tour.hny) (83 lines) — Layer 4 first-person tour parser (`tour`, `tour_check`)
8. [src/unified/gfx.hny](file:///home/kingchipo/AGDEV/honeyspeak/src/unified/gfx.hny) (53 lines) — Layer 5a pure-arithmetic graphics primitives (F8.1 & F8.2 patched)
9. [src/unified/film.hny](file:///home/kingchipo/AGDEV/honeyspeak/src/unified/film.hny) (97 lines) — Layer 5b 480×270 place-rule film renderer (`film_state`, `film_pixel`, `film_plane`, `film_rgb_hex`)

### Verification Runs (ran)
- **Smoke test** ([r8_smoke_9lib.hny](file:///home/kingchipo/AGDEV/honeyspeak/fuzz/r8_smoke_9lib.hny) → [r8_smoke_9lib.log](file:///home/kingchipo/AGDEV/honeyspeak/fuzz/out/r8_smoke_9lib.log)): `EXIT=0`, **`0.655 s`**, `F81_OK=1`, `F82_OK=1`, `RGB_LEN=[259201, 259201, 259201]`, `RGB_EQUAL=[1, 1, 1]`.
- **Full End-to-End Suite** ([r8_unified_9lib.hny](file:///home/kingchipo/AGDEV/honeyspeak/fuzz/r8_unified_9lib.hny) → [r8_unified_9lib.log](file:///home/kingchipo/AGDEV/honeyspeak/fuzz/out/r8_unified_9lib.log)): `EXIT=0`, **`15.700 s`** (12 full 480×270 RGB frames = 36 hex planes):
  - `R8_F81_24_OF_24 = 1`: 24/24 `g_dim(k, s) == g_lit(k, s)` and all channels in `0..255` across `s ∈ {0, 128, 256, 300, 512, 1024}`.
  - `R8_F82_13_OF_13 = 1`: 13/13 degenerate geometry/div-by-zero edge cases cleanly guarded.
  - `R8_FILMS_A_B_C_D = [1, 1, 1, 1]`: **4 distinct multi-shot Sanskrit films** prove end-to-end **Layer 1 → Layer 4 → Layer 5 script invariance (`HE-1` / `HE-HGA-04`)** — `onemessage == 1`, `scene(deva) == scene(iast)`, `film_state` 24/24 equal, and **byte-for-byte identical 259,201-byte R, G, B 480×270 hex planes**:
    - **Film A:** `सूर्यः पर्वतात् समुद्रम् रोहति` + `रामः वनात् ग्रामम् अगच्छत्` vs IAST (sun continuity + `laṅ` `TAU=256`).
    - **Film B:** `हंसः तडागात् मेघम् पतति` + `सूर्यः पर्वते तिष्ठति` vs IAST (flying swan arc + lake + cloud).
    - **Film C:** `वनम् तडागे तिष्ठति` + `चन्द्रः वृक्षम् गच्छति` vs IAST (neuter `kartṛ` F5.4 fix flowing into Layer 5 + moon + tree).
    - **Film D:** `रामौ वनात् ग्रामम् गच्छतः` + `सूर्यः पर्वतम् गच्छति` vs IAST (dual actor `KN=1` + sunset warmth `WM > 0`).
  - `R8_PIX_BOUNDS_256 = 1`: 256/256 seeded `(x, y)` pixels across all 4 films strictly in `0..255` per channel.
  - `R8_PLANTED_3_OF_3 = [1, 1, 1]`: changing goal (`ग्रामम्` → `पर्वतम्`), tense (`अगच्छत्` → `गच्छति`), or number (`रामौ` → `रामः`) produces distinct 480×270 RGB frames.
  - `R8_XLIB_9_OF_9 = [1, 1, 1, 1]`: all 9 libraries (`core`, `sandhi_tools`, `rupa_engine`, `vcheck`, `speak`, `scene`, `tour`, `gfx`, `film`) exercised live in one program.
  - `R8_ALL_PASS = 1`.
- **Order Independence (`--orders 12`)** ([r8_orders12_9lib.log](file:///home/kingchipo/AGDEV/honeyspeak/fuzz/out/r8_orders12_9lib.log)): `EXIT=0`, **`7.840 s`**, **`The same answers in 12 other orders of the 1074 lines.`**

---

## 4. Twelve-Pattern Check (`MISTAKES.md`)
- **No silent walls / no dropped failures:** P8.3 failed prediction recorded openly with root cause; F8.1 and F8.2 logged with exact minimal witnesses.
- **No fabricated Sanskrit forms:** Film test words (`सूर्यः`, `तडागात्`, `पतति`, `रोहति`, `वनम्`, `रामौ`) taken directly from `src/scene.hny`'s `SCN`/`SCV` tables (caught and corrected our initial out-of-vocabulary `सरसात्`/`उत्पतति`/`अगमत्` before declaring pass).
- **No boundary violations:** Zero writes inside `/home/kingchipo/HoneyDev/`; zero Python in project code; all `.pred.md` hashes 1–8 verified `OK`.
- **Exact model citations:** `HE-HLD-01` (proved), `HE-1` / `HE-HGA-04` (proved), `HE-EPO-01` (definition), `HE-MOV-06` (proved), `HE-SIL-22/23` (proved), `HE-TIM-01` (proved) cited exactly as reported by `hny 1.0.0`.
