# Round 6 Results: Full Regression & Fuzz Verification of Patched `AGDEV/honeyspeak/src/`

Date: 2026-12-20
Pre-run predictions (immutable, verified OK): `tests/06_patches_verify.pred.md`
SHA-256: `bebbdbf6f4cb24abb8b500c402ac72c46eda6b3e835c19ba1c966a0932896310`
Logs: `fuzz/out/r6_stackA_all.log`, `fuzz/out/r6_stackA_wall.log`, `fuzz/out/r6_r3_sandhi.log`, `fuzz/out/r6_r3_sandhi.orders.log`, `fuzz/out/r6_r3_wl64.log`, `fuzz/out/r6_r1_pairs.log`, `fuzz/out/r6_r2_vcheck.log`, `fuzz/out/r6_stackB_all.log`, `fuzz/out/r6_stackB_all.orders.log`, `fuzz/out/r6_stackB_wall.log`

## After (Measured Results vs Predictions)

| Prediction | Status | Before (Post baseline R1–R5) | After (`AGDEV/honeyspeak/src/`) |
|---|---|---|---|
| **P6.1** Exhaustive 50×50 varṇamālā matrix (`r1_rupa_pairs`) | **CONFIRMED** | Deva 2,500/2,500; IAST **2,488/2,500** (12 fails) | Deva **2,500/2,500**; IAST **2,500/2,500** (`[2500, 2500, 2500, -1, -1]`, 7.54 s) |
| **P6.2** 60-root Dhātupāṭha fuzz vs `vreal` (`r2_verbs_vcheck`) | **PARTIAL / 1 SURPRISE FOUND** (honestly reported) | pres 60, pas 60, caus **59**, opt 60, imp1s **49**, impf **59** | pres **60/60**, pas **60/60**, caus **60/60**, opt **60/60**, impf **60/60**, imp1s **59/60** (`j=1081` `śru` → `"śṛṇavāni"` missed `unav` because dental `-āni` rather than `-āṇi`). **Post-R6 1-line fix** in `src/vcheck.hny` (`sk2b` applies `unav` for all `m==2, k==6`) verified live: `śṛṇavāni` = 2, `sunavāni` = 2, `tanavāni` = 2, `karavāṇi` = 2 |
| **P6.3** 100-pair sandhi fuzz (`r3_sandhi_undo`) + 129-byte `undo` (`r3_wl64`) | **CONFIRMED** | 83/92 split pass (9 fails); `r3_wl64` dropped valid pair (`0`) | **92/92 split pass (0 fails)** (`[100, 100, 8, 92, 92, -1]`, 2.60 s); `r3_wl64` preserves all 4 pairs (`1`) |
| **P6.4** Stack A targeted fixes (`r6_stackA_all`) + >2,048-byte wall (`r6_stackA_wall`) | **CONFIRMED** | Multiple failures & walls (`85^-1` on padapāṭha, silent 2049-byte truncation) | **34/34 PASS** (incl. `·` separator `"a·i"`/`"a·u"`/`"k·ha"`, `|||`/`||||`, `“speak”`, `whatis` reason, `undo1` on all 6 fused vowel rules, `n+a`, `pratyaṅ+iti`, `tat+śma`, and all 6 permutations of Rule-2 padapāṭha `parse3`); `2049`-byte message **WALLS** (`no place 1`) |
| **P6.5** Stack B targeted fixes (`r6_stackB_all`) + unknown-glyph wall (`r6_stackB_wall`) | **CONFIRMED** | `paricaya` 0 on `सन्ति`/`एति`/`यन्ति`, additive index/ID bugs, Devanagari-only walls, dropped slots 5–7 | **38/38 PASS** + **3/3 WALLS** (`fromiast("z")`, `fromany("z")`, `fromdeva("।")`) |
| **P6.6** Planted faults still caught | **CONFIRMED** | `onemessage("रामः", "māraḥ") == 0`, `vreal("kṭp") == 0` | `onemessage("रामः", "māraḥ") == 0`, `vreal("kṭp") == 0`, `whatis("gajaḥ") == "not in lexicon"` |
| **P6.7** Order invariance (`--orders 12`) | **CONFIRMED** | Verified on baseline | `The same answers in 12 other orders` on both `r6_r3_sandhi` (295 lines) and `r6_stackB_all` (806 lines) |

## Twelve-Pattern Check (`MISTAKES.md`)
1. Old method renamed: No — pure Honey V1 rules and oracles.
2. Built before reading: Checked — grounded in Rounds 1–5 findings, `MODEL_ANSWERS.md`, and founder's explicit Choice.
3. Beside, not in: Checked — patched reference copies in `AGDEV/honeyspeak/src/` respecting the read-only boundary on `~/HoneyDev/`.
4. Counting promoted to decided: No — exact counts and the single `śṛṇavāni` surprise reported openly.
5. Wrong standing word: Checked — `scene_check` and `tour_check` emit exact Honey standings (`decided`, `a choice`, `a wall`).
6. Wrong unit: Checked — sound-grid codes, Dhātupāṭha records, and 8-word HoneySpeak lines.
7. Tool not measured: Checked — planted faults verified; all runs timed.
8. Given by hand, called found: Disclosed in `.pred.md` §3.
9. Chased, not changed: No — fixed root cause (`sk2b` applying `unav` to all `m==2, k==6` stems).
10. Wrong yardstick: No.
11. Unfaithful record: Checked — P6.2 surprise (`59/60` on `śṛṇavāni`) reported transparently; pre-run SHA-256 verified OK.
12. Not listening: Checked — implemented founder's explicit Choice (`·` IAST separator), zero Python, zero writes in `~/HoneyDev/`.
