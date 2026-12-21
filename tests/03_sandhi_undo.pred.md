# Round 3 Pre-Run Predictions: Sandhi Compile / Decompile Fuzz (`sounds.hny`)

Date: 2026-12-20
Workspace: `/home/kingchipo/AGDEV/honeyspeak/` (read-only joins from `/home/kingchipo/HoneyDev/honeymcp/post/`)

## 1. Read (before building)
- `/home/kingchipo/HoneyDev/honeymcp/post/sounds.hny`: `vjn` (lines 31–42), `mjn`/`sjn`/`sj2` (44–56), `jn`/`jnp`/`jn2` (60–63), `hjn`/`hj2` (66–79), `njn`/`nj2` (82–87), `rjn`/`rj2` (90–93), `dlv`/`lv`/`rv`/`seen`/`pada`/`decomp` (183–204), `wl` (225), `undo` (389–390).
- `/home/kingchipo/HoneyDev/honeymcp/post/RULE.md`: `joindevanagari`, `joiniast`, `undo` ("complete for the joins built").

## 2. Existing files continued
- Continues Round 2 (`tests/02_forms_cross_oracle.md`) and Phase 0 harness (`fuzz/fuzz.sh`, `fuzz/planted_fault_sounds.hny`).
- Probes read-only `/home/kingchipo/HoneyDev/honeymcp/post/sounds.hny`.

## 3. From my hand (everything constructed here)
- Seeded Honey V1 generator (`fuzz/r3_sandhi_undo.hny`) constructing 100 pairs `(L, R)` directly from varṇamālā sound codes (using valid 3-to-4-sound stems ending in vowels, stops `k/g/c/ṭ/ḍ/t/d/p/b`, nasals `m/n/ṅ/ṇ`, `r`, `ḥ`, and `saḥ`/`eṣaḥ`, paired with words beginning in all 50 sounds `0..46`).
- Helper in Honey V1 that splits a joined sound sequence at its first space (or before avagraha `sb(49)`) into `(A, B)`, then checks `occ(decomp(A, B), text(["|", L, " ", R, "|"])) > 0` AND checks `occ(text([undo(iast(A), iast(B)), FILL]), text([iast(L), " ", iast(R)])) > 0`.
- Targeted probes for:
  1. Fused vowel sandhi (no space/avagraha: `dīrgha`, `guṇa`, `vṛddhi`, `yaṇ`, `o/au + V`).
  2. `undo` 64-sound `wl` truncation when `decomp` produces >64 sound-bytes.
  3. Missing stop proposals in `dlv` (`b` vs `p` before hard stop, e.g., `ab + kaḥ` → `ap kaḥ`; `ḍ` vs `ṭ` before hard stop, e.g., `ṣaḍ + kaḥ` → `ṣaṭ kaḥ`).
  4. `8.3.32` `ṅ`/`ṇ` doubling omission (`prāṅ + iti` stays `prāṅ iti` instead of `prāṅṅ iti`).
  5. `8.4.63` `śaś cho 'ṭi` over-application (`tat + śma` → `tac chma`, ignoring `aṭ` condition).
  6. Single-sound `L` edge case (`length(L) == 1`: `"ḥ"`, `"n"`, `"r"`).

## 4. Predictions (committed before running)
- **P3.1 (Space-preserving pairs in `decomp`):** Among the 100 seeded `(L, R)` pairs whose `jn(L, R, 1)` preserves a space or avagraha boundary, `decomp(A, B)` will recover `(L, R)` for **most (> 80%)** pairs, but will **FAIL (< 100%)** on pairs where `L` ends in `b` (`36`) or `ḍ` (`26`) before a hard consonant (because `dlv` omits `b` and `ḍ`), or where `L` ends in a vowel + `s` (if tested; we test `ḥ` not `s`).
- **P3.2 (Fused vowel sandhi cannot be passed to `undo(a, b)`):** Vowel pairs triggering 6.1.101 (`dīrgha`), 6.1.87 (`guṇa`), 6.1.88 (`vṛddhi`), 6.1.77 (`yaṇ`), or 6.1.78 with `o`/`au` (`nau + iti` → `nāviti`) fuse into 1 token with no space and no avagraha, so `undo(a, b)` has no boundary to split on — **100% of such vowel joins are outside `undo(a, b)`'s two-argument interface**.
- **P3.3 (`undo` 64-sound truncation drops valid candidates):** For two longer words whose boundary has many valid decompilations (e.g., `"mahārājā"`, `"gacchati"`, or `"rāmo"`, `"gacchati"` with 10-sound words), `length(decomp(A, B)) > 64` while `length(undo(a, b))` truncates via `wl` (64 sound bytes), causing `decomp` to contain `(L, R)` while `undo` drops it!
- **P3.4 (Missing `b`/`ḍ` in `dlv`):** `joiniast("ab", "kaḥ")` produces `"ap kaḥ"`, and `decomp(sw("ap"), sw("kaḥ"))` will **NOT** contain `"ab kaḥ"` (0), even though `joiniast("ab", "kaḥ") == "ap kaḥ"` and `ab` obeys 8.2.23 (`pada == 1`). Same for `joiniast("ṣaḍ", "kaḥ") == "ṣaṭ kaḥ"`.
- **P3.5 (`8.3.32` `ṅ`/`ṇ` omission):** `joiniast("prāṅ", "iti")` will return `"prāṅ iti"` (not doubled `"prāṅṅ iti"`), and `joiniast("tasmin", "iti")` will return `"tasminn iti"` (doubled).
- **P3.6 (`8.4.63` missing `aṭ` guard):** `joiniast("tat", "śma")` will return `"tac chma"` (applies 8.4.63 even though `m` is not in `aṭ`).
- **P3.7 (1-sound `L` edge case):** `joiniast("ḥ", "kaḥ")` and `joiniast("r", "kaḥ")` will run without walling, and `length(L) == 1` will exercise `by(a, -1) == 0` (`xv = -48`) in `hjn`/`rjn`, yielding `"ḥ kaḥ"` / `"ḥ kaḥ"` (or malformed `ra2`).
- **P3.8 (Order invariance):** Running `r3_sandhi_undo.hny` with `--orders 12` produces identical answers across all 12 orders.
