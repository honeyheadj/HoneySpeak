# Round 13 Pre-Run Predictions: Pāṇinian `liṭ` Perfect Tense & Layer 4 Multi-Clause Discourse

Date: 2026-12-20
Workspace: `/home/kingchipo/AGDEV/honeyspeak/` (all `/home/kingchipo/HoneyDev/` files untouched, read-only)

## 1. Read (before building)
- `src/unified/rupa_engine.hny` (`abh`, `ab2`, `vrv`, `vrd`, `cstem`, `lrt`, `anit_rg`, `cjoin`, `K15`, `DS`)
- `src/speak.hny` (`VKL`, `VKLN`, `vkm`, `vkone`, `vkall`, `vkvak`)
- `src/scene.hny` (`SCN`, `SCG`, `sc_all`, `scene`, `scene_check`, `scsay`)

## 2. Existing files extended (strictly inside `/home/kingchipo/AGDEV/honeyspeak/`)
- `src/unified/rupa_engine.hny`: add Pāṇinian `liṭ` perfect tense (`lit(r, g, v, k)`, `lit_caus(r, g, v, k)`, `lit_pas(r, g, k)`) implementing `3.2.115` `parokṣe liṭ`, `3.4.81–82` active/middle endings, `6.1.8` reduplication (`abh_lit`), `6.1.17` samprasāraṇa (`vac/vad/vas/vah/yaj/svap/grah`), `6.4.88` `bhuvo vuk` (`babhūva`), `6.4.98` `gam/han/jan/khan` syncope (`jagmuḥ`/`jaghnuḥ`/`jajñire`), `6.4.120` `e`-replacement (`pecuḥ`/`petuḥ`/`lebhe`/`mene`/`nemuḥ`/`yemuḥ`/`śekuḥ`/`reme`), `7.1.34` `āta au` (`dadau`/`tasthau`/`papau`/`jajñau`), `7.2.13` `kṛ/sṛ/bhṛ/vṛ/stu/dru/sru/śru` `aniṭ` before `va/ma`, `7.2.115–116` vṛddhi, `7.3.55` `han→gh` (`jaghāna`), `7.3.57` `ji→g` (`jigāya`), `8.3.59`/`8.3.61` `ṣatva` (`ūṣuḥ`/`suṣvāpa`/`tuṣṭāva`), and `3.1.35–36` periphrastic `ām + āsa` (`corayāmāsa`, `bhāvayāmāsa`, `edhāñcakre`).
- `src/speak.hny`: add `"लिट्"` (`liṭ`, mood `m = 5`) to `VKL`/`VKLN`/`vkm`/`vkone`/`vkall` with Devanagari/IAST bilingual parity.
- `src/scene.hny`: add Layer 4 multi-clause discourse parsers `scene_rel(W1, W2)` / `scene_rel_check(W1, W2)` (relative-correlative anaphora `यः...सः...`, `या...सा...`, `यत्...तत्...`, `यौ...तौ...` with pronoun-verb number agreement check) and `scene_when(W1, W2)` (temporal `यदा...तदा...` clauses) feeding directly into Layer 5 `film_state` / `film_rgb_hex`.

## 3. Predictions (committed before implementing or running)
- **P13.1 (Pāṇinian `liṭ` perfect tense — 42/42 classical forms + full 9-ending active `kṛ` & middle `labh`):**
  - Vowel-final & `7.1.34`/`6.4.88`/`7.3.57`: `babhūva`, `babhūvatuḥ`, `babhūvuḥ`; `cakāra`, `cakratuḥ`, `cakruḥ`, `cakre`; `dadau`, `dadatuḥ`, `daduḥ`, `dade`; `tasthau`, `papau`, `jajñau`; `nināya`, `ninyuḥ`, `ninye`; `śuśrāva`, `śuśruvuḥ`; `jigāya`, `jigyuḥ`; `tuṣṭāva`, `tuṣṭuvuḥ`; `babhāra`.
  - `6.4.120` `e`-replacement & `6.4.98` syncope: `papāca`/`pecuḥ`/`pece`, `papāta`/`petuḥ`, `lebhe`/`lebhire`, `mene`/`menire`, `nanāma`/`nemuḥ`, `jagāma`/`jagmuḥ`, `jaghāna`/`jaghnuḥ`, `dadarśa`/`dadṛśuḥ`.
  - `6.1.17` samprasāraṇa, vowel-initial & `3.1.35–36` periphrastic: `uvāca`/`ūcuḥ`, `uvāda`/`ūduḥ`, `uvāsa`/`ūṣuḥ`, `iyāja`/`ījuḥ`, `suṣvāpa`/`suṣupuḥ`, `jagrāha`/`jagṛhuḥ`, `āsa`/`āsuḥ`, `corayāmāsa` (class 10), `bhāvayāmāsa` (causative `bhū`), `edhāñcakre` (`edh`).
  - Full 9-ending active `kṛ` (`cakāra, cakratuḥ, cakruḥ, cakartha, cakrathuḥ, cakra, cakāra, cakṛva, cakṛma` — testing `7.2.13` `aniṭ` `cakṛva`/`cakṛma`!) & 9-ending middle `labh` (`lebhe, lebhāte, lebhire, lebhiṣe, lebhāthe, lebhiḍhve/lebhidhve, lebhe, lebhivahe, lebhimahe`) = **18/18 PASS**.
- **P13.2 (Bilingual `vkvak` `"लिट्"` / `"lṛṭ"` + duplicate-lakāra refusal):**
  - `vkvak(["कृ", "तनादिः", "लिट्", "प्रथमपुरुषः", "एकवचनम्", ...])` matches IAST and emits `चकार`; same for `भू`→`बभूव` and `गम्`→`जगाम`; duplicate `["भू", "लिट्", "लृट्", ...]` refused.
- **P13.3 (Layer 4 multi-clause discourse `scene_rel` & `scene_when` → Layer 5 480×270 RGB script invariance + 3 planted faults):**
  - `scene_rel(["यः", "मुनिः", "वने", "तिष्ठति", ...], ["सः", "ग्रामम्", "आगच्छति", ...])` resolves `सः → मुनिः (ID 18, sg)`, identically in Devanagari & IAST.
  - `scene_rel(["या", "सीता", "नद्याम्", "तिष्ठति", ...], ["सा", "ग्रामम्", "आगच्छति", ...])` resolves `सा → सीता (ID 16, sg)`.
  - `scene_rel(["यौ", "रामौ", "वनात्", "आगच्छतः", ...], ["तौ", "ग्रामम्", "गच्छतः", ...])` resolves `तौ → रामौ (ID 8, du)`.
  - `scene_when(["यदा", "सूर्यः", "पर्वतात्", "उत्तिष्ठति", ...], ["तदा", "मुनिः", "ग्रामम्", "आगच्छति", ...])` produces `[S1, S2]` rendering **byte-for-byte identical 259,201-byte R/G/B 480×270 hex planes** from Devanagari vs IAST!
  - **3 planted faults caught:** (1) correlative pronoun-verb number mismatch (`ते` pl + `गच्छति` sg) walls in `scene_rel_check`; (2) missing antecedent in `W1` walls in `scene_rel_check`; (3) changing `W1`'s antecedent (`मुनिः` → `हंसः`) changes the rendered 480×270 RGB frame of `W2` (proving anaphora flows into pixels!).
- **P13.4 (Zero regressions across Rounds 9–12 + `--orders 12` invariance across all 10 merged libraries):**
  - Rounds 9, 10, 11, and 12 suites remain 100% PASS; `--orders 12` across all 10 merged libraries passes cleanly.
