# HoneySpeak Consonant-Sandhi Sūtras & `i`/`u`/`ṛ` Stems Checklist Record

Date: 2026-12-20
Workspace: `/home/kingchipo/AGDEV/honeyspeak/`
Read-only boundary: `/home/kingchipo/HoneyDev/` (zero writes performed).

## Verified Deliverables (Round 11)
- [x] Pre-hashed Round 11 prediction sheet (`tests/11_consonant_sutras_stems.pred.md`, SHA-256 `887d85012a23d72ae5c7d7ae721acf7e94fc4992d444e1f6249bc66fdf88d443` verified OK; all 11 `.pred.md` files R1–R11 verified OK).
- [x] Layer 2 `i`/`u`/`ṛ` noun declensions added in `src/unified/core.hny` (222 lines):
  - 120/120 exact forms across `muni` (masc `i`), `mati` (fem `i`), `guru` (masc `u`), `dhenu` (fem `u`), `pitṛ` (masc `ṛ`) + `mātṛ` (fem `ṛ`) + 8/8 `8.4.2` `natva` (`hariṇā`/`harīṇām`/`guruṇā`/`gurūṇām` vs `muninā`/`munīnām`/`bhānunā`/`bhānūnām`) + 5/5 bilingual `vkvak`.
- [x] Layer 3 tripādī consonant-sandhi sūtra compiler in `src/speak.hny` (169 lines):
  - Compiles & chains 7 actual Pāṇini consonant sūtras (`8.2.30`, `8.2.39`, `8.4.40`, `8.4.41` via `vkcy`, `8.4.55` via `vkcy`, `8.4.45`, `8.4.60`) via `vstep`.
  - **1,840/1,840 exhaustive cross-oracle PASS** (`920/920` Devanagari + `920/920` IAST matching `sjn`), plus 7/7 classical witnesses and 2/2 planted sūtra faults caught.
- [x] Layer 4–5 expansion in `src/scene.hny` (20 nouns: `+muni, guru, pitṛ`) & `src/unified/film.hny`: bilingual scene parsing, 1.4.21–22 disagreement wall (`पिता गच्छन्ति`), and 480×270 RGB script invariance PASS.
- [x] Zero regressions across Round 9 (`9.187 s`) and Round 10 (`12.908 s`) + `--orders 12` invariance across all 10 merged libraries (`1,700` source lines / `1,237` active merged lines, `1m4.495s`).
- [x] Round 11 report written (`tests/11_consonant_sutras_stems.md`) and spec updated to **v0.7** (`spec/HONEYSPEAK_SPEC.md`).
