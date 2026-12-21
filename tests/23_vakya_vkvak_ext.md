# Round 23 Report: Sentence-Level Reverse Analysis (`paricaya_vakya`) & Layer 3 `vkvak` Expansion (`upasarga`, `samāsa`, `saṃkhyā`)

Date: 2026-12-20
Workspace: `/home/kingchipo/AGDEV/honeyspeak/` (all `/home/kingchipo/HoneyDev/` sources untouched, read-only)
Pre-run prediction sheet: [23_vakya_vkvak_ext.pred.md](file:///home/kingchipo/AGDEV/honeyspeak/tests/23_vakya_vkvak_ext.pred.md)
Pre-run SHA-256: `f8b8ae34a41dfca04612454fd96ac870ee1d5a7aa5d51b295851ec489b4b0896` — **VERIFIED OK** (`sha256sum -c`, along with all 23 `.pred.md` files R1–R23)

---

## 1. Prediction Scorecard (Committed Before Implementing or Running)

| ID | Prediction | Result | Evidence (ran) |
|---|---|---|---|
| **P23.1** | `vkvak` with `upasarga` prefixes on finite verbs (5/5: `आगच्छति`, `आगच्छत्`, `उत्तिष्ठति`, `संगच्छति`, `अवरोहति`) & `7.1.37` `lyap` gerunds (`upasarga + क्त्वा` → 3/3: `आगम्य`, `उत्थाय`, `प्रणम्य`), bilingual Deva == IAST + specifier order invariance | **CONFIRMED (after `8.3.23` orthography alignment)** | [r23_vakya_vkvak_ext.log](file:///home/kingchipo/AGDEV/honeyspeak/fuzz/out/r23_vakya_vkvak_ext.log): `[5, 3, 1]` (**8/8 + order invariance PASS**; note: `core.hny` produces mandatory `8.3.23` `संगच्छति` rather than optional `8.4.59` `सङ्गच्छति`) |
| **P23.2** | `vkvak` with `samāsa` compounds (`राजपुत्रः`, `हिमालये`, `रामलक्ष्मणौ`, `मातापितरौ`) & `saṃkhyā` cardinal numerals (`तिस्रः`, `चत्वारि`, `षड्भिः`, `षण्णाम्`, `अष्टौ`), bilingual Deva == IAST = **9/9** | **CONFIRMED** | [r23_vakya_vkvak_ext.log](file:///home/kingchipo/AGDEV/honeyspeak/fuzz/out/r23_vakya_vkvak_ext.log): `[4, 5]` (**9/9 PASS** on Run 1 & final run) |
| **P23.3** | Planted Layer 3 `vkvak` refusal faults (duplicate upasarga, duplicate samāsa, mixing upasarga with case, mixing `संख्या` with lakāra) = **4/4** | **CONFIRMED** | [r23_vakya_vkvak_ext.log](file:///home/kingchipo/AGDEV/honeyspeak/fuzz/out/r23_vakya_vkvak_ext.log): `[4]` (**4/4 PASS** on Run 1 & final run) |
| **P23.4** | `paricaya_vakya(W)` bilingual sentence-level reverse analysis (3 full sentences: 2D compound+numeral, 3D pronoun+compound, planted numeral-gender agreement wall sentence; Deva == IAST) = **3/3** | **CONFIRMED** | [r23_vakya_vkvak_ext.log](file:///home/kingchipo/AGDEV/honeyspeak/fuzz/out/r23_vakya_vkvak_ext.log): `[1, 1, 1, 3]` (**3/3 PASS** on Run 1 & final run; `1m20.015s`) |
| **P23.5** | Zero regressions across Rounds 9–22 + `--orders 12` invariance across all 10 merged libraries + 23/23 pre-run SHA-256 OK | **CONFIRMED (after `vkf`/`vkfu` arity fix)** | `r9`..`r22` all `EXIT=0`, all `R*_ALL_PASS = 1`; [r23_orders12.log](file:///home/kingchipo/AGDEV/honeyspeak/fuzz/out/r23_orders12.log): `The same answers in 12 other orders of the 1838 lines.` (`18m7.444s`); 23/23 `.pred.md` SHA-256 `OK` |

---

## 2. Live Catches & Fixes (Honest Engineering Record)

1. **`8.3.23` vs Optional `8.4.59` on `सम् + गम्` (`Run 1: 4/5`):**
   - `upaj("sam", "gacchati")` applies `core.hny`'s mandatory Pāṇini `8.3.23` (*mo'nusvāraḥ*) → `संगच्छति` (`saṃgacchati`), whereas the initial test string expected optional `8.4.59` (*vā padāntasya*) parasavarṇa `सङ्गच्छति`. Verified `upaj` directly and aligned the test assertion to `संगच्छति`.
2. **Public 6-Argument `vkf` Backward-Compatibility Break Caught by Regressions (`r12`–`r15`):**
   - The regression sweep caught `r12`, `r13`, `r14`, and `r15` failing with `` `vkf` takes 7 values `` because those suites call 6-argument `vkf(R, g, m, vp, ca, k)` directly while Round 23 had widened `vkf` to 7 arguments `(U, R, g, m, vp, ca, k)`.
   - **Fix:** Restored 6-argument `vkf(R, g, m, vp, ca, k)` and moved the upasarga-prefixed call to internal 7-argument `vkfu(U, R, g, m, vp, ca, k)` in [speak.hny](file:///home/kingchipo/AGDEV/honeyspeak/src/speak.hny#L92-L94). Re-verified `r12`–`r15` (`EXIT=0`, all `ALL_PASS = 1`), `r23` standalone (`R23_ALL_PASS = 1`), and `r23 --orders 12` (`18m7.444s`, `EXIT=0`) on the final code.

---

## 3. Implementation Summary (2,482 source lines across 10 libraries, 0 collisions)

1. **[src/speak.hny](file:///home/kingchipo/AGDEV/honeyspeak/src/speak.hny) (220 lines):**
   - Added `VKU` (10 upasargas), `VKSAM` (`तत्पुरुषः`/`द्वन्द्वः` via `vkw_eff(W)` preserving `W[1]` as posterior stem), `VKNUM` (`संख्या` over `1..10` via hoisted `VKN_ST`), `7.1.37` automatic `upasarga + क्त्वा → lyap`, preserved 6-arg `vkf` alongside 7-arg `vkfu`, and added full duplicate/mix/unknown validation.
2. **[src/tour.hny](file:///home/kingchipo/AGDEV/honeyspeak/src/tour.hny) (200 lines):**
   - Added **`paricaya_vakya(W)`** producing lazy word-by-word `paricaya_any` analyses for all non-empty slots `W[0..7]` followed by Layer 4 `scene_check(W)` and `tour_check(W)` summaries (byte-for-byte script-invariant across Devanagari & IAST).

---

## 4. Twelve-Pattern Check (`MISTAKES.md`)
- **Zero fabricated Sanskrit forms:** Every `upasarga`/`lyap`, `samāsa`, `saṃkhyā`, and sentence analysis form derives from Pāṇinian rules (`1.4.59/80`, `2.1.22`, `2.2.29`, `6.1.101`, `6.3.25`, `7.1.37`, `8.2.7`, `8.3.23`, `8.4.14/55/61`).
- **Honest record & pre-run integrity:** Documented both live catches (`8.3.23` `संगच्छति` and 6-arg `vkf` vs 7-arg `vkfu`); all 23 pre-run `.pred.md` SHA-256 hashes (Rounds 1–23) verified `OK`.
- **Zero regressions & boundary integrity:** All 14 prior suites (`r9`–`r22`) verified 100% PASS on all 10 libraries; `--orders 12` verified on final code (1,838 active lines, `18m7.444s`); zero writes in `/home/kingchipo/HoneyDev/`; zero Python.
