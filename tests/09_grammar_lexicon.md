# Round 9 Report: Layer 2–4 Grammar, Lexicon & Pāṇini Sūtra Compiler Expansion

Date: 2026-12-20
Workspace: `/home/kingchipo/AGDEV/honeyspeak/` (all `/home/kingchipo/HoneyDev/` sources untouched, read-only)
Pre-run prediction sheet: [09_grammar_lexicon.pred.md](file:///home/kingchipo/AGDEV/honeyspeak/tests/09_grammar_lexicon.pred.md)
Pre-run SHA-256: `84b0c3ab2d13b51dbd8bf90d2c538d2d7d4eec6c418ef3c775a7cf99055ef89e` — **VERIFIED OK** (`sha256sum -c`)

---

## 1. Prediction Scorecard (Committed Before Implementing or Running)

| ID | Prediction | Result | Evidence (ran) |
|---|---|---|---|
| **P9.1** | 3 new Pāṇinian noun paradigms (`latā` fem `ā`-stem, `nadī` fem `ī`-stem, `saras` neuter `as`-stem) pass 72/72 forms + `natva` (`dhārāṇām`/`gaurīṇām`) + `vkvak` `"स्त्रीलिङ्गम्"` bilingual | **CONFIRMED** | [r9_grammar_lexicon.log](file:///home/kingchipo/AGDEV/honeyspeak/fuzz/out/r9_grammar_lexicon.log): `[24, 24, 24, 1, 1]` |
| **P9.2** | Upasarga-prefixed verb generation `upaj(p, v)` produces 12/12 exact Pāṇinian `laṭ`/`laṅ` forms | **CONFIRMED** | [r9_grammar_lexicon.log](file:///home/kingchipo/AGDEV/honeyspeak/fuzz/out/r9_grammar_lexicon.log): `12 / 12` (`uttiṣṭhati`/`udatiṣṭhat`, `utpatati`/`udapatat`, `āgacchati`/`āgacchat`, `avarohati`/`avārohat`, `ārohati`/`ārohat`, `nyapatat`, `saṃcarati`) |
| **P9.3** | 5-sūtra Sanskrit vowel-sandhi chain (`6.1.77`, `6.1.78`, `6.1.87`, `6.1.88` via `vkcy` `anuvṛtti`, `6.1.101`) compiled by `vkr`/`vkcy`/`vklw` matches `vjn(..., pd=0)` on **196/196** vowel pairs in both Devanagari & IAST, plus `6.1.109` pūrvarūpa & malformed refusal | **CONFIRMED** | [r9_grammar_lexicon.log](file:///home/kingchipo/AGDEV/honeyspeak/fuzz/out/r9_grammar_lexicon.log): `[196, 196, 1, 1]` (**392/392** exhaustive vowel-pair cross-oracle + `6.1.109` + malformed sūtra refusal) |
| **P9.4** | Expanded `scene` (`saras`, `nadī`, `sītā`, `nabhas`, 5 upasarga verbs) & `tour` (`saras`, `nadī`, `latā`, `ā+gam`, `ava+ruh`) + Layer 5 480×270 RGB script invariance + 3 planted faults | **CONFIRMED** | [r9_grammar_lexicon.log](file:///home/kingchipo/AGDEV/honeyspeak/fuzz/out/r9_grammar_lexicon.log): `[1, 1, 1, 1, 1, 1]` (`6.237 s` total) |
| **P9.5** | Round 8 zero-regression + 0 collisions across expanded 9-library stack + `--orders 12` invariance | **CONFIRMED** | [r9_r8_regression.log](file:///home/kingchipo/AGDEV/honeyspeak/fuzz/out/r9_r8_regression.log): `R8_ALL_PASS = 1` (`20.030 s`); [r9_orders12_9lib.log](file:///home/kingchipo/AGDEV/honeyspeak/fuzz/out/r9_orders12_9lib.log): `The same answers in 12 other orders of the 1156 lines.` (`1m20.992s`) |

---

## 2. Implementation Summary & Live Bug Caught During Verification

### Extensions Added (1,560 source lines / 1,156 active merged lines with R9 harness, **0 collisions**)
1. **[src/unified/core.hny](file:///home/kingchipo/AGDEV/honeyspeak/src/unified/core.hny) (210 lines):**
   - Added Pāṇinian declensions: feminine `ā`-stems (`fema`, `ENDA`, Pāṇini `7.1.18`/`7.3.105–107`/`7.3.113`/`6.1.68`/`7.1.54`), feminine `ī`-stems `nadī`-class (`femi`, `ENDI`, `1.4.3`/`6.1.77`/`7.3.107`/`7.3.112`/`7.3.116`/`8.3.59`), and neuter `as`-stems (`neuts`, `ENDS`, `7.1.19`/`7.1.23`/`7.1.72`/`6.4.10`/`6.1.114`/`8.3.15`), with `8.4.2` `natva` retroflexion (`natf`) and backward-compatible `nn(s, k, g)` dispatch (`g = 0` masc, `1` neut `a`/`as`, `2` fem `ā`/`ī`).
   - Added upasarga + conjugated verb fusion `upaj(p, v)` (`rmsp(jn(p, v, 0))`, Pāṇini `1.4.80` `prāg dhātoḥ`), applying full consonant/vowel sandhi across both `laṭ` and `laṅ` (where the `a-` augment attaches to the root before upasarga sandhi per `6.4.71`).
2. **[src/speak.hny](file:///home/kingchipo/AGDEV/honeyspeak/src/speak.hny) (157 lines):**
   - Added `"स्त्रीलिङ्गम्"` to `VKX` so `vkvak` generates full feminine `ā`/`ī` and neuter `as` paradigms identically in Devanagari & IAST.
   - Extended `vkr` / `vkcy` / `vklw` / `vkread` to compile and execute Pāṇini's **ekādeśa** (`6.1.84`), **ablative `आत्`** (`1.1.67`), **tapara `अति`** (`1.1.70`), and **`सवर्णे`** (`1.1.9`) sūtras directly from Sanskrit:
     - `6.1.77` `इकः यण् अचि` (`ikaḥ yaṇ aci`)
     - `6.1.78` `एचः अय् अव् आय् आव् अचि` (`ecaḥ ay av āy āv aci`)
     - `6.1.87` `आत् गुणः अचि` (`āt guṇaḥ aci`)
     - `6.1.88` `वृद्धिः एचि` (`vṛddhiḥ eci` — inheriting `आत्` via `vkcy` `anuvṛtti`)
     - `6.1.101` `अकः सवर्णे दीर्घः` (`akaḥ savarṇe dīrghaḥ`)
     - `6.1.109` `एङः पूर्वरूपम् अति` (`eṅaḥ pūrvarūpam ati`)
3. **[src/scene.hny](file:///home/kingchipo/AGDEV/honeyspeak/src/scene.hny) (115 lines), [src/tour.hny](file:///home/kingchipo/AGDEV/honeyspeak/src/tour.hny) (84 lines), and [src/unified/film.hny](file:///home/kingchipo/AGDEV/honeyspeak/src/unified/film.hny) (97 lines):**
   - `scene`: appended 4 nouns (`saras`, `nadī`, `sītā`, `nabhas` at IDs `14..17`) and 5 upasarga verbs (`ud+sthā`, `ud+pat`, `ā+gam`, `ava+ruh`, `ā+ruh` at IDs `6..10`), keeping IDs `1..13` and `1..5` untouched.
   - `tour`: appended 3 nouns (`saras`, `nadī`, `latā` at IDs `13..15`) and 2 upasarga verbs (`ā+gam`, `ava+ruh` at IDs `6..7`), keeping IDs `1..12` and `1..5` untouched.
   - `film`: extended anchor tables `FL_ANX`/`FL_ANY` (`0..16`), water/actor flags, and rise/flight animations cleanly with zero list operations inside `after 1`.

### Live Core Bug Caught & Fixed During Round 9 Run (ran)
- On the first execution of `fuzz/r9_grammar_lexicon.hny`, `P9.1`, `P9.2`, and `P9.4` passed immediately, while `P9.3` hit a wall (`a place in a text is a whole number from 0`, `HE-HLD-01`).
- **Root cause (ran):** In `core.hny:35`, `by2(t, i, n) = (t at cl(i, n - 1)) * (i >= 0) * (i < n)` computed `n - 1 = -1` when called on an empty 0-byte text (`by("", 0)` via `visaat("")`), causing `cl(0, -1) = -1` and walling `"0" at -1`.
- **Fix:** Clamped `n - 1` cleanly with `(n - 1) * (n > 0)` in `core.hny:35`, making `by("", i)` genuinely 0-byte safe across the entire stack. Re-running `fuzz/r9_grammar_lexicon.hny` immediately produced **100% PASS** (`196/196` Deva + `196/196` IAST).

---

## 3. Twelve-Pattern Check (`MISTAKES.md`)
- **Zero fabricated Sanskrit forms:** Every noun ending in `ENDA`/`ENDI`/`ENDS`, every upasarga sandhi form, and every vowel-sandhi sūtra output was derived directly from Pāṇini's rules and cross-checked exhaustively (`392/392` compiled sūtra vs `vjn` differential oracle).
- **Honest record:** The `by2("", 0, 0)` wall caught on the first run is reported openly with root cause and fix.
- **Boundary & hash integrity:** Zero writes in `/home/kingchipo/HoneyDev/`; zero Python in project code; all 9 pre-run `.pred.md` SHA-256 hashes verified `OK`.
