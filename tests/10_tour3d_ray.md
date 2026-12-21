# Round 10 Report: Layer 5 3D Ray-Rule `tour` Renderer (`src/unified/tour3d.hny`)

Date: 2026-12-20
Workspace: `/home/kingchipo/AGDEV/honeyspeak/` (all `/home/kingchipo/HoneyDev/` sources untouched, read-only)
Pre-run prediction sheet: [10_tour3d_ray.pred.md](file:///home/kingchipo/AGDEV/honeyspeak/tests/10_tour3d_ray.pred.md)
Pre-run SHA-256: `dcd38754455fb42c218bd46cb436eb1033cdf39f059d449b7d6201c645af95e0` — **VERIFIED OK** (`sha256sum -c`)

---

## 1. Prediction Scorecard (Committed Before Building or Running)

| ID | Prediction | Result | Evidence (ran) |
|---|---|---|---|
| **P10.1** | Clean 10-library merge (0 collisions) and `< 5 s` per `320 × 180` 3D RGB frame | **CONFIRMED** | [r10_smoke_10lib.log](file:///home/kingchipo/AGDEV/honeyspeak/fuzz/out/r10_smoke_10lib.log): `0` collisions, `6.404 s` for 26 Sanskrit sentences + **two** full 3D RGB frames; [r10_tour3d_verify.log](file:///home/kingchipo/AGDEV/honeyspeak/fuzz/out/r10_tour3d_verify.log): `9.801 s` for **14** full 3D RGB frames (~`0.4 s`/frame!) |
| **P10.2** | All 13 Lesson 14 sentences parse identically Deva==IAST; 7 world flags exact; 1st-person climb raises `EY`; 3rd-person sunset lowers sun with stationary camera | **CONFIRMED** | [r10_tour3d_verify.log](file:///home/kingchipo/AGDEV/honeyspeak/fuzz/out/r10_tour3d_verify.log): `P102_13SENT_WF_CLIMB_SUN = [1, 1, 1, 1]` |
| **P10.3** | Byte-for-byte identical `115,201`-byte R/G/B `320 × 180` 3D hex planes across 3 Lesson 14 shots + expanded R9 river/creepers tour (`HE-1` / `HE-HGA-04`) + 256 seeded pixel RGB bounds | **CONFIRMED** | [r10_tour3d_verify.log](file:///home/kingchipo/AGDEV/honeyspeak/fuzz/out/r10_tour3d_verify.log): `P103_3D_RGB_4SHOTS_256PIX = [1, 1]` |
| **P10.4** | 5 planted semantic faults (omit mountains, omit snow, omit temple, advance sunset, add R9 river) visibly change the rendered 3D RGB frame | **CONFIRMED** (after catching live `t3_wf_s` bug on first run!) | [r10_tour3d_verify.log](file:///home/kingchipo/AGDEV/honeyspeak/fuzz/out/r10_tour3d_verify.log): `P104_5_PLANTED_FAULTS = [1, 1, 1, 1, 1]` |
| **P10.5** | Round 9 zero-regression on 10 libraries + `--orders 12` invariance | **CONFIRMED** | [r10_r9_regression.log](file:///home/kingchipo/AGDEV/honeyspeak/fuzz/out/r10_r9_regression.log): `R9_ALL_PASS = 1` (`6.177 s`); [r10_orders12_10lib.log](file:///home/kingchipo/AGDEV/honeyspeak/fuzz/out/r10_orders12_10lib.log): `The same answers in 12 other orders of the 1163 lines.` (`1m23.204s`) |

---

## 2. Architecture & Live Grammar Bug Caught by Planted Fault `PF1`

### 3D Ray-Rule Renderer ([src/unified/tour3d.hny](file:///home/kingchipo/AGDEV/honeyspeak/src/unified/tour3d.hny), 116 lines)
- **Zero-list integer-packed ray marcher:** Packs `(t_lo, t_hi, hit)` into one 21-bit integer `acc = t_lo + 1024 * t_hi + 1048576 * hit`, running **16 coarse quadratic steps** (`t = 12..404`) + **4 binary-halving refinement steps** (`16×` sub-unit precision) inside Honey V1's fast scalar `after 1` place-rule engine (no loops, no list literals, no list indexing inside `after 1`).
- **Grammar-driven 3D world & camera:**
  - `tour3d_world(WLIST, NW)` reads existential `अस्ति`/`सन्ति` (`verb == 4`) sentences by nominative `kartṛ` (`s at 0`) into 9 world flags (`wisl`, `wmtn`, `whima`, `wtree`, `wvil`, `wtmp`, `wlake`, `wriver`, `wlata`).
  - `tour3d_state(WORLD, NW, SHOTS, NS, FRAME)` precomputes smoothstep-eased 3D camera `(ex, ey, ez)`, orthonormal basis `(F, R, U)` via `g_root`, and sun vector `(pi, pj, pk, plen)` ONCE per frame: 1st-person verbs (`gam`, `dṛś`, `ruh`, `sthā`, `ā+gam`, `ava+ruh`) move the camera/eye; 3rd-person `सूर्यः अस्तं गच्छति` moves only the sun/light.
  - `t3_shade` computes exact surface slope finite differences `(ax, az)`, applies `g_face(ax, az, 4, pi, pj, pk, plen)` for warm golden sun vs cool violet shade, restricts snow (`hima`) to high gentle slopes (`hv >= 34`, `slope <= 8`), renders temple śikhara, village houses, forest canopy, creepers (`latā`), lake (`taḍāga`/`saras`), and winding river (`nadī`), and blends aerial fog into the 3D sky dome.

### Live Bug Caught by Planted Fault `PF1` (Reported Honestly — ran)
- On the first run of `fuzz/r10_tour3d_verify.hny`, `PF2..PF5` passed immediately while **`PF1` (omitting `द्वीपे पर्वताः सन्ति`) returned `0`**!
- **Root cause (ran):** `t3_wf_s` initially checked BOTH nominative `kartṛ` (`s at 0`) AND locative `adhikaraṇa` (`s at 4`). Because `पर्वते हिमम् अस्ति` (*"On the mountain is snow"*) still carried `पर्वते` in slot `4`, `wmtn` stayed `1` even when `द्वीपे पर्वताः सन्ति` was omitted!
- **Fix:** Restricted `t3_wf_s` to check ONLY nominative `kartṛ` (`(wl at i) at 0 == id`), matching Sanskrit existential semantics (the nominative subject of `अस्ति`/`सन्ति` is what is asserted to exist; the locative is only where it sits). Re-running immediately yielded **`PF1..PF5 = [1, 1, 1, 1, 1]`** and **`R10_ALL_PASS = 1`** in **9.801 s**!

---

## 3. Full 10-Library Unified Stack (1,676 source lines / 1,163 active merged lines, 0 collisions)
`core.hny` (210) + `sandhi_tools.hny` (134) + `rupa_engine.hny` (630) + `vcheck.hny` (80) + `speak.hny` (157) + `scene.hny` (115) + `tour.hny` (84) + `gfx.hny` (53) + `film.hny` (97) + `tour3d.hny` (116).

## 4. Twelve-Pattern Check (`MISTAKES.md`)
- **Planted fault proved its worth:** `PF1` caught a real semantic bug in existential `kartṛ` vs `adhikaraṇa` extraction; reported openly with root cause and fix.
- **Zero fabricated Sanskrit:** All 13 Lesson 14 sentences copied directly from `ref_bundle/index.html` §14; R9 river/creepers tour forms generated by our verified Pāṇinian declension/upasarga engine.
- **Boundary & hash integrity:** Zero writes in `/home/kingchipo/HoneyDev/`; zero Python in project code; all 10 pre-run `.pred.md` SHA-256 hashes (Rounds 1–10) verified `OK`.
