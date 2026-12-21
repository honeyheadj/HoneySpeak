# Round 7 Pre-Run Predictions: Unified Single-Stack Cross-Layer Fuzz (`src/unified/` + `src/`)

Date: 2026-12-20
Workspace: `/home/kingchipo/AGDEV/honeyspeak/` (all `/home/kingchipo/HoneyDev/` sources read-only)

## 1. Read (before building)
- `src/unified/core.hny`, `src/unified/sandhi_tools.hny`, `src/unified/rupa_engine.hny`
- `src/vcheck.hny`, `src/speak.hny`, `src/scene.hny`, `src/tour.hny`
- `spec/MODEL_ANSWERS.md` (`HE-1`/`HE-HGA-04`, `HE-AUD-01`, `HE-OPN-02`, `HE-RTR-01`)

## 2. Existing files continued
- Continues Round 6 (`tests/06_patches_verify.md`) and lifts the two-stack split documented in `RULE.md` / `HONEYSPEAK_SPEC.md` §1 by joining all 7 HoneySpeak libraries into one unified program.

## 3. From my hand (everything constructed here)
- `fuzz/r7_unified_fuzz.hny` (joins all 7 libraries: `core.hny`, `sandhi_tools.hny`, `rupa_engine.hny`, `vcheck.hny`, `speak.hny`, `scene.hny`, `tour.hny`):
  1. **Cross-Codec Differential Oracle:** 64 seeded 2-to-5-sound varṇamālā words + all 12 colliding digraph pairs (`a+i`, `a+u`, 10 `stop+h`) verifying exact equivalence between the word-level codec (`fromany`/`toiast`/`todeva`) and the message-level codec (`sounds`/`iast`/`devanagari`/`msg_to_iast`/`todevanagari`/`onemessage`).
  2. **Cross-Layer Verb-to-Sandhi-to-Message Oracle:** 30 seeded built Dhātupāṭha roots verified across `pform` (3sg), `mform` (imp 1sg), `vreal`, `onemessage(todeva, toiast)`, and `jn` + `decomp` (`rāmaḥ + verb`).
  3. **Cross-Layer Bilingual Sentence Oracle:** `scene`/`scene_check`, `tour`/`tour_check`, `parse3`, `vkvak`, `vkr`/`vklw`, `undo`/`undo1`, and `paricaya` executing side-by-side in one program on both Devanagari and IAST inputs.
  4. **Planted faults:** swapped sounds (`onemessage`), nonce verb (`vreal`), duplicate kāraka (`scene_check`), duplicate specifier (`vkvak`), and 1.4.21–22 disagreement (`tour_check`).

## 4. Predictions (committed before running)
- **P7.1 (Zero-collision 7-library merge):** `hny merge` of all 7 libraries + `r7_unified_fuzz.hny` succeeds with 0 parse/redefinition errors.
- **P7.2 (Word-codec vs Message-codec exact isomorphism):**
  - Across 64 seeded sound words: **64/64 PASS** on `onemessage(todeva(w), toiast(w))`, `msg_to_iast(todeva(w)) == toiast(w)`, `todevanagari(toiast(w)) == todeva(w)`, and `fromany(iast(w)) == w`.
  - Across all 12 colliding digraph pairs: **12/12 PASS** with identical `·`-separated output in both `toiast` and `msg_to_iast`.
- **P7.3 (Cross-layer 30-root Dhātupāṭha → `vreal` + `onemessage` + `jn`/`decomp`):**
  - **30/30 PASS** on `onemessage(todeva(f), toiast(f)) == 1` for both 3sg present and 1sg imperative.
  - **30/30 PASS** on `vreal(pform) > 0` AND **30/30 PASS** on `vreal(mform imp1s) > 0` (including the post-R6 `unav` fix!).
  - For every verb whose `jn(rāmaḥ, verb, 1)` keeps a space (non-vowel-initial `verb`, or `aḥ + V` without avagraha), **100%** of split pairs recover `rāmaḥ + verb` via `decomp`.
- **P7.4 (Cross-layer bilingual sentence & program parity):** `scene(Deva) == scene(IAST)`, `tour(Deva) == tour(IAST)`, `parse3(Deva) == parse3(IAST)`, `vkvak(Deva) == vkvak(IAST)`, `paricaya(Deva) == paricaya(IAST)` all return **`1`**.
- **P7.5 (Planted faults still caught in unified stack):** All 5 planted faults return expected `0` / refusal / wall string.
- **P7.6 (Order invariance across full 7-library unified stack):** `--orders 12` on `r7_unified_orders.hny` (all 7 libraries merged!) produces identical answers across all 12 evaluation orders.
