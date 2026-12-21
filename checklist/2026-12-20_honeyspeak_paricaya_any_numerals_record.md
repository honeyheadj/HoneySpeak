# HoneySpeak Unified Reverse Analyzer (`paricaya_any`) & Numeral-Quantified Layer 4→5 Checklist Record

Date: 2026-12-20
Workspace: `/home/kingchipo/AGDEV/honeyspeak/`
Read-only boundary: `/home/kingchipo/HoneyDev/` (zero writes performed).

## Verified Deliverables (Round 22 — 100% First-Run Sweep)
- [x] Pre-hashed Round 22 prediction sheet (`tests/22_paricaya_any_numerals_l45.pred.md`, SHA-256 `5df496550391f16f2f2b494ff7852c352fd6e21486871ae4d35614a3d63c69a0` verified OK; all **22/22** `.pred.md` files R1–R22 verified OK).
- [x] Unified bilingual reverse analyzer **`paricaya_any(t)`** in `src/tour.hny` (190 lines), backed by factored `pa_hits`/`pe_hits` in `src/unified/rupa_engine.hny` (1,044 lines) and hoisted numeral constants in `src/unified/core.hny` (335 lines):
  - **12/12** forms PASS across all 7 grammatical strata (10-lakāra finite, derived `san`/`yaṅ`, kṛdanta/`kṛtya`, `sarvanāman` pronouns, `saṃkhyā` numerals, consonant-stem nouns, dynamic `tatpuruṣa` compounds; Devanagari == IAST) + **1/1** planted non-word (`कखगघ` → `readings 0`) (`P22.1`).
- [x] Numeral-quantified Layer 4→5 2D rendering in `src/scene.hny` (200 lines) + `src/unified/film.hny` (97 lines):
  - **5/5** valid (`एकः`..`पञ्च`, `kn = 0..4`), **4/4** planted number/gender agreement walls (`1.4.21–22`, `1.2.51`), 259,201-byte 480×270 RGB script invariance, and **2/2** pixel count differentiations (`3 ≠ 4` sages, `4 ≠ 5` swans) (`P22.2`).
- [x] Numeral-quantified Layer 4→5c 3D rendering in `src/tour.hny` + `src/unified/tour3d.hny` (119 lines):
  - **3/3** valid (`द्वौ पर्वतौ स्तः`, `चत्वारि गृहाणि सन्ति`, `पञ्च वृक्षाः सन्ति`), **3/3** planted numeral walls, 115,201-byte 320×180 3D RGB script invariance, and 3D pixel differentiation (`4 houses + 5 trees ≠ 3 houses + 3 trees`) (`P22.3`).
- [x] Zero regressions across all 13 prior suites (`r9`–`r21`: all `EXIT=0`, all `R*_ALL_PASS = 1`) + Round 22 `--orders 12` invariance across all 10 merged libraries (`2,445` source lines / `1,846` active merged lines, `11m16.552s`) (`P22.4`).
- [x] Round 22 report written (`tests/22_paricaya_any_numerals_l45.md`) and spec updated to **v1.0-rc8** (`spec/HONEYSPEAK_SPEC.md`).
