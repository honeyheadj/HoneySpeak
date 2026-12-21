# Round 17 Report: Layer 4 Gerundial Action Chaining (`ktvā`/`lyap` → Multi-Shot 2D Film & 3D Tour)

Date: 2026-12-20
Workspace: `/home/kingchipo/AGDEV/honeyspeak/` (all `/home/kingchipo/HoneyDev/` sources untouched, read-only)
Pre-run prediction sheet: [17_gerund_seq_2d_3d.pred.md](file:///home/kingchipo/AGDEV/honeyspeak/tests/17_gerund_seq_2d_3d.pred.md)
Pre-run SHA-256: `308e34096a54841e3d9e89269390d4c06a8913b0cb519778165501c52dd0d4db` — **VERIFIED OK** (`sha256sum -c`, along with all 17 `.pred.md` files R1–R17)

---

## 1. Prediction Scorecard (Committed Before Implementing or Running — 100% First-Run Sweep)

| ID | Prediction | Result | Evidence (ran) |
|---|---|---|---|
| **P17.1** | 2D gerundial parsing `scene_seq` (`3.4.21` `samānakartṛkayoḥ pūrvakāle`) on 5 classical Sanskrit sentences (`वनम् गत्वा मुनिः ग्रामम् आगच्छति` both word orders, `पर्वतात् उत्पत्य हंसः तडागम् पतति`, `पर्वतम् आरुह्य रामः ग्रामम् अवरोहति`, `पर्वतात् उत्थाय सूर्यः अस्तम् गच्छति`), Deva == IAST | **CONFIRMED** | [r17_gerund_seq_2d_3d.log](file:///home/kingchipo/AGDEV/honeyspeak/fuzz/out/r17_gerund_seq_2d_3d.log): `[5, 1, 1, 1, 1, 1]` (**5/5 PASS** on Run 1!) |
| **P17.2** | 2D gerundial film script-to-pixel invariance (`film_rgb_hex`, **259,201-byte** R/G/B 480×270 planes identical Deva == IAST on BOTH Shot 1 frame 36 & Shot 2 frame 108) + **4 planted faults** (duplicate gerund, gerund without main verb, `1.4.21–22` disagreement both before & after gerund, goal swap changing Shot 1 RGB pixels) | **CONFIRMED** | [r17_gerund_seq_2d_3d.log](file:///home/kingchipo/AGDEV/honeyspeak/fuzz/out/r17_gerund_seq_2d_3d.log): `[1, 1, 1, 1, 1]` (**100% PASS** on Run 1!) |
| **P17.3** | 3D gerundial tour `tour_seq` (`आगम्य`, `रूढ्वा` with `6.3.111`+`8.2.40`, `अवरुह्य`) → `tour3d_rgb_hex` **115,201-byte** R/G/B 320×180 3D ray-marched planes identical Deva == IAST on BOTH Shot 1 frame 71 & Shot 2 frame 143 + **3 planted faults** (duplicate gerund, gerund without main verb, destination swap changing Shot 1 3D RGB pixels) | **CONFIRMED** | [r17_gerund_seq_2d_3d.log](file:///home/kingchipo/AGDEV/honeyspeak/fuzz/out/r17_gerund_seq_2d_3d.log): `[1, 1, 1, 1, 1]` (**100% PASS** in `40.307 s` on Run 1!) |
| **P17.4** | Zero regressions across Rounds 9–16 + `--orders 12` invariance across all 10 merged libraries | **CONFIRMED** | `r9`..`r16` all `EXIT=0`, `ALL_PASS=1`; [r17_orders12_10lib.log](file:///home/kingchipo/AGDEV/honeyspeak/fuzz/out/r17_orders12_10lib.log): `The same answers in 12 other orders of the 1547 lines.` (`9m3.377s`) |

---

## 2. Implementation Summary (2,116 source lines across 10 libraries, 0 collisions)

1. **[src/scene.hny](file:///home/kingchipo/AGDEV/honeyspeak/src/scene.hny) (157 lines):**
   - Added `sgf`/`sger` dynamically generating all 10 `scene` verb gerunds (`gatvā, sthitvā, caritvā, patitvā, rūḍhvā, utthāya, utpatya, āgamya, avaruhya, āruhya`) straight from Round 16's `ktva`/`lyap` engine (zero hardcoded word lists!).
   - Added `scene_seq(W)` & `scene_seq_check(W)` splitting any single 8-word Sanskrit gerundial sentence into a 2-shot `[S_prior, S_main]` sequence sharing the same `kartṛ` (`3.4.21`), handling both subject-before-gerund and subject-after-gerund word orders, preserving neuter goals (`वनम्`), enforcing `1.4.21–22` agreement, and walling on duplicate gerunds or missing finite main verbs.
2. **[src/tour.hny](file:///home/kingchipo/AGDEV/honeyspeak/src/tour.hny) (127 lines):**
   - Added `tgf`/`tger` dynamically generating all 7 `tour` verb gerunds (`gatvā, dṛṣṭvā, rūḍhvā, bhūtvā, sthitvā, āgamya, avaruhya`) from `ktva`/`lyap`.
   - Added `tour_seq(W)` & `tour_seq_check(W)` compiling single Sanskrit gerundial sentences into 2-shot 3D tours inheriting 1st-person camera eye or 3rd-person world/sun actor across both shots and feeding directly into `tour3d_state` / `tour3d_rgb_hex`.

---

## 3. Twelve-Pattern Check (`MISTAKES.md`)
- **Zero fabricated Sanskrit forms:** All 17 `scene`/`tour` gerunds are derived live via Round 16's Pāṇinian `ktva`/`lyap` rules (`6.1.71`, `6.3.111`, `7.1.37`, `8.2.40`, `8.4.14`, `8.4.61`).
- **End-to-end 2D & 3D semantic propagation verified:** Swapping the prior gerund's goal (`वनम्` → `तडागम्` in 2D; `ग्रामम्` → `तडागम्` in 3D) changes the rendered Shot 1 RGB pixels, while Devanagari and IAST gerundial sentences produce byte-for-byte identical RGB hex planes on both shots in both 2D and 3D (`HE-1` / `HE-HGA-04`).
- **Zero regressions & boundary integrity:** Rounds 9–16 all re-verified 100% PASS; `--orders 12` verified across all 10 merged libraries (1,547 active lines); zero writes in `/home/kingchipo/HoneyDev/`; zero Python; all 17 pre-run `.pred.md` SHA-256 hashes (Rounds 1–17) verified `OK`.
