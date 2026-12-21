# Round 5 Results: Sentences, Scenes & Tours (`sounds.hny` `parse3`, `scene.hny`, `tour.hny`)

Date: 2026-12-20
Pre-run predictions (immutable, verified OK): `tests/05_scenes_tours.pred.md`
SHA-256: `efa8d780f4fa14e05ebeb6f815c8fe6c690fba735944aff691f1414a0b5a9956`
Logs: `fuzz/out/r5_parse3.log`, `fuzz/out/r5_parse3_walls.log`, `fuzz/out/r5_scene_tour.log`, `fuzz/out/r5_scene_tour.orders.log`, `fuzz/out/r5_scene_walls.log`

## After (Measured Results vs Predictions)

| Prediction | Status | Measured (ran) |
|---|---|---|
| P5.1 `parse3` WALLS (`85 ^ -1`) on `RULE.md` Rule-2 unjoined padapāṭha | **CONFIRMED** | `parse3("रामः", "ग्रामम्", "गच्छति")` and `parse3("नरः", "फलम्", "लभते")` both **WALL** with `a power multiplies a number k times, k a whole number from 0; got -1`; `words3("रामः", "ग्रामम्", "गच्छति") = "[] [] [] "` (`r5_parse3_walls.log`, 4.06 s) |
| P5.2 `parse3` permutations of `("नरः", "फलं", "लभते")` | **CONFIRMED** | 3 of 6 succeed (`नरः फलं लभते`, `फलं लभते नरः`, `लभते फलं नरः`); 2 **WALL** with `got -1` (`फलं नरः लभते`, `नरः लभते फलं` — because `नरः` before `ल` fails 6.1.114 sandhi); 1 returns `""` (`लभते नरः फलं` — `फलं` not valid at pause) (`r5_parse3.log`, 29.0 s) |
| P5.3 Seeded 12 `sentv3` triples in `parse3` | **CONFIRMED** | 11/12 split into 3 tokens (1 fused by sandhi), and **11/11** parsed cleanly (`[12, 12, 11, 11, -1]`); syncretic `("वनं", "फलं", "गच्छति")` properly emitted **both** readings (Choice preserved) |
| P5.4 `scene.hny` slot drop (6..7) & duplicate ID addition | **CONFIRMED** | Verb in slot 6 or 7 silently dropped (`root = 0`); `["सूर्यः", "चन्द्रः", "गच्छति"]` silently sums `1+2=3` → **`kartā पर्वतः (1)`** (Mountain, dual!); `["वृक्षः", "समुद्रः", "गच्छति"]` gives `[25, 1, ...]` and `scsay` **WALLS (`no place 25`)** (`r5_scene_tour.log`, `r5_scene_walls.log`) |
| P5.5 `scene.hny` neuter subject, syncretic `वने`, agreement | **CONFIRMED** | `["वनम्", "तिष्ठति"]` → `[0, -1, 4, 0, 0, 2, 0]` (`kartā (-1), karma वनम्`); `["रामः", "वने", "चरति"]` → `karma वनम्, adhikaraṇam ""`; `["रामः", "गच्छन्ति"]` silently accepted with no agreement check; `scword("गजः") = "not in this vocabulary"` |
| P5.6 `tour.hny` slot drop (5..7), `वने`, duplicate addition | **CONFIRMED** | Verb in slot 5 silently dropped (`root = 0`); `["वने", "वृक्षाः", "सन्ति"]` → `place = 4, goal = 0`; **`["वने", "गच्छामि"]` → `goal = 4, place = 0`** (still misread as acc dual!); `["समुद्रः", "द्वीपः", "अस्ति"]` → **`actor = 3` (`पर्वतः`)**; `["वृक्षाः", "अस्ति"]` silently drops non-agreeing subject to `actor = 0` |
| P5.7 15 seeded 4-word `scene` permutation invariance | **CONFIRMED** | **15/15 PASS** (`r5_scene_tour.log`, 2.05 s) |
| P5.8 Order invariance (`--orders 12`) | **CONFIRMED** | `The same answers in 12 other orders of the 650 lines.` (`r5_scene_tour.orders.log`) |

## Reduced Findings

### F5.1 — `parse3` Walls (`85 ^ -1`) on Padapāṭha Sentences Mandated by `RULE.md` Rule 2
```
-- the smallest case (one sentence)
ask bytes(parse3("रामः", "ग्रामम्", "गच्छति"))
ask bytes(parse3("नरः", "फलम्", "लभते"))
-- expected: parsed reading (subject, object, verb) or clean silence/refusal (record: RULE.md Rule 2 "Words stand apart. No sandhi between words"; RULE.md parse3 table; sounds.hny:251 pick, 259 p3c-p3d)
-- seen: a wall "a power multiplies a number k times, k a whole number from 0; got -1" (words3 returns "[] [] [] ") (ran: fuzz.sh run r5_parse3_walls)
-- verdict: a fault of the grammar (two coupled faults: (1) sounds.hny:251,260 eagerly computes 85^(m-1-j) when m=0, crashing with 85^(-1) instead of skipping; (2) padapatha/parse3 requires saṃhitā-joined sandhi boundaries via endok/startok, contradicting RULE.md Rule 2 padapāṭha input)
```

### F5.2 — `scene(W)` Silently Drops Slots `6..7` and `tour(W)` Silently Drops Slots `5..7` of the 8-Word Line
```
-- the smallest case
ask scene(["रामः", "वनात्", "ग्रामं", "", "", "", "गच्छति", ""])
ask tour(["वनात्", "ग्रामं", "", "", "", "गच्छामि", "", ""])
-- expected: all 8 words W at 0..7 read (record: HONEYSPEAK_REVIEW.md §1 "a line is a list of up to eight Sanskrit words W at 0 to W at 7"; scene.hny:33; tour.hny:27)
-- seen: scene returns [8, 0, 5, 4, 0, 0, 0] (verb = 0); tour returns [0, 0, 5, 4, 0, 0, 0, 0] (verb = 0) (ran: fuzz.sh run r5_scene_tour)
-- verdict: a fault of the grammar (scene.hny:33 only reads W at 0..5; tour.hny:27-28 only reads W at 0..4)
```

### F5.3 — `scene` and `tour` Sum Noun & Verb IDs Across Slots, Synthesizing Hallucinated Entities or Walling `scsay`
```
-- the smallest case
ask bytes(scsay(scene(["सूर्यः", "चन्द्रः", "गच्छति", "", "", "", "", ""])))
ask bytes(scsay(scene(["वृक्षः", "समुद्रः", "गच्छति", "", "", "", "", ""])))
ask tour(["समुद्रः", "द्वीपः", "अस्ति", "", "", "", "", ""])
-- expected: wall/refusal or multi-actor representation on duplicate kārakas/verbs (record: scene.hny:33-34; tour.hny:27,31)
-- seen: सर्यः (1) + चन्द्रः (2) silently becomes kartā पर्वतः (3, dual); वृक्षः (12) + समुद्रः (13) gives 25 and scsay walls ("no place 25"); tour समुद्रः (1) + द्वीपः (2) silently becomes actor 3 (पर्वतः) (ran: fuzz.sh run r5_scene_tour, r5_scene_walls)
-- verdict: a fault of the grammar (additive slot reduction scr1(a)+scr1(b) and sverb(0)+sverb(1) corrupts IDs whenever two words share a role or two verbs appear)
```

### F5.4 — First-Match Syncretism Resolution Silently Suppresses Choices (`वने` in `scene` and in Transitive `tour`; Neuter Subject in `scene`)
```
-- the smallest case
ask scene(["वनम्", "तिष्ठति", "", "", "", "", "", ""])
ask scene(["रामः", "वने", "चरति", "", "", "", "", ""])
ask tour(["वने", "गच्छामि", "", "", "", "", "", ""])
-- expected: neuter nominative permitted as kartṛ (as in tour.hny for अस्ति and parse3 for वनं फलं गच्छति); syncretic वने (nom/acc dual vs loc sg) reported as Choice or disambiguated by verb transitivity/agreement (record: HONEYSPEAK_REVIEW.md §4; Pāṇini 1.4.45, 1.4.49, 1.4.54, 7.1.19; scene.hny:17,29; tour.hny:11)
-- seen: scene(["वनम्", "तिष्ठति"]) returns kartā 0 (-1), karma वनम् (4); scene(["रामः", "वने", "चरति"]) returns karma वनम् (4), adhikaraṇa 0; tour(["वने", "गच्छामि"]) returns goal = 4, place = 0 (ran: fuzz.sh run r5_scene_tour)
-- verdict: a Choice for the founder / a fault of the grammar (sn_s and tn_s stop at first match fd==0 instead of returning all valid readings as parse3 does; scene.hny forbids neuter kartṛ altogether)
```

### F5.5 — `scene.hny` and `tour.hny` Accept Devanagari Only (Wall on IAST) and Diverge on Agreement Reporting
```
-- the smallest case
ask scene(["rāmaḥ", "grāmaṃ", "gacchati", "", "", "", "", ""])
ask scene(["रामः", "गच्छन्ति", "", "", "", "", "", ""])
ask tour(["वृक्षाः", "अस्ति", "", "", "", "", "", ""])
-- expected: script-independent reading (HE-HGA-04) and explicit reporting of 1.4.21-22 subject-verb number disagreement (record: RULE.md; tour.hny:14 tagree)
-- seen: IAST walls ("the table has no key 'r'"); scene silently accepts "रामः गच्छन्ति" without checking agreement; tour silently erases "वृक्षाः" in "वृक्षाः अस्ति" to actor=0 without stating disagreement (ran: fuzz.sh run r5_scene_tour, r5_scene_walls)
-- verdict: a fault of the grammar
```

## Twelve-Pattern Check (`MISTAKES.md`)
1. Old method renamed: No.
2. Built before reading: Checked — read `sounds.hny` (`parse3`), `scene.hny`, `tour.hny`, `RULE.md` first.
3. Beside, not in: Checked — tested `honeymcp/post/` libraries directly (read-only).
4. Counting promoted to decided: No.
5. Wrong standing word: Checked — distinguished `decided`, `a wall` (`85 ^ -1`, `no place 25`, `no key`), and `a Choice` (syncretic `वने` / `वनं फलं`).
6. Wrong unit: Checked — generated sentences from `sounds.hny` and `scene.hny` vocabularies.
7. Tool not measured: Checked — timed all runs (`391 ms`, `2.05 s`, `4.06 s`, `29.0 s`).
8. Given by hand, called found: Disclosed in `.pred.md` §3.
9. Chased, not changed: No.
10. Wrong yardstick: No.
11. Unfaithful record: Checked — pre-run SHA-256 verified OK.
12. Not listening: Checked — zero Python in project code, zero writes in `~/HoneyDev/`.
