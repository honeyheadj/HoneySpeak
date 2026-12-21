# Round 1 Pre-Run Predictions: Script & Sound-Grid Fuzz (`sounds.hny` & `rupa.hny`)

Date: 2026-12-20
Workspace: `/home/kingchipo/AGDEV/honeyspeak/` (read-only joins from `/home/kingchipo/HoneyDev/honeymcp/post/`)

## 1. Read (before building)
- `/home/kingchipo/HoneyDev/honeymcp/post/RULE.md`: "The grammar names no glyph ('Many scripts, one mathematics', HE-HGA-04)." / "Since 17 December 2026 they must also be one message sound for sound, in order (the Honey API's `onemessage`, below)" / "Anything else (English, “ ”) is carried as it stands. A message of up to 2048 bytes."
- `/home/kingchipo/HoneyDev/honeymcp/post/sounds.hny`: `kv`, `tok`, `pr4`, `bq`, `sounds`, `iast`, `devanagari`, `toiast`, `todevanagari`, `onemessage`.
- `/home/kingchipo/HoneyDev/honeymcp/post/rupa.hny`: `IX`, `ixt`, `fromiast`, `toiast`, `DXI`, `DXK`, `fromdeva`, `todeva`.
- `/home/kingchipo/HoneyDev/HoneySound/intelligence_model/MISTAKES.md`: 12 patterns.

## 2. Existing files continued
- Continues Phase 0 harness `/home/kingchipo/AGDEV/honeyspeak/fuzz/fuzz.sh` and planted-fault baselines (`p0_sounds.log`, `p0_rupa.log`).
- Probes read-only `/home/kingchipo/HoneyDev/honeymcp/post/sounds.hny` (Stack A) and `/home/kingchipo/HoneyDev/honeymcp/post/rupa.hny` (Stack B).

## 3. From my hand (everything constructed here)
- Seeded LCG generator in Honey V1 (`r1_sounds.hny`, `r1_rupa_scripts.hny`) over the 50 varṇamālā sound indices `0..49` (generating 64 random 2-to-5-sound words directly from sound codes, never from LLM-remembered Sanskrit).
- Targeted boundary probes derived from reading `sounds.hny` and `rupa.hny`:
  - Hiatus and stop+`h` pairs (`a+i`, `a+u`, `k+h`, `t+h`, `p+h`, `ṭ+h`, etc.)
  - Repeated pipes (`||`, `|||`, `||||`) vs Devanagari double dandas (`॥`, `॥॥`)
  - Backtick literals (`` `rāmaḥ` ``, `` `k` ``, `` `|` ``) vs curly-quoted English (`“honey speak”`)
  - Digits (`०-९` vs `0-9`), danda (`।` vs `|`), `ṃ` vs `ṁ`
  - Unrecognized glyphs in Stack B (`fromiast`, `fromdeva`) and length limits (`>64` bytes / `>32` sounds in Stack B; `>2048` bytes in Stack A).

## 4. Predictions (committed before running)
- **P1.1 (Random varṇamālā round-trip — Devanagari):** Over 64 seeded sound words `s` in `0..49`, `sounds(devanagari(s)) == s` will **PASS 64/64** in Stack A and `fromdeva(todeva(s)) == s` will **PASS 64/64** in Stack B (except possibly if `s` contains avagraha/signs in odd spots — predict >= 60/64, and specifically predict **0 failures** for `devanagari` round-trip in Stack A, OR failures ONLY if a consonant+matra or sign interacts unexpectedly).
  - Wait — be concrete: predict **64/64 PASS** for `sounds(devanagari(s)) == s` in Stack A and **64/64 PASS** for `fromdeva(todeva(s)) == s` in Stack B.
- **P1.2 (Random varṇamālā round-trip — IAST):** Over 64 seeded sound words `s` in `0..49`, `sounds(iast(s)) == s` (Stack A) and `fromiast(toiast(s)) == s` (Stack B) will **FAIL (< 64/64)** whenever the generator emits an adjacent `(a, i)`, `(a, u)`, or `(unaspirated stop, h)` pair, because IAST digraph parsing greedily merges them into `ai` (11), `au` (13), or the aspirated stop (`kh`, `gh`, `ch`, `jh`, `ṭh`, `ḍh`, `th`, `dh`, `ph`, `bh`).
- **P1.3 (Exact targeted digraph collisions):** In BOTH Stack A and Stack B, `sounds(toiast("अइ")) == sounds("अइ")`, `sounds(toiast("अउ")) == sounds("अउ")`, and `sounds(toiast("क्ह")) == sounds("क्ह")` will all evaluate to **`0` (FAIL)**, and `onemessage("क्ह", toiast("क्ह"))` will evaluate to **`0` (FAIL)**.
- **P1.4 (Pipe chaining bug in `sounds.hny`):** `sounds("|||") == sounds("॥।")` and `sounds("||||") == sounds("॥॥")` will both evaluate to **`0` (FAIL)** because `pr4` skips every `|` preceded by `|` regardless of parity.
- **P1.5 (Curly-quoted English in `sounds.hny`):** `todevanagari("“speak”")` will NOT carry `"speak"` as Latin (contrary to `RULE.md`'s "Anything else (English, “ ”) is carried as it stands"), instead converting IAST-overlapping letters (`s p e a k`) into Devanagari (`“स्पेअक्”` or similar), whereas ``todevanagari("`speak`")`` WILL carry `` `speak` `` verbatim.
- **P1.6 (Order sensitivity — Property 2):** For all 64 seeded pairs `(deva, iast)` without digraph collision, `onemessage(deva, iast) == 1`; swapping two distinct sounds in `s` yields `onemessage(deva(s), iast(swap(s))) == 0` for **100%** of distinct-sound swaps.
- **P1.7 (Stack B unknown-glyph divergence):** In `rupa.hny`, `fromiast("z")` will silently return sound `0` (`"a"`, i.e., `toiast(fromiast("z")) == "a"`), while `fromdeva("z")` will **WALL** (missing key in `DXK`).
- **P1.8 (Stack B length cap):** In `rupa.hny`, a 33-sound sequence passed to `toiast`/`todeva` will silently truncate to 32 sounds (`length(fromiast(toiast(s33))) == 32`).
- **P1.9 (Order invariance):** Running `r1_sounds.hny` with `--orders 12` will produce **0 disagreements** across all 12 evaluation orders.
