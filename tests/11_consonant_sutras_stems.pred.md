# Round 11 Pre-Run Predictions: Consonant-Sandhi Sūtra Compilation & `i`/`u`/`ṛ` Noun Declensions

Date: 2026-12-20
Workspace: `/home/kingchipo/AGDEV/honeyspeak/` (all `/home/kingchipo/HoneyDev/` files untouched, read-only)

## 1. Read (before building)
- `src/unified/core.hny` (`sjn`, `sj2`, `pal`, `ret`, `nrow`, `ncol`, `k30`, `nn`, `natva`, `ENDA`, `ENDI`, `ENDS`)
- `src/speak.hny` (`vkr`, `vkcy`, `vklw`, `vout`, `vfires`, `vrmatch`, `vkread`)
- `src/scene.hny` (`SCN`, `SCG`, `sninfo`, `scene`, `scene_check`)

## 2. Existing files extended (strictly inside `/home/kingchipo/AGDEV/honeyspeak/`)
- `src/unified/core.hny`: add Pāṇinian declensions for masculine/feminine `i`-stems (`muni`/`hari`/`mati`), masculine/feminine `u`-stems (`guru`/`bhānu`/`dhenu`), and masculine/feminine `ṛ`-stems (`pitṛ`/`mātṛ`), with `8.4.2` `natva` on ins.sg (`hariṇā`/`guruṇā`) and gen.pl (`harīṇām`/`gurūṇām`/`pitṝṇām`), dispatched cleanly inside `nn(s, k, g)` with zero impact on existing `a`/`as`/`ā`/`ī` stems.
- `src/speak.hny`: extend `vkr`/`vkcy`/`vklw`/`vkread` to compile & execute Pāṇini's 7 tripādī consonant-sandhi sūtras directly from Devanagari or IAST (`8.2.30` `चोः कुः`, `8.2.39` `झलाम् जश्`, `8.4.40` `स्तोः श्चुना श्चुः`, `8.4.41` `ष्टुना ष्टुः` via `vkcy` `anuvṛtti`, `8.4.55` `चर् खरि` via `vkcy` `anuvṛtti`, `8.4.45` `यरः अनुनासिके अनुनासिकः`, `8.4.60` `तोः लि लः`).
- `src/scene.hny`: append `muni` (masc `i`-stem), `guru` (masc `u`-stem), and `pitṛ` (masc `ṛ`-stem) at IDs `18..20` (keeping IDs `1..17` untouched) so Layer 4 `scene` parses real `i`/`u`/`ṛ`-stem actors (`मुनिः`, `गुरुः`, `पिता`, `मुनेः`, `गुरोः`, `पितुः`, `मुनौ`, `गुरौ`, `पितरि`).

## 3. Predictions (committed before implementing or running)
- **P11.1 (5 new Pāṇinian `i`/`u`/`ṛ` noun paradigms — 120/120 exact forms + `8.4.2` `natva` + `vkvak`):**
  - `muni` (masc `i`, 24/24), `mati` (fem `i`, 24/24), `guru` (masc `u`, 24/24), `dhenu` (fem `u`, 24/24), `pitṛ` (masc `ṛ`, 24/24), plus `mātṛ` fem `ṛ` acc.pl `mātṝḥ` vs `pitṝn` = **120+ exact textbook forms**.
  - `8.4.2` `natva` checks: `hariṇā`/`harīṇām` vs `muninā`/`munīnām`, `guruṇā`/`gurūṇām` vs `bhānunā`/`bhānūnām`, `pitṝṇām`/`mātṝṇām` (`8/8` PASS).
  - `vkvak` accepts `मुनि`/`गुरु`/`पितृ`/`मति`/`धेनु` identically in Devanagari & IAST (`5/5` PASS).
- **P11.2 (Exhaustive 920 × 2 = 1,840 Consonant-Sandhi Differential Cross-Oracle: compiled Pāṇini sūtras vs `sjn`):**
  - Chaining Pāṇini's 7 Sanskrit consonant-sandhi sūtras compiled directly by `vkr`/`vkcy` (`8.2.30` `चोः कुः` → `8.2.39` `झलाम् जश्` → `8.4.40` `स्तोः श्चुना श्चुः` → `8.4.41` `ष्टुना ष्टुः` via `anuvṛtti` → `8.4.55` `चर् खरि` via `anuvṛtti` → `8.4.45` `यरः अनुनासिके अनुनासिकः` → `8.4.60` `तोः लि लः`) will match `core.hny`'s `sjn` on **920 / 920** stop-initial pairs (`20 non-nasal stops × 46 following sounds y ∈ 0..45`), identically whether the 7 sūtras are written in Devanagari OR IAST (**1,840 / 1,840 PASS**)!
  - Named classical witnesses: `vāc + īśa → vāg īśa`, `sat + cit → sac cit`, `tat + ṭīkā → taṭ ṭīkā`, `vāk + maya → vāṅ maya`, `tat + laya → tal laya`, `sat + jana → saj jana`, `manas + calati` (`8.4.40` `s → ś` before `c`!) = **7/7 PASS**.
  - 2 planted sūtra faults (omitting `8.2.30` breaks `vāc + īśa`; omitting `8.4.40` breaks `sat + cit`) both caught!
- **P11.3 (Layer 4 `scene` + Layer 5 480×270 RGB script invariance with `muni`/`guru`/`pitṛ`):**
  - `scene(["मुनिः", "वनात्", "ग्रामम्", "आगच्छति", ...])`, `scene(["गुरुः", "पर्वतात्", "तडागम्", "अवरोहति", ...])`, `scene(["पिता", "ग्रामम्", "गच्छति", ...])` parse identically in Devanagari & IAST (`[18,0,5,4,0,8,0]`, `[19,0,6,3,0,9,0]`, `[20,0,5,0,0,1,0]`) and wall on 1.4.21–22 disagreement (`पिता गच्छन्ति`).
- **P11.4 (Zero regressions across Rounds 9 & 10 + `--orders 12` invariance across all 10 merged libraries):**
  - Round 9 (392 vowel-sandhi sūtra checks + 72 noun forms) and Round 10 (3D ray-rule tour) continue to pass 100% unchanged.
  - `--orders 12` on the expanded 10-library stack + Round 11 suite produces identical answers across all 12 shuffled orders.
