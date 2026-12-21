# Round 14 Pre-Run Predictions: Pāṇinian `luṅ` Aorist (All 7 Formations), `luṭ` Periphrastic Future & Multi-Clause 3D Tour Discourse

Date: 2026-12-20
Workspace: `/home/kingchipo/AGDEV/honeyspeak/` (all `/home/kingchipo/HoneyDev/` files untouched, read-only)

## 1. Read (before building)
- `src/unified/rupa_engine.hny` (`aug`, `cjoin`, `anit_rg`, `lrt`, `lit`, `gr`, `cbv`, `sat59`, `yv`, `cstem`)
- `src/speak.hny` (`VKL`, `VKLN`, `vkm`, `vkone`, `vkall`, `vkvak`)
- `src/tour.hny` (`TVN`, `TVR`, `tu_all`, `tour`, `tour_check`)
- `src/unified/tour3d.hny` (`tour3d_world`, `tour3d_state`, `tour3d_rgb_hex`)
- `src/scene.hny` (`sc_rel_eval`, `scene_rel`, `scene_rel_check`, `scene_when`)

## 2. Existing files extended (strictly inside `/home/kingchipo/AGDEV/honeyspeak/`)
- `src/unified/rupa_engine.hny`:
  - Add **`luṭ` periphrastic future** (`lut(r, g, v, k)`, `lut_caus(r, g, v, k)`, `lut_pas(r, g, k)`) implementing `3.1.33` `tās`, `2.4.85` `ḍā/rau/ras`, `7.4.50–52` (`tāsi`, `tādhve`, `tāhe`), `7.2.10` `anit_rg` from `DS`, `2.4.52` `as→bhū`, `6.1.58` `dṛś/sṛj`, and `cjoin`.
  - Add **`luṅ` aorist** (`lun(r, g, v, k)`, `lun_caus(r, g, v, k)`, `lun_pas(r, g, k)`) covering all **7 Pāṇinian formations** + `3.1.66` `ciṇ` passive 3sg:
    1. Root aorist (`2.4.77` `dā/dhā/sthā/pā/bhū`, `2.4.45` `i→gā`, `2.4.52` `as→bhū`, `2.4.80` `abhūvan`, `6.4.88` `abhūvam`);
    2. Thematic `a`-aorist (`3.1.52–59` `gam/śak/vac→voc/pat→papt/sic/muc/dṛś→darś/sṛ→sar/sad/āp/khyā/vid/puṣ/as(4)→asth`);
    3. Reduplicated `caṅ`-aorist (`3.1.48`, `7.4.93–94` `cur`, causatives `bhū/kṛ/gam/jan/pat/paṭh/sthā`, plus `śri/dru/sru`);
    4. `s`-aorist (`3.1.44`, `7.2.1`, `7.3.96`, `8.2.26–27`, `1.2.11–12`, `1.2.17`: active `nī/kṛ/hṛ/śru/ji/pac/dah/bhid/rudh/tyaj/yaj/vas`, middle `kṛ/nī/labh/dā`);
    5. `iṣ`-aorist (`3.1.44`+`7.2.35`, `7.2.3/7`, `8.2.28`, `8.3.78–79`: active `pū/lū/vad/car/paṭh/rakṣ/jīv/budh/grah`, middle `edh/sev/bhāṣ/mud/vṛt/jan/pū`);
    6. `siṣ`-aorist (`7.2.73` `yā/jñā/gai/nam/yam/ram`);
    7. `sa`-aorist (`3.1.45` purely structural `śal igupadhād anitaḥ ksaḥ`: `diś/dviṣ/duh/lih/guh/spṛś/kṛṣ/viś`);
    - Passive 3sg `ciṇ` (`3.1.66`, `7.3.32`: `akāri/abhāvi/adāyi/anāyi/agāmi/avāci/apāci/adarśi`).
- `src/speak.hny`: add `"लुट्"` (`luṭ`, mood `m = 6`) and `"लुङ्"` (`luṅ`, mood `m = 7`) to `VKL`/`VKLN`/`vp9`/`vkm`/`vkone`/`vkall` (8 of 10 Pāṇinian lakāras in `vkvak` with bilingual parity & duplicate-lakāra refusal).
- `src/tour.hny`: add multi-clause 3D tour discourse `tour_rel(W1, W2)`, `tour_rel_check(W1, W2)` (resolving relative-correlative pronouns across clauses for **goal** `तम्/ताम्/तत्/तौ/तान्`, **place** `तत्र`, **source** `ततः/तस्मात्`, and **actor** `सः/सा/तत्/तौ/ते` with `1.4.21–22` agreement & missing-antecedent walls), and `tour_when(W1, W2)` (`यदा...तदा`), feeding directly into `tour3d_state` / `tour3d_rgb_hex`.

## 3. Predictions (committed before implementing or running)
- **P14.1 (`luṭ` periphrastic future — 38/38 forms):**
  - 20 distinct roots (`bhavitā`, `paṭhitā`, `edhitā`, `corayitā`, `bhāvayitā`, `netā`, `kartā`, `śrotā`, `jetā`, `dātā`, `vaktā`, `boddhā`, `dagdhā`, `labdhā`, `draṣṭā`, `sraṣṭā`, `yaṣṭā`, `tyaktā`, `gantā`, `hantā`) + full 9-ending active `bhū` (`bhavitā..bhavitāsmaḥ`) + full 9-ending middle `edh` (`edhitā..edhitāsmahe`, testing `7.4.50` `edhitādhve` & `7.4.52` `edhitāhe`) = **38/38 PASS**.
- **P14.2 (`luṅ` aorist across all 7 Pāṇinian formations + `ciṇ` passive + full 9-ending paradigms — 90/90 forms):**
  - Root aorist (14): `adāt, aduḥ, adhāt, asthāt, apāt, agāt` + full 9-ending `bhū` (`abhūt..abhūma`, incl. `abhūvan`, `abhūvam`) (actually 6 + 9 = 15).
  - `a`-aorist (14): `agamat, agaman, aśakat, avocat, avocan, avocata, apaptat, asicat, amucat, adarśat, asarat, asadat, āpat, āsthat`.
  - `caṅ`-aorist (11): `acūcurat, acūcuran, abībhavat, acīkarat, ajīgamat, ajījanat, apīpatat, apīpaṭhat, atiṣṭhipat, aśiśriyat, adudruvat`.
  - `s`-aorist (24): active `anaiṣīt, anaiṣṭām, anaiṣuḥ, akārṣīt, akārṣṭām, akārṣuḥ, ahārṣīt, aśrauṣīt, ajaiṣīt, apākṣīt, adhākṣīt, abhaitsīt, arautsīt, atyākṣīt, ayākṣīt, avātsīt` (16) + middle `akṛta, akṛṣata, aneṣṭa, aneṣata, alabdha, alapsata, adita, adiṣata` (8).
  - `iṣ`-aorist (15): active `apāvīt, alāvīt, avādīt, acārīt, apaṭhīt, apaṭhiṣuḥ, arakṣīt, ajīvīt, abodhīt, agrahīt` (10) + middle `aidhiṣṭa, aidhiḍhvam, aseviṣṭa, abhāṣiṣṭa, ajaniṣṭa` (5).
  - `siṣ`-aorist (7): `ayāsīt, ayāsiṣuḥ, ajñāsīt, agāsīt, anaṃsīt, ayaṃsīt, araṃsīt`.
  - `sa`-aorist (10): `adikṣat, adikṣan, adikṣata, advikṣat, adhukṣat, alikṣat, aghukṣat, aspṛkṣat, akṛkṣat, avikṣat`.
  - `ciṇ` passive 3sg (8): `akāri, abhāvi, adāyi, anāyi, agāmi, avāci, apāci, adarśi`.
  - Total `luṅ` checks = `15 + 14 + 11 + 24 + 15 + 7 + 10 + 8 = 104/104 PASS`.
- **P14.3 (Bilingual `vkvak` `"लुट्"` & `"लुङ्"` + duplicate-lakāra refusal):**
  - `vkvak` with `"लुट्"`/`"luṭ"` (`कृ`→`कर्ता`, `भू`→`भविता`) and `"लुङ्"`/`"luṅ"` (`कृ`→`अकार्षीत्`, `भू`→`अभूत्`, `दिश्`→`अदिक्षत्`) match across Devanagari & IAST; duplicate `["भू", "लुट्", "लुङ्", ...]` refused.
- **P14.4 (Multi-clause 3D discourse `tour_rel` & `tour_when` → `tour3d_rgb_hex` 320×180 RGB script invariance + 3 planted faults):**
  - Target anaphora (`यः देवालयः ग्रामे अस्ति` + `तम् अहम् गच्छामि` → `goal = 6 devālaya`), locative anaphora (`तत्र अहम् तिष्ठामि` → `place = 6`), ablative anaphora (`तस्मात् अहम् ग्रामम् अवरोहामि` → `start = 3, goal = 5`), subject anaphora (`यः सूर्यः द्वीपे अस्ति` + `सः अस्तम् गच्छति` → `actor = 11 sūrya, goal = 12 asta`), and temporal `tour_when` (`यदा अहम् पर्वतम् रोहामि` + `तदा सूर्यः अस्तम् गच्छति`).
  - Devanagari and IAST multi-clause 3D tour inputs produce **byte-for-byte identical 115,201-byte R, G, B 320×180 ray-marched hex planes** (`HE-1` / `HE-HGA-04`).
  - **3 planted faults caught:** (1) correlative nominative number mismatch (`ते अस्तम् गच्छति`) walls in `tour_rel_check`; (2) missing antecedent in `W1` walls in `tour_rel_check`; (3) swapping `W1`'s antecedent (`देवालयः` → `तडागः`) while keeping `W2` (`तम् अहम् गच्छामि`) unchanged changes the rendered 320×180 3D RGB pixels of shot 2!
- **P14.5 (Zero regressions across Rounds 9–13 + `--orders 12` invariance across all 10 merged libraries):**
  - Rounds 9, 10, 11, 12, and 13 all remain 100% PASS; `--orders 12` across all 10 merged libraries passes cleanly.
