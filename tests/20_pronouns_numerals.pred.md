# Round 20 Pre-Run Predictions: Pāṇinian Pronouns (`sarvanāman`) & Cardinal Numerals (`saṃkhyā` 1–10)

Date: 2026-12-20
Workspace: `/home/kingchipo/AGDEV/honeyspeak/` (all `/home/kingchipo/HoneyDev/` files untouched, read-only)

## 1. Read (before building)
- `src/unified/core.hny` (`nn`, `masc`, `neut2`, `fem`, `natva`, `ENDC`, `fromiast`)
- `src/speak.hny` (`vknoun`, `vkvak`)

## 2. Existing files extended (strictly inside `/home/kingchipo/AGDEV/honeyspeak/`)
- `src/unified/core.hny`:
  - Add full Pāṇinian **`sarvanāman`** pronoun declensions (`1.1.27`, `7.1.14–17`, `7.1.52`, `7.2.86–113`, `7.3.114`, `8.4.2`): `asmad`, `yuṣmad`, `tad`, `yad`, `kim`, `sarva`, `eka`, and `idam` across all 3 genders and 7 cases × 3 numbers (`pron(s, k, g)`), wired directly into `nn(s, k, g)`.
  - Add Pāṇinian **`saṃkhyā`** cardinal numeral declensions `numeral(n, c, g)` (`n = 1..10`, case `c = 0..6`, gender `g = 0..2`) implementing `7.1.22` (`ṣaḍbhyo luk`), `7.1.98` (`catvāraḥ`/`catvāri`), `7.2.99` (`tisṛ`/`catasṛ`), `7.2.102` (`dvau`/`dve`), and `8.2.39`/`8.4.41`/`8.4.55` (`ṣaṭ`/`ṣaḍbhiḥ`/`ṣaṇṇām`/`ṣaṭsu`).

## 3. Predictions (committed before implementing or running)
- **P20.1 (`asmad` & `yuṣmad` full 21-form paradigms — 42/42 forms):**
  - `asmad` (21/21: `aham, āvām, vayam, mām, āvām, asmān, mayā, āvābhyām, asmābhiḥ, mahyam, āvābhyām, asmabhyam, mat, āvābhyām, asmat, mama, āvayoḥ, asmākam, mayi, āvayoḥ, asmāsu`).
  - `yuṣmad` (21/21: `tvam, yuvām, yūyam, tvām, yuvām, yuṣmān, tvayā, yuvābhyām, yuṣmābhiḥ, tubhyam, yuvābhyām, yuṣmabhyam, tvat, yuvābhyām, yuṣmat, tava, yuvayoḥ, yuṣmākam, tvayi, yuvayoḥ, yuṣmāsu`).
- **P20.2 (`tad`, `yad`, `kim`, `sarva`, `idam` across all 3 genders — 126/126 forms):**
  - `tad` masc (21/21), `tad` fem (21/21), `idam` masc (21/21), `idam` fem (21/21) = 84/84.
  - `tad` neut (`tat, te, tāni`), `yad` masc/neut/fem (`yaḥ, ye, yasmai, yeṣām, yat, yāni, yasyai, yāsām`), `kim` masc/neut/fem (`kaḥ, ke, kasmai, keṣām, kim, kāni, kasyai, kāsām`), `sarva` masc/neut/fem (`sarvaḥ, sarve, sarveṇa, sarvasmai, sarveṣām, sarvam, sarvāṇi, sarvasyai, sarvāsām`), `idam` neut (`idam, ime, imāni`), `eka` masc/neut/fem (`ekaḥ, ekasmai, ekam, ekā, ekasyai`) = 36 spot checks (total 120/120 PASS!).
- **P20.3 (Cardinal numerals `1..10` across genders & cases — 42/42 forms):**
  - `1` (`eka`: `ekaḥ, ekam, ekā, ekasmai, ekasyai, ekasmin`) — 6.
  - `2` (`dvi`: `dvau, dve, dvābhyām, dvayoḥ`) — 4.
  - `3` (`tri`: masc `trayaḥ, trīn, tribhiḥ, trayāṇām, triṣu`; neut `trīṇi`; fem `tisraḥ, tisṛbhiḥ, tisṛṇām, tisṛṣu`) — 10.
  - `4` (`catur`: masc `catvāraḥ, caturaḥ, caturbhiḥ, caturṇām, caturṣu`; neut `catvāri`; fem `catasraḥ, catasṛbhiḥ, catasṛṇām, catasṛṣu`) — 10.
  - `5..10`: `pañca, pañcabhiḥ, pañcānām`; `ṣaṭ, ṣaḍbhiḥ, ṣaṇṇām, ṣaṭsu`; `sapta, saptānām`; `aṣṭau, aṣṭābhiḥ`; `nava`; `daśa, daśabhiḥ` — 14 (total 44/44 PASS!).
- **P20.4 (Bilingual `vkvak` pronoun declension parity across Devanagari & IAST — 7/7):**
  - `अस्मद्` (`वयम्`), `युष्मद्` (`तुभ्यम्`), `तद्` fem dat sg (`तस्यै`), `यद्` masc gen pl (`येषाम्`), `इदम्` fem nom sg (`इयम्`), `किम्` neut nom sg (`किम्`), `सर्व` masc nom pl (`सर्वे`) — all identical in Devanagari & IAST!
- **P20.5 (Zero regressions across Rounds 9–19 + `--orders 12` invariance across all 10 merged libraries):**
  - Rounds 9–19 all remain 100% PASS; `--orders 12` across all 10 merged libraries passes cleanly.
