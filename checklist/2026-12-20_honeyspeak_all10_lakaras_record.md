# HoneySpeak All 10 Classical Lakāras & Multi-Lakāra `paricaya_all` Checklist Record

Date: 2026-12-20
Workspace: `/home/kingchipo/AGDEV/honeyspeak/`
Read-only boundary: `/home/kingchipo/HoneyDev/` (zero writes performed).

## Verified Deliverables (Round 15)
- [x] Pre-hashed Round 15 prediction sheet (`tests/15_all10_lakaras_paricaya.pred.md`, SHA-256 `145a3766901fe205ee57495d991e1947ca34b0d8fa77103054283cf5ba50e190` verified OK; all 15 `.pred.md` files R1–R15 verified OK).
- [x] Lakāra #9 of 10 — `lṛṅ` conditional (`lrn`, `lrn_caus`, `lrn_pas` in `src/unified/rupa_engine.hny`): **30/30** forms PASS (`[12, 9, 9]`).
- [x] Lakāra #10 of 10 — `āśīrliṅ` benedictive (`asl`, `asl_caus`, `asl_pas` in `src/unified/rupa_engine.hny`, 894 lines): **54/54** forms PASS (`[22, 9, 14, 9]`).
- [x] **All 10/10 classical Pāṇinian lakāras** live in bilingual `vkvak` (`src/speak.hny`, 173 lines): `लट्, विधिलिङ्, लोट्, लङ्, लृट्, लिट्, लुट्, लुङ्, आशीर्लिङ्, लृङ्` verified on `भू` + bilingual parity + duplicate-lakāra refusal (`[10, 1, 1, 1]`).
- [x] Multi-lakāra reverse morphological analyzer `paricaya_all(t)` across all 10 classical lakāras & all 2,229 Dhātupāṭha roots:
  - **12/12** forms spanning all 10 lakāras (incl. `diś` `sa`-aorist `अदिक्षत्` and `duh` Grassmann `sa`-aorist `अधुक्षत्`) + bilingual Devanagari/IAST parity + **2/2** planted faults caught (`26.990 s`).
  - Documented Honey V1 runtime discoveries (`[a, b] at cond` eager evaluation vs `until` true short-circuiting, nested-list `at` flattening, and `ks`-packed zero-inner-`until` scanning).
- [x] Zero regressions across Rounds 9, 10, 11, 12, 13, and 14 (`EXIT=0`, all `ALL_PASS=1`) + Round 15 `--orders 12` invariance across all 10 merged libraries (`2,011` source lines / `1,444` active merged lines, `5m29.120s`).
- [x] Round 15 report written (`tests/15_all10_lakaras_paricaya.md`) and spec updated to **v1.0-rc1** (`spec/HONEYSPEAK_SPEC.md`).
