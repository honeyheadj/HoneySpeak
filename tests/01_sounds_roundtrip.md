# Round 1 Results: Script & Sound-Grid Fuzz (`sounds.hny` & `rupa.hny`)

Date: 2026-12-20
Pre-run predictions (immutable, verified OK): `tests/01_sounds_roundtrip.pred.md`
SHA-256: `d05cbb9f26ecf0efc85bad62a5d5ac4091763bcbefb15518c1c2efc130faff62`
Logs: `fuzz/out/r1_sounds.log`, `fuzz/out/r1_rupa_scripts.log`, `fuzz/out/r1_rupa_scripts.orders.log`, `fuzz/out/r1_rupa_wall.log`, `fuzz/out/r1_rupa_pairs.log`

## After (Measured Results vs Predictions)

| Prediction | Status | Measured (ran) |
|---|---|---|
| P1.1 Random 64 Devanagari round-trip | **CONFIRMED** | 64/64 PASS in `sounds.hny` and `rupa.hny`; exhaustive 50×50 pair check = **2500/2500 PASS** (`r1_rupa_pairs.log`, 4178 ms) |
| P1.2 Random 64 IAST round-trip `< 64/64` | **FAILED PREDICTION** (honestly reported) | The 64 random seeds scored **64/64** (no seed landed on the 12/2500 colliding adjacent pairs); exhaustive 50×50 matrix immediately exposed **2488/2500 PASS, 12/2500 FAIL** (first failure `k=2`, i.e. `a+i`) |
| P1.3 Digraph collisions (`अइ`, `अउ`, `क्ह`) | **CONFIRMED** | All 3 failed round-trip (`0`) in BOTH `sounds.hny` and `rupa.hny`; `toiast("क्ह") = "kha"`, `todevanagari(toiast("क्ह")) = "ख"`, `onemessage("क्ह", toiast("क्ह")) = 0` |
| P1.4 Repeated pipes (`|||`, `||||`) | **CONFIRMED** | `todevanagari("|||") = "॥"`, `todevanagari("||||") = "॥"`; both `sounds("|||") == sounds("॥।")` and `sounds("||||") == sounds("॥॥")` = `0` |
| P1.5 Curly-quoted English (`“speak”`) | **CONFIRMED** | `todevanagari("“speak”") = "“स्पेअक्”"` (IAST-overlapping English letters transliterated into Devanagari); ``todevanagari("`speak`") = "`speak`"`` |
| P1.6 Order sensitivity (`onemessage` swaps) | **CONFIRMED** | 64/64 `onemessage(deva, iast) == 1`; **63/63** distinct-sound swaps returned `0` (1 of 64 words had identical first two sounds) |
| P1.7 Stack B unknown glyphs | **CONFIRMED** | `fromiast("z") == fromiast("a")` (`1`), `toiast(fromiast("123")) = "aaa"`; `fromdeva("z")` → `a wall: the table has no key "z"`, `fromdeva("।")` → `a wall: the table has no key "।"`, `fromdeva("०")` → `a wall: cannot add a whole number and a list` |
| P1.8 Stack B 32-sound cap | **CONFIRMED** | `length(fz_s33) = 33`, `length(fromiast(toiast(fz_s33))) = 32`, `length(fromdeva(todeva(fz_s33))) = 32` |
| P1.9 Order invariance (`--orders 12`) | **CONFIRMED** | `The same answers in 12 other orders of the 504 lines.` (`r1_rupa_scripts.orders.log`) |
| Bonus (2048-byte cap in `sounds.hny`) | **FOUND** | `onemessage(fz_a2048, text([fz_a2048, "k"]))` returned `1` (silent truncation beyond 2048 bytes creates false-positive `onemessage` equivalence) |

## Reduced Findings

### F1.1 — IAST Digraph Collision Breaks Script Round-Trip (12 of 2,500 sound pairs)
```
-- the smallest case (one word)
ask onemessage("क्ह", toiast("क्ह"))
ask sounds(toiast("अइ")) == sounds("अइ")
ask sounds(toiast("अउ")) == sounds("अउ")
-- expected: 1 (record: HE-HGA-04 "Many scripts, one mathematics"; RULE.md "Write the Devanagari and let Honey write the IAST"; sounds.hny:339, rupa.hny:116)
-- seen: 0 for all three; toiast("क्ह") = "kha", todevanagari("kha") = "ख"; exhaustive 50x50 matrix = 2488/2500 pass, 12/2500 fail (a+i, a+u, and 10 unaspirated stop + h pairs) (ran: fuzz.sh run r1_sounds, r1_rupa_pairs)
-- verdict: a Choice for the founder (standard IAST uses a separator or disallows unjoined stop+h / a+i hiatus; either define an IAST escape/separator or specify domain as well-formed Sanskrit padapāṭha words)
```

### F1.2 — Repeated Pipes (`|||`, `||||`) Silently Collapsed to Single `॥` in `sounds.hny`
```
-- the smallest case
ask sounds("||||") == sounds("॥॥")
-- expected: 1 (record: RULE.md "। and | are one, ॥ and || one"; sounds.hny:292)
-- seen: 0; todevanagari("|||") = "॥", todevanagari("||||") = "॥" (ran: fuzz.sh run r1_sounds)
-- verdict: a fault of the grammar (sounds.hny:307 pr4 suppresses every '|' whose immediately preceding byte is '|', without checking run parity)
```

### F1.3 — Curly-Quoted English Transliterated into Devanagari (`RULE.md` vs `sounds.hny`)
```
-- the smallest case
ask bytes(todevanagari("“speak”"))
-- expected: "“speak”" carried as it stands (record: RULE.md Rule 5 "The founder's words are never put into Sanskrit. Quote them as he gave them, in “ ”, with the day" and "Anything else (English, “ ”) is carried as it stands")
-- seen: "“स्पेअक्”" (ran: fuzz.sh run r1_sounds)
-- verdict: a fault of the grammar (sounds.hny:303-305 tracks only backticks via bq(t, i), not “ ” quotes, so IAST-overlapping English letters inside “ ” are converted to Devanagari)
```

### F1.4 — Silent 2048-Byte Truncation Causes False-Positive `onemessage`
```
-- the smallest case
ask onemessage(fz_a2048, text([fz_a2048, "k"]))
-- expected: 0 or refusal/wall at >2048 bytes (record: RULE.md "A message of up to 2048 bytes"; sounds.hny:313)
-- seen: 1 (length(sounds(text([fz_a2048, "k"]))) = 2048; byte 2049 silently dropped) (ran: fuzz.sh run r1_sounds)
-- verdict: a fault of the grammar (sounds.hny:313 silent truncation lets divergent messages >2048 bytes pass onemessage; Devanagari UTF-8 hits 2048 bytes at ~682 glyphs)
```

### F1.5 — Stack B (`rupa.hny`) Script Layer Diverges from Stack A (`sounds.hny`)
```
-- the smallest case
ask fromiast("z") == fromiast("a")
ask bytes(toiast(fromdeva("।")))
ask length(fromiast(toiast(fz_s33)))
-- expected: consistent unknown-glyph handling and message capacity across HoneySpeak libraries (record: HE-HGA-04; RULE.md)
-- seen: fromiast("z") == fromiast("a") is 1 (unknown IAST silently becomes vowel 'a'); fromdeva("।") walls ("the table has no key '।'"); fromdeva("०") walls ("cannot add a whole number and a list"); toiast/todeva silently truncate at 32 sounds (ran: fuzz.sh run r1_rupa_scripts, r1_rupa_wall)
-- verdict: a fault of the grammar / a Choice for the founder (unify Stack A and Stack B sound-grid layers or explicitly specify Stack B's domain as single Sanskrit words <=32 sounds / <=64 bytes)
```

## Twelve-Pattern Check (`MISTAKES.md`)
1. Old method renamed: No — pure Honey V1 sound-grid oracle.
2. Built before reading: Checked — read `RULE.md`, `sounds.hny`, `rupa.hny`, `MISTAKES.md` first.
3. Beside, not in: Checked — tests `honeymcp/post/sounds.hny` and `rupa.hny` directly (read-only).
4. Counting promoted to decided: No — tallies reported as counts; every failure reduced to exact minimal case.
5. Wrong standing word: Checked — distinguished `decided 0`, `a wall`, and `a Choice`.
6. Wrong unit: Checked — generated directly over the 50 varṇamālā sound codes.
7. Tool not measured: Checked — Phase 0 planted-faults passed before Round 1; timed all runs (`148 ms` to `22.7 s`).
8. Given by hand, called found: Disclosed in `.pred.md` §3.
9. Chased, not changed: No — when 64 random seeds missed the 0.48% collision rate, switched to exhaustive 50×50 pair check.
10. Wrong yardstick: No — tested exact equational invariants, not percentages.
11. Unfaithful record: Checked — P1.2 explicitly reported as FAILED PREDICTION; pre-run SHA-256 verified OK.
12. Not listening: Checked — zero Python in project code, zero writes in `~/HoneyDev/`.
