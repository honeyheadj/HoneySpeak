# Round 15 Pre-Run Predictions: Completing All 10 Pāṇinian Classical Lakāras (`āśīrliṅ` + `lṛṅ`) & Multi-Lakāra Reverse Analysis (`paricaya_all`)

Date: 2026-12-20
Workspace: `/home/kingchipo/AGDEV/honeyspeak/` (all `/home/kingchipo/HoneyDev/` files untouched, read-only)

## 1. Read (before building)
- `src/unified/rupa_engine.hny` (`pst`, `K15`, `K66`, `lrt_st`, `aug`, `thm`, `cjoin`, `anit_rg`, `paricaya`, `propose`, `fs`)
- `src/speak.hny` (`VKL`, `VKLN`, `vp9`, `vp10`, `vkm`, `vkone`, `vkall`, `vkvak`)

## 2. Existing files extended (strictly inside `/home/kingchipo/AGDEV/honeyspeak/`)
- `src/unified/rupa_engine.hny`:
  - Add **`lṛṅ` conditional** (`lrn(r, g, v, k)`, `lrn_caus(r, g, v, k)`, `lrn_pas(r, g, k)`) — Lakāra #9 of 10 (`3.3.139`: `aug` + `lrt_st` + `thm(..., 3, v, k)`).
  - Add **`āśīrliṅ` benedictive** (`asl(r, g, v, k)`, `asl_caus(r, g, v, k)`, `asl_pas(r, g, k)`) — Lakāra #10 of 10 (`3.4.102–107` `yāsuṭ`/`sīyuṭ`/`suṭ`, `3.4.104` `kidāśiṣi`, `6.4.67` `er liṅi` `deyāt/dheyāt/stheyāt/peyāt`, `2.4.42` `han→vadhyāt`, `2.4.52` `as→bhūyāt`, `6.1.15–16` samprasāraṇa `ucyāt/ijyāt/gṛhyāt/uṣyāt`, `7.4.25` `jīyāt/śrūyāt`, `7.4.28–29` `kriyāt/smaryāt`, middle `bhaviṣīṣṭa/kṛṣīṣṭa/dāsīṣṭa/neṣīṣṭa/lapsīṣṭa/edhiṣīṣṭa` with `8.3.59`/`8.3.78–79`).
  - Add **multi-lakāra reverse morphological analyzer `paricaya_all(t)`** (accepting Devanagari & IAST via `fromany(t)`), extending `propose` + forward verification across all 10 classical lakāras (`laṭ`, `vidhiliṅ`, `loṭ`, `laṅ`, `lṛṭ`, `liṭ`, `luṭ`, `luṅ`, `āśīrliṅ`, `lṛṅ`), while preserving existing `paricaya(t)` unchanged.
- `src/speak.hny`:
  - Add `"आशीर्लिङ्"` (`āśīrliṅ`, mood `m = 8`) and `"लृङ्"` (`lṛṅ`, mood `m = 9`) to `VKL`/`VKLN`/`vp11`/`vkm`/`vkone`/`vkall` — completing **10/10 classical Pāṇinian lakāras** in bilingual `vkvak`.

## 3. Predictions (committed before implementing or running)
- **P15.1 (`lṛṅ` conditional — 30/30 forms):**
  - 12 distinct roots (`abhaviṣyat`, `akariṣyat`, `akariṣyata`, `agamiṣyat`, `adrakṣyat`, `aneṣyat`, `avakṣyat`, `adhakṣyat`, `aidhiṣyata`, `āpsyat`, `acorayiṣyat`, `abhāvayiṣyat`) + full 9-ending active `bhū` (`abhaviṣyat..abhaviṣyāma`) + full 9-ending middle `labh` (`alapsyata..alapsyāmahi`) = **30/30 PASS**.
- **P15.2 (`āśīrliṅ` benedictive — 54/54 forms):**
  - Active 22 distinct roots (`bhūyāt`, `kriyāt`, `smaryāt`, `deyāt`, `dheyāt`, `stheyāt`, `peyāt`, `yāyāt`, `jīyāt`, `nīyāt`, `śrūyāt`, `stūyāt`, `pūyāt`, `ucyāt`, `supyāt`, `ijyāt`, `gṛhyāt`, `uṣyāt`, `gamyāt`, `vadhyāt`, `coryāt`, `bhāvyāt`) + full 9-ending active `bhū` (`bhūyāt..bhūyāsma`) = 31.
  - Middle 14 distinct roots (`bhaviṣīṣṭa`, `edhiṣīṣṭa`, `edhiṣīḍhvam`, `seviṣīṣṭa`, `janiṣīṣṭa`, `corayiṣīṣṭa`, `bhāvayiṣīṣṭa`, `kṛṣīṣṭa`, `kṛṣīḍhvam`, `dāsīṣṭa`, `neṣīṣṭa`, `lapsīṣṭa`, `pakṣīṣṭa`, `dikṣīṣṭa`) + full 9-ending middle `bhū` (`bhaviṣīṣṭa..bhaviṣīmahi`) = 23.
  - Total `āśīrliṅ` = **54/54 PASS**.
- **P15.3 (All 10/10 classical lakāras in bilingual `vkvak` + duplicate-lakāra refusal):**
  - `vkvak` with `"आशीर्लिङ्"`/`"āśīrliṅ"` (`भू`→`भूयात्`, `दा`→`देयात्`, `कृ`→`क्रियात्`) and `"लृङ्"`/`"lṛṅ"` (`भू`→`अभविष्यत्`, `दृश्`→`अद्रक्ष्यत्`) match across Devanagari & IAST; all 10 lakāras of `भू` 3sg active (`भवति`, `भवेत्`, `भवतु`, `अभवत्`, `भविष्यति`, `बभूव`, `भविता`, `अभूत्`, `भूयात्`, `अभविष्यत्`) verified via `vkf`; duplicate `["भू", "आशीर्लिङ्", "लृङ्", ...]` refused.
- **P15.4 (Multi-lakāra reverse analysis `paricaya_all` across all 10 lakāras + bilingual parity + 2 planted faults):**
  - `paricaya_all` recovers exact root, lakāra, and ending for 10 canonical forms spanning all 10 lakāras: `"भवति"` (`laṭ`), `"भवेत्"` (`vidhiliṅ`), `"भवतु"` (`loṭ`), `"अभवत्"` (`laṅ`), `"भविष्यति"` (`lṛṭ`), `"चकार"` (`liṭ`), `"कर्ता"` (`luṭ`), `"अकार्षीत्"` (`luṅ`), `"भूयात्"` (`āśīrliṅ`), `"अभविष्यत्"` (`lṛṅ`) + `"अदिक्षत्"` (`diś` `sa`-aorist) + `"अधुक्षत्"` (`duh` Grassmann `sa`-aorist) = **12/12 PASS**.
  - Bilingual parity: `paricaya_all("अकार्षीत्") == paricaya_all("akārṣīt")` and `paricaya_all("चकार") == paricaya_all("cakāra")`.
  - **2 planted faults caught:** (1) non-word `"अखगत्"` returns `"readings 0\n"` (zero false positives); (2) wrong lakāra expectation (`paricaya_all("अकार्षीत्")` contains `"लुङ्"` and NOT `"लट्"`).
- **P15.5 (Zero regressions across Rounds 9–14 + `--orders 12` invariance across all 10 merged libraries):**
  - Rounds 9, 10, 11, 12, 13, and 14 all remain 100% PASS; `--orders 12` across all 10 merged libraries passes cleanly.
