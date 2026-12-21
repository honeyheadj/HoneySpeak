# Round 9 Pre-Run Predictions: Layer 2–4 Grammar, Lexicon & Sūtra Compiler Expansion

Date: 2026-12-20
Workspace: `/home/kingchipo/AGDEV/honeyspeak/` (all `/home/kingchipo/HoneyDev/` files untouched, read-only)

## 1. Read (before building)
- `src/unified/core.hny` (varṇamālā, `SUTRA`, `PLI`, `vjn`, `jn`, `nn`)
- `src/speak.hny` (`VKX`, `vkvak`, `vkr`, `vkcy`, `vklw`, `vkread`)
- `src/scene.hny` (`SCN`, `SCG`, `SCV`, `sninfo`, `sverb`, `scene`, `scene_check`)
- `src/tour.hny` (`TVN`, `TVG`, `TVR`, `tninfo`, `tverb`, `tour`, `tour_check`)
- `src/unified/film.hny` (`FL_ANX`, `FL_ANY`, `film_state`, `film_rgb_hex`)
- Design probe `fuzz/r9_design_probe.hny`: verified `jn(upasarga, verb, 0)` applies exact Pāṇinian sandhi and emits a single boundary space (`"ut tiṣṭhati"`, `"ud apatat"`, `"ā gacchati"`, `"āgacchat"`, `"nyapatat"`, `"saṃ carati"`) which stripping byte `32` (`rmsp`) fuses cleanly into `upaj(p, v)`.

## 2. Existing files extended (all inside `/home/kingchipo/AGDEV/honeyspeak/`)
- `src/unified/core.hny`: add Pāṇinian declensions `fema` (fem `ā`-stems, `g=2`), `femi` (fem `ī`-stems `nadī` class, `g=2`), `neuts` (neuter `as`-stems `saras`/`nabhas`/`manas`, `g=1`), and upasarga join `upaj(p, v)`.
- `src/speak.hny`: add `"स्त्रीलिङ्गम्"` to `VKX`, and extend `vkr`/`vkcy`/`vklw`/`vkread` to compile & execute Pāṇini's ekādeśa & ablative/tapara/savarṇa sūtras (`6.1.101` `अकः सवर्णे दीर्घः`, `6.1.87` `आत् गुणः अचि`, `6.1.88` `वृद्धिः एचि` via `anuvṛtti`, `6.1.109` `एङः पूर्वरूपम् अति`).
- `src/scene.hny`: append 4 new nouns (`saras`, `nadī`, `sītā`, `nabhas` at IDs `14..17`) and 5 upasarga-prefixed verbs (`ud+sthā`, `ud+pat`, `ā+gam`, `ava+ruh`, `ā+ruh` at IDs `6..10`), keeping IDs `1..13` and `1..5` unchanged.
- `src/tour.hny`: append 3 new nouns (`saras`, `nadī`, `latā` at IDs `13..15`) and 2 upasarga-prefixed verbs (`ā+gam`, `ava+ruh` at IDs `6..7`), keeping IDs `1..12` and `1..5` unchanged.
- `src/unified/film.hny`: extend `FL_ANX`/`FL_ANY` and `fl_wh`/`fl_st3` cleanly for scene IDs `14..17` and verbs `6..10` (preserving identical pixels for all Round 8 films).

## 3. Predictions (committed before implementing or running)
- **P9.1 (Pāṇinian noun declension paradigms — 3 new classes × 24 forms + `natva`):**
  - Feminine `ā`-stem (`latā`, `sītā`, `dhārā`): all 24/24 forms match textbook Pāṇini (`latā/late/latāḥ`, `latām`, `latayā`, `latāyai`, `latāyāḥ`, `latāyām`, `latānām` vs `dhārāṇām` by `8.4.2`).
  - Feminine `ī`-stem (`nadī`, `gaurī`): all 24/24 forms match (`nadī/nadyau/nadyaḥ`, `nadīm/nadīḥ`, `nadyā`, `nadyai`, `nadyāḥ`, `nadyām`, `nadīṣu` by `8.3.59`, voc `nadi` by `7.3.107`, `nadīnām` vs `gaurīṇām` by `8.4.2`).
  - Neuter `as`-stem (`saras`, `nabhas`, `manas`): all 24/24 forms match (`saraḥ/sarasī/sarāṃsi`, `sarasā`, `sarobhyām/sarobhiḥ/sarobhyaḥ`, `sarase`, `sarasaḥ`, `sarasoḥ`, `sarasām`, `sarasi`, `sarassu`).
  - `vkvak` accepts `"स्त्रीलिङ्गम्"` / `"strīliṅgam"` identically in Devanagari & IAST, and all Round 6/7/8 masculine/neuter `a`-stem regressions remain 100% unchanged.
- **P9.2 (Upasarga-prefixed verb generation `upaj` — 12/12 Pāṇinian forms):**
  - `upaj(p, v)` produces exact Pāṇinian forms in both `laṭ` and `laṅ`: `uttiṣṭhati`/`udatiṣṭhat`, `utpatati`/`udapatat`, `āgacchati`/`āgacchat`, `avarohati`/`avārohat`, `ārohati`/`ārohat`, `nyapatat`, `saṃcarati`.
- **P9.3 (Compiled Pāṇini vowel-sandhi sūtra chain vs `vjn` — 196/196 exhaustive vowel-pair cross-oracle):**
  - The 5-sūtra Sanskrit chain compiled directly by `vkr`/`vkcy`/`vklw` (`6.1.77` `इकः यण् अचि`, `6.1.78` `एचः अय् अव् आय् आव् अचि`, `6.1.87` `आत् गुणः अचि`, `6.1.88` `वृद्धिः एचि` via `vkcy` `anuvṛtti`, `6.1.101` `अकः सवर्णे दीर्घः`) will match `vjn(..., pd=0)` on **196 / 196** pairs in `0..13 × 0..13`, identically whether the sūtras are written in Devanagari or IAST!
  - Adding `6.1.109` (`एङः पूर्वरूपम् अति`) will flip `e+a → e'` and `o+a → o'` (`2/2` pūrvarūpa pairs) while leaving all other 194 pairs unchanged.
  - Malformed sūtras (duplicate genitive, duplicate locative, non-contiguous list) continue to be refused (`vrerr > 0`).
- **P9.4 (Expanded Layer 4 `scene`/`tour` + Layer 5 480×270 RGB end-to-end script invariance):**
  - `scene` and `scene_check` parse sentences with `saras`, `nadī`, `sītā`, `nabhas` and upasarga verbs (`हंसः सरसः नभः उत्पतति`, `सीता नद्याः ग्रामम् आगच्छति`, `सूर्यः पर्वतात् समुद्रम् उत्तिष्ठति`, `रामः पर्वतात् वनम् अवरोहति`) with exact kāraka roles and 1.4.21–22 agreement checks.
  - `tour` and `tour_check` parse `अहम् नद्याम् तिष्ठामि`, `अहम् सरसः पर्वतम् आगच्छामि`, `सीता लतायाः अवरोहति` identically in Devanagari & IAST.
  - Feeding expanded scenes into Layer 5 `film_state` + `film_rgb_hex` produces **byte-for-byte identical 259,201-byte R, G, B 480×270 hex planes** for Devanagari vs IAST, AND 3 planted faults (swap `सरसः`→`नद्याः`, swap `उत्पतति`→`उदपतत्`, break agreement `सीता आगच्छन्ति`) are all caught.
- **P9.5 (Full backward compatibility + `--orders 12` invariance):**
  - Round 8's `fuzz/r8_unified_9lib.hny` continues to pass **100%** unchanged.
  - The expanded 9-library stack merges with **0 collisions** and passes `--orders 12` cleanly.
