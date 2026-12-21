# HoneySpeak Extended Reverse Analysis (`paricaya_ext`) & Compound/Pronoun Layer 4→5 Checklist Record

Date: 2026-12-20
Workspace: `/home/kingchipo/AGDEV/honeyspeak/`
Read-only boundary: `/home/kingchipo/HoneyDev/` (zero writes performed).

## Verified Deliverables (Round 21)
- [x] Pre-hashed Round 21 prediction sheet (`tests/21_paricaya_ext_compounds.pred.md`, SHA-256 `b29cd8f8c1f781f8aae5cd951d956bdcf581eb0ede13879f578fe8be1ca39211` verified OK; all **21/21** `.pred.md` files R1–R21 verified OK).
- [x] Extended bilingual reverse analyzer **`paricaya_ext(t)`** in `src/unified/rupa_engine.hny` (1,040 lines) across all 2,229 Dhātupāṭha roots:
  - **12/12** derived finite `laṭ` forms PASS (`कर्मणि` 3/3, `णिच्` 3/3, `सन्` 3/3, `यङ्` 3/3, Devanagari == IAST) (`P21.1`).
  - **12/12** kṛdanta & `kṛtya` forms PASS across all 9 categories (`तुमुन्`, `क्त`, `क्तवतु`, `क्त्वा`, `शतृ`, `शानच्`, `तव्य`, `अनीयर्`, `कृत्य`) + **2/2** planted faults (`P21.2`).
  - Caught & fixed latent Round 16 bug in `sanac_pas(r, g)` (`psg(r, g, 0)` → `psg(r, 0, ngh(r, g))`) and added 1-sound root `cl(...)` guards to `c0`, `mit`, `cb3`, `k_nas37`, `yn_c0`, `ky_por`.
- [x] Dynamic Pāṇinian **`tatpuruṣa` compound resolution** (`2.1.22` + `2.4.26` + `8.2.7` + `snc_join`) in `src/scene.hny` (175 lines) & `src/tour.hny` (143 lines):
  - **3/3** 2D compound scenes (preserving `"a choice"` standing on syncretic `पर्वतवने`) + 480×270 `film_rgb_hex` script-to-pixel invariance (259,201 bytes/channel) + planted goal fault (`P21.3`).
- [x] Explicit **`asmad`/`yuṣmad` `1.4.105–107` pronoun agreement** + 3D compounds in `src/tour.hny`:
  - **4/4** valid 3D compound/pronoun tours + **4/4** planted pronoun-verb agreement/duplicate-`kartṛ` walls + 320×180 `tour3d_rgb_hex` script-to-pixel invariance (115,201 bytes/channel) (`P21.4`).
- [x] Hoisted pronoun constants in `src/unified/core.hny` (328 lines) for a **4.6× stack-wide speedup** (`1m49.592s` → `24.079 s`).
- [x] Zero regressions across all 12 prior suites (`r9`–`r20`: all `EXIT=0`, all `R*_ALL_PASS = 1`) + Round 21 `--orders 12` invariance across all 10 merged libraries (`2,359` source lines / `1,776` active merged lines, `5m31.434s`) (`P21.5`).
- [x] Round 21 report written (`tests/21_paricaya_ext_compounds.md`) and spec updated to **v1.0-rc7** (`spec/HONEYSPEAK_SPEC.md`).
