# Round 6 Pre-Run Predictions: Full Regression & Fuzz Verification of Patched `AGDEV/honeyspeak/src/`

Date: 2026-12-20
Workspace: `/home/kingchipo/AGDEV/honeyspeak/` (testing patched reference libraries in `src/`; `/home/kingchipo/HoneyDev/` remains strictly untouched/read-only)

## 1. Read (before building)
- `spec/FINDINGS.md` (all 26 findings F1.1–F5.5)
- `spec/MODEL_ANSWERS.md` (model-grounded resolutions from `HE-1`/`HE-HGA-04`, `HE-OPN-02`, `HE-RTR-01`, `HE-AUD-01`, `HE-CHO-06`, `LANGUAGE.md`, and live `honey_ask`)
- Founder's explicit Choice (20 Dec 2026): *"2. add the explicit iast seperator.. and continue"* → middle dot `·` (U+00B7).

## 2. Existing files continued
- Re-runs all discovery fuzz harnesses from Rounds 1–5 against `AGDEV/honeyspeak/src/{sounds,rupa,vcheck,speak,scene,tour}.hny`, plus dedicated verification of every fixed finding and planted-fault checks.

## 3. From my hand (everything constructed here)
- Round 6 regression runners:
  - `r6_stackA_all.hny`: tests F1.1 (`·` separator), F1.2 (`|||`/`||||`), F1.3 (`“speak”`), F2.6 (`whatis` reason), F3.1 (`dlv` `b`/`ḍ` + 100 seeded sandhi pairs), F3.2 (129-byte `undo`), F3.3 (`undo1` on all 6 fused vowel sandhi rules), F3.4 (`n + a`), F3.5 (`pratyaṅ + iti`, `tat + śma`), F5.1 (`parse3` on Rule-2 padapāṭha + all 6 permutations of `"नरः"`, `"फलम्"`, `"लभते"`), plus `r6_stackA_wall.hny` (>2,048-byte wall guard F1.4).
  - Re-run of `fuzz/r1_rupa_pairs.hny` (exhaustive 50×50 = 2,500 varṇamālā matrix) on `src/rupa.hny`.
  - Re-run of `fuzz/r2_verbs_vcheck.hny` (60 seeded Dhātupāṭha roots × 6 categories = 360 checks) on `src/rupa.hny` + `src/vcheck.hny`.
  - `r6_stackB_all.hny`: tests F1.5 (`fromany`, 64-sound capacity, unknown-glyph wall in `r6_stackB_wall.hny`), F2.1 (`paricaya` on `सन्ति`/`santi`/`एति`/`यन्ति`), F2.5 (`pform`/`mform` silent `""` when `built == 0`), F4.1–F4.5 (`speak.hny`), F5.2–F5.5 (`scene.hny`, `tour.hny`), and planted faults (`kṭp` → `vreal == 0`, swapped sounds → `onemessage == 0`).

## 4. Predictions (committed before running)
- **P6.1 (Exhaustive 50×50 varṇamālā matrix with `·` separator):** `r1_rupa_pairs.hny` against `src/rupa.hny` will score **`[2500, 2500, 2500, -1, -1]`** (**2,500/2,500 Devanagari AND 2,500/2,500 IAST** — up from 2,488/2,500).
- **P6.2 (60-root Dhātupāṭha fuzz vs `vreal`):** `r2_verbs_vcheck.hny` against `src/rupa.hny` + `src/vcheck.hny` will score **60/60 across ALL 6 categories** (present, passive, causative, optative, imp 1sg, imperfect — up from 59/60 caus, 49/60 imp1s, 59/60 impf).
- **P6.3 (100-pair sandhi fuzz vs `decomp`):** `r3_sandhi_undo.hny` against `src/sounds.hny` will score **92/92 PASS on all split pairs** (0 failures, up from 83/92), and `r3_wl64.hny` will return **`1`** for `undo` containing `"mahārājakumāradakṣiṇat hāvatīti"`.
- **P6.4 (Stack A all targeted fixes & >2,048-byte wall):** Every targeted check in `r6_stackA_all.hny` (F1.1–F1.3, F2.6, F3.1–F3.5, F5.1 including all 6 permutations of padapāṭha `नरः फलम् लभते`) will **PASS 100%**, and `sounds(text([fz_a2048, "k"]))` in `r6_stackA_wall.hny` will **WALL** (`no place 1`).
- **P6.5 (Stack B all targeted fixes & walls):** Every targeted check in `r6_stackB_all.hny` (F1.5, F2.1–F2.5, F4.1–F4.5, F5.2–F5.5, plus 30/30 `vkvak` and 15/15 `scene` permutations) will **PASS 100%**, and `fromiast("z")` in `r6_stackB_wall.hny` will **WALL** (`no key "z"`).
- **P6.6 (Planted faults still caught):** `onemessage("रामः", "māraḥ") == 0`, `vreal(fromiast("kṭp")) == 0`, `whatis("gajaḥ") == "not in lexicon"`.
- **P6.7 (Order invariance):** `--orders 12` on `r6_stackA_all.hny` and `r6_stackB_all.hny` produces identical answers across all 12 orders.
