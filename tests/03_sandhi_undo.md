# Round 3 Results: Sandhi Compile / Decompile Fuzz (`sounds.hny`)

Date: 2026-12-20
Pre-run predictions (immutable, verified OK): `tests/03_sandhi_undo.pred.md`
SHA-256: `ed6197fd49bd0205f961bca8b35b604abde4884236b3bd967bfb94d8633a56f2`
Logs: `fuzz/out/r3_sandhi_undo.log`, `fuzz/out/r3_sandhi_undo.orders.log`, `fuzz/out/r3_trunc_probe.log`, `fuzz/out/r3_wl64.log`

## After (Measured Results vs Predictions)

| Prediction | Status | Measured (ran) |
|---|---|---|
| P3.1 Seeded 100 `(L, R)` pairs in `decomp` | **CONFIRMED** | 8 fused (vowel sandhi), 92 split: **83/92 PASS, 9/92 FAIL** (`r3_sandhi_undo.log`, 1.36 s); first fail `["kiḍ", "ca", "kiṭ ca"]` |
| P3.2 Fused vowel sandhi outside `undo(a, b)` | **CONFIRMED** | `rāmāśvaḥ`, `rāmeti`, `dadhyatra`, `nāviti` all fuse into 1 token with no space/avagraha (`te + iti = "ta iti"` keeps a space; `te + api = "te'pi"` uses avagraha) |
| P3.3 `undo` 64-sound `wl` truncation | **CONFIRMED (via `r3_wl64`)** | Initial witness (`mahārājakumāra + gacchati`) had only 24 bytes; follow-up `mahārājakumāradakṣiṇad + dhāvatīti` gave `length(decomp) = 129`, where `decomp` contained `mahārājakumāradakṣiṇat hāvatīti` (`1`) but `undo` silently truncated at 64 sound-bytes and dropped it (`0`) |
| P3.4 Missing `b`/`ḍ` in `dlv` | **CONFIRMED** | `joiniast("ab", "kaḥ") = "ap kaḥ"` and `joiniast("ṣaḍ", "kaḥ") = "ṣaṭ kaḥ"`, yet `decomp` omits `"ab kaḥ"` (`0`) and `"ṣaṭ kaḥ"` (`0`) |
| P3.5 `8.3.32` `ṅ`/`ṇ` omission | **CONFIRMED** | `joiniast("prāṅ", "iti") = "prāṅ iti"` (not doubled), whereas `joiniast("tasmin", "iti") = "tasminn iti"` |
| P3.6 `8.4.63` missing `aṭ` guard | **CONFIRMED** | `joiniast("tat", "śma") = "tac chma"` (applies 8.4.63 even though `m` is not in `aṭ`) |
| P3.7 1-sound `L` edge case | **CONFIRMED (+ UNEXPECTED BUG FOUND)** | `joiniast("ḥ", "kaḥ") = "ḥ kaḥ"`, `joiniast("r", "kaḥ") = "ḥ kaḥ"`, **AND `joiniast("n", "a") = "nn a"`** — negative-underflow (`xv = 0 - 48 = -48`, even & `< 10`) falsely doubles standalone `"n"` with no preceding short vowel! |
| P3.8 Order invariance (`--orders 12`) | **CONFIRMED** | `The same answers in 12 other orders of the 274 lines.` (`r3_sandhi_undo.orders.log`) |

## Reduced Findings

### F3.1 — `decomp`/`undo` Omits Voiced Stops `b` and `ḍ` From Word-Final Decompilation (`dlv`)
```
-- the smallest case
ask bytes(joiniast("ab", "kaḥ"))
ask bytes(undo("ap", "kaḥ"))
ask bytes(joiniast("ṣaḍ", "kaḥ"))
ask bytes(undo("ṣaṭ", "kaḥ"))
-- expected: undo("ap", "kaḥ") contains "ab kaḥ"; undo("ṣaṭ", "kaḥ") contains "ṣaḍ kaḥ" (record: RULE.md "undo ... complete for the joins built"; 8.4.55 khari ca; sounds.hny:183 dlv)
-- seen: joiniast("ab", "kaḥ") = "ap kaḥ", undo("ap", "kaḥ") = "; ap kaḥ; "; joiniast("ṣaḍ", "kaḥ") = "ṣaṭ kaḥ", undo("ṣaṭ", "kaḥ") = "; ṣaṭ kaḥ; "; 9/92 split pairs failed in seeded fuzz (ran: fuzz.sh run r3_sandhi_undo)
-- verdict: a fault of the grammar (sounds.hny:183 dlv proposes t k ṭ p d g c n, omitting b [36] and ḍ [26] which are valid 8.2.39 word-final stops)
```

### F3.2 — `undo(a, b)` Silently Truncates Decompiled Output at 64 Sound-Bytes via `wl`
```
-- the smallest case
ask bytes(joiniast("mahārājakumāradakṣiṇat", "hāvatīti"))
ask occ(decomp(sw("mahārājakumāradakṣiṇad"), sw("dhāvatīti")), text(["|", sw("mahārājakumāradakṣiṇat"), " ", sw("hāvatīti"), "|"])) > 0
ask occ(text([undo("mahārājakumāradakṣiṇad", "dhāvatīti"), FILL]), "mahārājakumāradakṣiṇat hāvatīti") > 0
-- expected: both 1 (record: RULE.md "every pair of words that compiles to what is written"; sounds.hny:390)
-- seen: length(decomp) = 129, decomp contains the original pair (1), but undo silently truncates via wl (64 sound bytes) and drops it (0) (ran: fuzz.sh run r3_wl64)
-- verdict: a fault of the grammar (sounds.hny:225 wl caps output at 64 sound bytes; undo should use iast or report truncation)
```

### F3.3 — `undo(a, b)` Two-Argument Interface Cannot Decompile Fused Vowel Sandhi
```
-- the smallest case
ask bytes(joiniast("dadhi", "atra"))
ask bytes(joiniast("rāma", "iti"))
-- expected: defined decompilation contract for vowel sandhi (record: RULE.md "undo ... complete for the joins built"; sounds.hny:42 vjn, 390 undo)
-- seen: vjn fuses dīrgha (6.1.101), guṇa (6.1.87), vṛddhi (6.1.88), yaṇ (6.1.77), and o/au + vowel (6.1.78) into 1 token with no space/avagraha (8/100 seeded pairs), which cannot be split into undo's two arguments (a, b) (ran: fuzz.sh run r3_sandhi_undo)
-- verdict: not defined in the record / a Choice for the founder (clarify that undo(a, b) covers space/avagraha boundaries only, or add a single-token vowel-sandhi splitter)
```

### F3.4 — Standalone `"n"` Falsely Doubled Before a Vowel by Negative Index Underflow (`nj2`)
```
-- the smallest case
ask bytes(joiniast("n", "a"))
-- expected: "n a" (record: Pāṇini 8.3.32 ṅamo hrasvād aci ṅamuṇ nityam requires a preceding short vowel; sounds.hny:82)
-- seen: "nn a" (ran: fuzz.sh run r3_sandhi_undo)
-- verdict: a fault of the grammar (sounds.hny:86-87 njn computes by(a, length(a)-2) - 48 = -48 for 1-sound "n", and (-48 < 10) * ((-48 mod 2) == 0) evaluates to 1; requires xv >= 0)
```

### F3.5 — `8.3.32` (`ṅ`/`ṇ` Doubling) Omitted and `8.4.63` (`śaś cho 'ṭi`) Missing `aṭ` Guard
```
-- the smallest case
ask bytes(joiniast("prāṅ", "iti"))
ask bytes(joiniast("tat", "śma"))
-- expected: "prāṅṅ iti" (8.3.32 applies to ṅam = ṅ, ṇ, n) and "tac śma" / no ch without following aṭ (8.4.63 śaś cho 'ṭi)
-- seen: "prāṅ iti" and "tac chma" (ran: fuzz.sh run r3_sandhi_undo)
-- verdict: a fault of the grammar (sounds.hny:63 jn2 omits ṅ/ṇ; sounds.hny:56 sj2 does not check that the sound after ś belongs to aṭ)
```

## Twelve-Pattern Check (`MISTAKES.md`)
1. Old method renamed: No — pure Honey V1 sound-based sandhi fuzzer.
2. Built before reading: Checked — read `sounds.hny` sandhi/decomp code and `RULE.md` first.
3. Beside, not in: Checked — tests `honeymcp/post/sounds.hny` directly (read-only).
4. Counting promoted to decided: No — counts reported as tallies; every failure reduced.
5. Wrong standing word: Checked — noted `a wall` on empty `decomp("", ...)` in `r3_trunc_probe`.
6. Wrong unit: Checked — generated directly from varṇamālā sound indices.
7. Tool not measured: Checked — timed all runs (`165 ms`, `206 ms`, `1359 ms`).
8. Given by hand, called found: Disclosed in `.pred.md` §3.
9. Chased, not changed: No.
10. Wrong yardstick: No.
11. Unfaithful record: Checked — noted initial P3.3 witness didn't exceed 64 bytes and recorded follow-up `r3_wl64`; pre-run SHA-256 verified OK.
12. Not listening: Checked — zero Python in project code, zero writes in `~/HoneyDev/`.
