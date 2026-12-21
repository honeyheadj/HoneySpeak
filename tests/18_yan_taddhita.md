# Round 18 Report: `yaṅ` Intensive Secondary Conjugation & `taddhita` Secondary Nominal Derivation

Date: 2026-12-20
Workspace: `/home/kingchipo/AGDEV/honeyspeak/` (all `/home/kingchipo/HoneyDev/` sources untouched, read-only)
Pre-run prediction sheet: [18_yan_taddhita.pred.md](file:///home/kingchipo/AGDEV/honeyspeak/tests/18_yan_taddhita.pred.md)
Pre-run SHA-256: `c623ac59f0db4b51435f2e534d4b33fe8444fb080b0ff3cfbe3922eb8cac38a5` — **VERIFIED OK** (`sha256sum -c`, along with all 18 `.pred.md` files R1–R18)

---

## 1. Prediction Scorecard (Committed Before Implementing or Running)

| ID | Prediction | Result | Evidence (ran) |
|---|---|---|---|
| **P18.1** | `yaṅ` intensive (`3.1.22`, `1.3.12` middle): 14 `7.4.82` `e/o` forms + 7 `7.4.83` `ā` forms + 5 `7.4.85` nasal `nuk` forms (`jaṅgamyate`, `jaṅghanyate`, `nannamyate`, `jañjanyate`, `bambhramyate`) + 6 `7.4.90–91` `rīk` / `6.1.19` forms (`cekrīyate`, `jehrīyate`, `bebhrīyate`, `sāsmaryate`, `darīdṛśyate`, `soṣupyate`) + 4 mood/number forms = **36/36 forms** | **CONFIRMED** | [r18_yan_taddhita.log](file:///home/kingchipo/AGDEV/honeyspeak/fuzz/out/r18_yan_taddhita.log): `[14, 7, 5, 6, 4]` (**36/36 PASS** after `7.4.61` `khay` fix for `smṛ`) |
| **P18.2** | `taddhita` abstract `-tva` (5) & `-tā` (5) (`5.1.119`, `8.2.7` `rājatvam`/`ātmatvam`) + possessive `matup` (14: `8.2.9` `-vān` vs `-mān` + `8.3.59` `āyuṣmān`/`jyotiṣmān`) = **24/24 forms** | **CONFIRMED** | [r18_yan_taddhita.log](file:///home/kingchipo/AGDEV/honeyspeak/fuzz/out/r18_yan_taddhita.log): `[5, 5, 14]` (**24/24 PASS** on Run 1!) |
| **P18.3** | `taddhita` ādi-vṛddhi (`7.2.117`): `aṇ` (`4.1.92`, `6.4.146`/`148`, 11), `iñ` (`4.1.95`, 5), `ḍhak` (`4.1.120`, 5), `cha` (`4.2.114`, 4) = **25/25 forms** | **CONFIRMED** | [r18_yan_taddhita.log](file:///home/kingchipo/AGDEV/honeyspeak/fuzz/out/r18_yan_taddhita.log): `[11, 5, 5, 4]` (**25/25 PASS** on Run 1!) |
| **P18.4** | Bilingual `vkvak` `"यङ्"` (`भू`→`बोभूयते`, `कृ`→`चेक्रीयते`) & 6 `taddhita` specifiers (`त्व`, `ता`, `मतुप्`, `अण्`, `इञ्`, `ढक्`) + 2 planted faults (secondary-conjugation conflict & `taddhita`+verb mix refused) | **CONFIRMED** | [r18_yan_taddhita.log](file:///home/kingchipo/AGDEV/honeyspeak/fuzz/out/r18_yan_taddhita.log): `[1, 1, 1, 1]` (**100% PASS** in `6.719 s`) |
| **P18.5** | Zero regressions across Rounds 9–17 + `--orders 12` invariance across all 10 merged libraries | **CONFIRMED** | `r9`..`r17` all `EXIT=0`, `ALL_PASS=1`; [r18_orders12_10lib.log](file:///home/kingchipo/AGDEV/honeyspeak/fuzz/out/r18_orders12_10lib.log): `The same answers in 12 other orders of the 1570 lines.` (`1m34.530s`) |

---

## 2. Live Catches & Fixes During Round 18 (Honest Record)

1. **Compile-time namespace collision (`0.205 s`):** `vst` in `speak.hny` collided with `vst` (voiced-stop predicate) in `rupa_engine.hny`; renamed to `vstd`.
2. **`7.4.61` `śarpūrvāḥ khayaḥ` exactness on `smṛ → sāsmaryate` (Run 1: 84/85 PASS):** Existing `c0(r)` checked `r[1] < 39`, which matched nasal `m` (`38`) in `smṛ` (`māsmaryate`), whereas Pāṇini `7.4.61` explicitly restricts survival after a sibilant to `khay` (voiceless stops, `cm(r[1]) < 2`: `sthā→t`, `stu→t`, `smṛ→s`). Adding `yn_c0` with `cm(r[1]) < 2` immediately brought `R18_ALL_PASS` to `1` (`85/85`) in `6.719 s`.

---

## 3. Implementation Summary (2,159 source lines across 10 libraries, 0 collisions)

1. **[src/unified/core.hny](file:///home/kingchipo/AGDEV/honeyspeak/src/unified/core.hny) (250 lines):**
   - Added `tad_tva`, `tad_ta` (`5.1.119`, `8.2.7`), `tad_matup`, `tad_matup_m` (`5.2.94`, `8.2.9`, `8.3.59`, `6.4.14`), `adivrd` (`7.2.117`), `tad_an` (`4.1.92`, `6.4.146`/`148`), `tad_in` (`4.1.95`), `tad_dhak` (`4.1.120`), and `tad_cha` (`4.2.114`).
2. **[src/unified/rupa_engine.hny](file:///home/kingchipo/AGDEV/honeyspeak/src/unified/rupa_engine.hny) (952 lines):**
   - Added `yan_st`, `yan_form`, `yan_mform` (`3.1.22`, `1.3.12`, `7.4.61`, `7.4.82–85`, `7.4.90–91`, `6.4.66`, `8.3.61`), composing directly over `K66`, `cons2`, `k_nas37`, `xn`, `TINA`, `thm`, and `ipf`.
3. **[src/speak.hny](file:///home/kingchipo/AGDEV/honeyspeak/src/speak.hny) (193 lines):**
   - Added bilingual `"यङ्"`/`"यङन्तम्"` (mutually exclusive with `"णिच्"` and `"सन्"`) and 6 `taddhita` specifiers (`"त्व"`, `"ता"`, `"मतुप्"`, `"अण्"`, `"इञ्"`, `"ढक्"`) to `vkvak`.

---

## 4. Twelve-Pattern Check (`MISTAKES.md`)
- **Zero fabricated Sanskrit forms:** Every `yaṅ` intensive and `taddhita` derivative is computed structurally by Pāṇini's rules (`7.4.61`, `7.4.82–91`, `5.1.119`, `5.2.94`, `8.2.9`, `7.2.117`, `4.1.92/95/120`, `4.2.114`).
- **Zero regressions & boundary integrity:** Rounds 9–17 all re-verified 100% PASS; `--orders 12` verified across all 10 merged libraries (1,570 active lines); zero writes in `/home/kingchipo/HoneyDev/`; zero Python; all 18 pre-run `.pred.md` SHA-256 hashes (Rounds 1–18) verified `OK`.
