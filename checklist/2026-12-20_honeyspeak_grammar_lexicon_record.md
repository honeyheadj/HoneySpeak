# HoneySpeak Grammar, Lexicon & Sūtra Compiler Expansion Checklist Record

Date: 2026-12-20
Workspace: `/home/kingchipo/AGDEV/honeyspeak/`
Read-only boundary: `/home/kingchipo/HoneyDev/` (zero writes performed).

## Verified Deliverables (Round 9)
- [x] Pre-hashed Round 9 prediction sheet (`tests/09_grammar_lexicon.pred.md`, SHA-256 `84b0c3ab2d13b51dbd8bf90d2c538d2d7d4eec6c418ef3c775a7cf99055ef89e` verified OK; all 9 `.pred.md` files R1–R9 verified OK).
- [x] Layer 2 Pāṇinian declension & upasarga expansion in `src/unified/core.hny` (210 lines):
  - Feminine `ā`-stem (`fema`: 24/24 `latā` + `8.4.2` `dhārāṇām`)
  - Feminine `ī`-stem `nadī`-class (`femi`: 24/24 `nadī` + `8.3.59` `nadīṣu` + `7.3.107` `nadi` + `8.4.2` `gaurīṇām`)
  - Neuter `as`-stem (`neuts`: 24/24 `saras` — `saraḥ`/`sarasī`/`sarāṃsi`/`sarobhiḥ`/`sarasaḥ`/`sarasi`)
  - Upasarga-prefixed verb sandhi (`upaj`: 12/12 `laṭ`/`laṅ` forms)
  - Fixed `by2("", i, 0)` 0-byte negative-clamp edge case caught live during Round 9 run.
- [x] Layer 3 sūtra compiler & `vkvak` expansion in `src/speak.hny` (157 lines):
  - Added `"स्त्रीलिङ्गम्"` to `VKX` (bilingual Devanagari/IAST verified).
  - Extended `vkr`/`vkcy`/`vklw`/`vkread` with ablative `आत्` (`1.1.67`), tapara `अति` (`1.1.70`), `सवर्णे` (`1.1.9`), and ekādeśa (`6.1.84`) `दीर्घः`/`गुणः`/`वृद्धिः`/`पूर्वरूपम्`.
  - **392/392 exhaustive vowel-sandhi cross-oracle PASS** (`196/196` Devanagari + `196/196` IAST compiled sūtras matching `vjn(..., pd=0)`), plus `6.1.109` pūrvarūpa and malformed sūtra refusal.
- [x] Layer 4–5 lexicon & animation expansion in `src/scene.hny` (115 lines), `src/tour.hny` (84 lines), `src/unified/film.hny` (97 lines):
  - `scene`: 17 nouns (`+saras, nadī, sītā, nabhas`) & 10 verbs (`+ud+sthā, ud+pat, ā+gam, ava+ruh, ā+ruh`).
  - `tour`: 15 nouns (`+saras, nadī, latā`) & 7 verbs (`+ā+gam, ava+ruh`).
  - Layer 5 480×270 RGB script invariance verified byte-for-byte on new nouns + upasarga verbs; 3/3 planted faults caught.
- [x] Full Round 8 zero-regression (`R8_ALL_PASS = 1`, `20.030 s`) and Round 9 `--orders 12` invariance across all 9 merged libraries (`1,156` lines, `1m20.992s`).
- [x] Round 9 report written (`tests/09_grammar_lexicon.md`) and spec updated to **v0.5** (`spec/HONEYSPEAK_SPEC.md`).
