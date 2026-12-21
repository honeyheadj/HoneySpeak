# Round 12 Pre-Run Predictions: Layer 2 Verb Expansion (`lṛṭ` Simple Future & Class-3 Consonant Roots)

Date: 2026-12-20
Workspace: `/home/kingchipo/AGDEV/honeyspeak/` (all `/home/kingchipo/HoneyDev/` files untouched, read-only)

## 1. Read (before building)
- `src/unified/rupa_engine.hny` (`SLPT`, `c3`, `abh`, `ab2`, `hi3`, `ic68`, `cjn`, `cjoin`, `xs`, `built`, `pform`, `mform`, `cstem`, `paricaya`, `DS`).
- `src/speak.hny` (`VKL`, `VKLN`, `vkm`, `vkone`, `vkall`, `vkvak`).
- `src/vcheck.hny` (`SXT`, `vreal`).
- Design probes `fuzz/r12_design_probe.hny` & `fuzz/r12_design_probe2.hny`:
  - Confirmed Dhātupāṭha `DS` encodes Pāṇini `7.2.10` root-vowel `anudātta` as code `61` immediately preceded by a vowel `< 14` (distinct from `it`-marker `60, 61, 61` in `"eDa~\\"`).
  - Confirmed `cjoin` yields `nenekti`, `neniktaḥ`, `nenigdhi`, `veveṣṭi`, `vevekṣi`, and revealed `xs` missed `ṣ (44)` before voiced stop `dh` (`8.2.39`/`8.4.53` → `ḍ`, needed for `veviḍḍhi`/`dviḍḍhi`).

## 2. Existing files extended (strictly inside `/home/kingchipo/AGDEV/honeyspeak/`)
- `src/unified/rupa_engine.hny`:
  - Fix `xs(x, y)` in `cjn` so `ṣ` (`44`) before voiced stop (`vst(y)`) becomes `ḍ` (`26`, Pāṇini `8.2.39`/`8.4.53`: `veviḍḍhi`, `dviḍḍhi`).
  - Complete class-3 consonant-final roots (`7.4.75` `nijāṃ trayāṇāṃ guṇaḥ ślau` for `nij`/`vij`/`viṣ`, `cjoin` in `c3b`/`c3m`/`hi3`, `6.1.68` in `ic68`/`ss`, and `built(r, 3) = 1` for all 10 classes / all 2,229 roots).
  - Add Pāṇinian simple future `lṛṭ` (`lrt(r, g, v, k)`, `lrt_caus(r, g, v, k)`): `3.1.33` `-sya-`, `7.2.10` `anit_rg(r, g)` read directly from `DS`, `7.2.35` `iṭ`, `7.2.58` `gam` active `iṭ`, `7.2.70` `ṛ`/`han` `iṭ`, `2.4.52` `as→bhū`, `6.1.45` `ec→ā`, `6.1.58` `dṛś→draś`/`sṛj→sraj`, `7.4.49` `vas→vat`, `7.3.84/86` `guṇa`, `8.3.59` `ṣatva`, and `cjoin`.
- `src/speak.hny`: add `"लृट्"` (`lṛṭ`) to `VKL`/`VKLN`/`vkm`/`vkone` (Devanagari & IAST bilingual).

## 3. Predictions (committed before implementing or running)
- **P12.1 (Class-3 consonant-final roots — 18/18 forms + `paricaya` reverse-analysis round-trip):**
  - `nij` (`g=3`): `nenekti`, `neniktaḥ`, `nenijati`, `nenekṣi`, `nenejmi`, `nenikte`, `nenigdhi` (imp 2sg), `anenek` (impf 3sg).
  - `vij` (`g=3`): `vevekti`, `veviktaḥ`, `vevijati`, `avevek`.
  - `viṣ` (`g=3`): `veveṣṭi`, `veviṣṭaḥ`, `veviṣati`, `vevekṣi`, `veviḍḍhi` (imp 2sg, testing `xs` `ṣ→ḍ` fix!), `aveveṭ` (impf 3sg).
  - `paricaya` reverse-analysis recovers `निज्`, `विज्`, and `विष्` (`जुहोत्यादिः`) from `"नेनेक्ति"`, `"वेवेक्ति"`, and `"वेवेष्टि"` (`readings >= 1` and contains expected root!).
- **P12.2 (Pāṇinian `lṛṭ` simple future — 30/30 textbook forms across `seṭ`, `aniṭ`, `7.2.58`, `7.2.70`, `2.4.52`, `6.1.58`, `7.4.49`, Grassmann `8.2.37`, class-10 & causative):**
  - `seṭ` (9): `bhaviṣyati`, `paṭhiṣyati`, `lekhiṣyati`, `vadiṣyati`, `cariṣyati`, `patiṣyati`, `edhiṣyate`, `corayiṣyati` (class 10), `bhāvayiṣyati` (causative).
  - `7.2.58` / `7.2.70` / `2.4.52` (5): `gamiṣyati`, `kariṣyati`, `bhariṣyati`, `haniṣyati`, `bhaviṣyati` (from `as` class 2).
  - `aniṭ` vowel-final (8): `neṣyati`, `jeṣyati`, `śroṣyati`, `pāsyati`, `sthāsyati`, `dāsyati`, `dhāsyati`, `jñāsyati` (class 9).
  - `aniṭ` consonant-final with `cjoin` (12): `vakṣyati` (`vac`), `pakṣyati` (`pac`), `tyakṣyati` (`tyaj`), `mokṣyati` (`muc`), `yokṣyati` (`yuj`), `bhetsyati` (`bhid`), `chetsyati` (`chid`), `rotsyati` (`rudh`), `bhotsyate` (`budh` class 4), `dhakṣyati` (`dah`), `lapsyate` (`labh`), `drakṣyati` (`dṛś`), `srakṣyati` (`sṛj`), `vatsyati` (`vas`), `naṃsyati` (`nam`).
  - Full 9-ending active conjugation check for `bhū` (`bhaviṣyati .. bhaviṣyāmaḥ`) and middle for `labh` (`lapsyate .. lapsyāmahe`) = **18/18 PASS**.
- **P12.3 (Bilingual `vkvak` `"लृट्"` / `"lṛṭ"` + 2 planted faults):**
  - `vkvak(["भू", "भ्वादिः", "लृट्", "प्रथमपुरुषः", "एकवचनम्", ...]) == vkvak(["bhū", "bhvādiḥ", "lṛṭ", "prathamapuruṣaḥ", "ekavacanam", ...])` and emits `भविष्यति`; same for `दृश्` → `द्रक्ष्यति` and `कृ` (तनादिः) → `करिष्यति`.
  - Planted faults: `vkvak` still refuses duplicate lakāras (`["भू", "लट्", "लृट्", ...]`), and `pform("nij", 3, 0, 0) != fromiast("ninejti")`.
- **P12.4 (Zero regressions across Rounds 9, 10, 11 + `--orders 12` invariance across all 10 merged libraries):**
  - Rounds 9, 10, and 11 suites continue to pass 100% unchanged.
  - `--orders 12` on the full 10-library stack + Round 12 suite produces identical answers across all 12 shuffled orders.
