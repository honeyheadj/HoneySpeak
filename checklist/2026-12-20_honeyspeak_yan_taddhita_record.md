# HoneySpeak `yaṅ` Intensive & `taddhita` Secondary Nominal Derivation Checklist Record

Date: 2026-12-20
Workspace: `/home/kingchipo/AGDEV/honeyspeak/`
Read-only boundary: `/home/kingchipo/HoneyDev/` (zero writes performed).

## Verified Deliverables (Round 18)
- [x] Pre-hashed Round 18 prediction sheet (`tests/18_yan_taddhita.pred.md`, SHA-256 `c623ac59f0db4b51435f2e534d4b33fe8444fb080b0ff3cfbe3922eb8cac38a5` verified OK; all 18 `.pred.md` files R1–R18 verified OK).
- [x] `yaṅ` intensive (`3.1.22`, `1.3.12` middle: `yan_st`, `yan_form`, `yan_mform` in `src/unified/rupa_engine.hny`, 952 lines):
  - **36/36** forms PASS (`[14, 7, 5, 6, 4]` across `7.4.82` `e/o`, `7.4.83` `ā`, `7.4.85` nasal `nuk`, `7.4.90–91` `rīk` / `6.1.19` `svap`, and 4 mood/number forms).
  - Honestly recorded `7.4.61` `khay` voiceless-stop fix (`yn_c0`, `cm(r[1]) < 2`) caught on Run 1 for `smṛ → sāsmaryate`.
- [x] `taddhita` secondary nominal derivation in `src/unified/core.hny` (250 lines):
  - Abstract `-tva` (5) & `-tā` (5) (`5.1.119`, `8.2.7`) + possessive `matup` (14: `5.2.94`, `8.2.9`, `8.3.59`, `6.4.14`): **24/24** PASS on Run 1.
  - Ādi-vṛddhi (`7.2.117`) `aṇ` (11), `iñ` (5), `ḍhak` (5), `cha` (4): **25/25** PASS on Run 1.
- [x] Bilingual `vkvak` in `src/speak.hny` (193 lines): `"यङ्"`/`"यङन्तम्"` + 6 `taddhita` specifiers (`त्व`, `ता`, `मतुप्`, `अण्`, `इञ्`, `ढक्`) + **2/2 planted faults caught** (`6.719 s`).
- [x] Zero regressions across Rounds 9–17 (`EXIT=0`, all `ALL_PASS=1`) + Round 18 `--orders 12` invariance across all 10 merged libraries (`2,159` source lines / `1,570` active merged lines, `1m34.530s`).
- [x] Round 18 report written (`tests/18_yan_taddhita.md`) and spec updated to **v1.0-rc4** (`spec/HONEYSPEAK_SPEC.md`).
