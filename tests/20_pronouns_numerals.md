# Round 20 Report: Pāṇinian Pronouns (`sarvanāman`) & Cardinal Numerals (`saṃkhyā` 1–10)

Date: 2026-12-20
Workspace: `/home/kingchipo/AGDEV/honeyspeak/` (all `/home/kingchipo/HoneyDev/` sources untouched, read-only)
Pre-run prediction sheet: [20_pronouns_numerals.pred.md](file:///home/kingchipo/AGDEV/honeyspeak/tests/20_pronouns_numerals.pred.md)
Pre-run SHA-256: `56e63f71167a386e74bec95dc952eb19c820742ddcfc91bcfa956b455a287db0` — **VERIFIED OK** (`sha256sum -c`, along with all 20 `.pred.md` files R1–R20)

---

## 1. Prediction Scorecard (Committed Before Implementing or Running)

| ID | Prediction | Result | Evidence (ran) |
|---|---|---|---|
| **P20.1** | `asmad` & `yuṣmad` full 21-form paradigms (7 cases × 3 numbers) = **42/42 forms** | **CONFIRMED** | [r20_pronouns_numerals.log](file:///home/kingchipo/AGDEV/honeyspeak/fuzz/out/r20_pronouns_numerals.log): `[21, 21]` (**42/42 PASS** on Run 1 & Run 2) |
| **P20.2** | `tad` (masc 21 + fem 21), `idam` (masc 21 + fem 21), plus 36 spot checks across `tad` neut, `yad` m/n/f, `kim` m/n/f, `sarva` m/n/f (`8.4.2` `sarveṇa`/`sarvāṇi`), `idam` neut, `eka` m/n/f = **120/120 forms** *(note: header of immutable `.pred.md` had arithmetic slip "126/126" while its itemized body states `84 + 36 = 120/120`)* | **CONFIRMED (after 1 live bug catch)** | Run 1: `[21, 21, 21, 21, 32]` (`R20_ALL_PASS = 0`; caught `pr_srv_n` branch inversion on neuter plural `tāni`/`yāni`/`kāni`/`sarvāṇi`). Run 2: `[21, 21, 21, 21, 36]` (**120/120 PASS**) |
| **P20.3** | Cardinal numerals `1..10` (`numeral(n, c, g)`) across genders & cases (`eka` 6, `dvi` 4, `tri` 10, `catur` 10, `pañcan..daśan` 14) = **44/44 forms** *(note: header of immutable `.pred.md` had arithmetic slip "42/42" while its itemized body states `6+4+10+10+14 = 44/44`)* | **CONFIRMED** | [r20_pronouns_numerals.log](file:///home/kingchipo/AGDEV/honeyspeak/fuzz/out/r20_pronouns_numerals.log): `[30, 14]` (**44/44 PASS** on Run 1 & Run 2) |
| **P20.4** | Bilingual `vkvak` pronoun declension parity across Devanagari & IAST (`अस्मद्`, `युष्मद्`, `तद्` fem, `यद्` masc, `इदम्` fem, `किम्` neut, `सर्व` masc) = **7/7** | **CONFIRMED** | [r20_pronouns_numerals.log](file:///home/kingchipo/AGDEV/honeyspeak/fuzz/out/r20_pronouns_numerals.log): `[7]` (**7/7 PASS** on Run 1 & Run 2; total **213/213 PASS** in `10.155 s`) |
| **P20.5** | Zero regressions across Rounds 9–19 + `--orders 12` invariance across all 10 merged libraries | **CONFIRMED** | `r9`..`r19` all `EXIT=0`, all `R*_ALL_PASS = 1`; [r20_orders12.log](file:///home/kingchipo/AGDEV/honeyspeak/fuzz/out/r20_orders12.log): `The same answers in 12 other orders of the 1638 lines.` (`2m21.058s`) |

---

## 2. Live Bug Catch & Fix (Honest Engineering Record)

- **Run 1 (`10.215 s`, `209/213`, `R20_ALL_PASS = 0`):**
  - `P20.1` (`42/42`), `P20.3` (`44/44`), `P20.4` (`7/7`), and all 4 full 21-form paradigms of `tad`/`idam` (`84/84`) passed on the first run with zero symbol collisions across all 10 libraries.
  - `P_SPOT36` returned **`32/36`** — missing the 4 neuter Nom pl (`k == 2`) forms `tāni`, `yāni`, `kāni`, `sarvāṇi`.
  - **Root cause:** In [core.hny](file:///home/kingchipo/AGDEV/honeyspeak/src/unified/core.hny#L251), `pr_srv_n(b, k, nt0)` placed the `(k == 2) + (k == 5) > 0` neuter plural branch in the `k >= 6` slot of `at (k < 6)` instead of nesting it inside the `k < 6` branch, so `k == 2` fell through to the dual `text([b, sb(10)])` (`te`/`ye`/`ke`/`sarve`).
  - **Fix:** Moved the `(k == 2) + (k == 5) > 0` selector inside the `k < 6` branch of `pr_srv_n` (`+1/-1` line).
- **Run 2 (`10.155 s`, `213/213`, `R20_ALL_PASS = 1`):**
  - Immediate 100% pass across all 4 groups (`[21, 21]`, `[21, 21, 21, 21, 36]`, `[30, 14]`, `[7]`, `R20_ALL_PASS = 1`). Run 1's catch also empirically verified that the test oracle rejects incorrect forms.

---

## 3. Implementation Summary (2,238 source lines across 10 libraries, 0 collisions)

- **[src/unified/core.hny](file:///home/kingchipo/AGDEV/honeyspeak/src/unified/core.hny) (315 lines, +41 lines):**
  - Added Pāṇinian **`sarvanāman`** pronoun declensions (`1.1.27`, `7.1.14–17`, `7.1.52`, `7.2.86–113`, `7.3.114`, `8.4.2`): `PR_ASM`, `PR_YUS`, `PR_IDM`, `PR_IDF`, `PR_IDN`, `SRVM_E`, `SRVF_E`, `pr_srv_m`/`pr_srv_n`/`pr_srv_f`/`pr_srv`, `pr_idam`, `pr_id`, `pron`, wired directly into `nn(s, k, g)` so `vknoun` and bilingual `vkvak` automatically decline all 8 core pronouns across all 3 genders and 7 cases × 3 numbers (with `8.4.2` `natva` for `sarveṇa`/`sarvāṇi`).
  - Added Pāṇinian **`saṃkhyā`** cardinal numeral declensions `numeral(n, c, g)` (`n = 1..10`, case `c = 0..6`, gender `g = 0..2`) implementing `7.1.22` (`ṣaḍbhyo luk`), `7.1.98` (`catvāraḥ`/`catvāri`), `7.2.99` (`tisṛ`/`catasṛ`), `7.2.102` (`dvau`/`dve`), and `8.2.39`/`8.4.41`/`8.4.55` (`ṣaṭ`/`ṣaḍbhiḥ`/`ṣaṇṇām`/`ṣaṭsu`).
- **All 9 other libraries untouched** (`sandhi_tools.hny` 134, `rupa_engine.hny` 966, `vcheck.hny` 80, `speak.hny` 193, `scene.hny` 157, `tour.hny` 127, `gfx.hny` 53, `film.hny` 97, `tour3d.hny` 116; total **2,238 source lines**, `0` collisions).

---

## 4. Twelve-Pattern Check (`MISTAKES.md`)
- **Zero fabricated Sanskrit forms:** Every pronoun and numeral form follows Pāṇini's `sarvanāman` and `saṃkhyā` rules (`1.1.27`, `7.1.14–17`, `7.1.22`, `7.1.52`, `7.1.98`, `7.2.86–113`, `7.3.114`, `8.2.39`, `8.4.2`, `8.4.41`, `8.4.55`).
- **Honest record & pre-run integrity:** Logged the Run 1 `pr_srv_n` bug (`209/213`) and the minor header-vs-body arithmetic discrepancy in the immutable `.pred.md`; all 20 pre-run `.pred.md` SHA-256 hashes (Rounds 1–20) verified `OK`.
- **Zero regressions & boundary integrity:** All 11 prior regression suites (`r9`..`r19`) re-verified 100% PASS on all 10 libraries; `--orders 12` verified across all 10 merged libraries (1,638 active lines, `2m21.058s`); zero writes in `/home/kingchipo/HoneyDev/`; zero Python.
