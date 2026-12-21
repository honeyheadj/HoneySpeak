# Round 15 Report: All 10 Pāṇinian Classical Lakāras (`āśīrliṅ` + `lṛṅ`) & Multi-Lakāra Reverse Analysis (`paricaya_all`)

Date: 2026-12-20
Workspace: `/home/kingchipo/AGDEV/honeyspeak/` (all `/home/kingchipo/HoneyDev/` sources untouched, read-only)
Pre-run prediction sheet: [15_all10_lakaras_paricaya.pred.md](file:///home/kingchipo/AGDEV/honeyspeak/tests/15_all10_lakaras_paricaya.pred.md)
Pre-run SHA-256: `145a3766901fe205ee57495d991e1947ca34b0d8fa77103054283cf5ba50e190` — **VERIFIED OK** (`sha256sum -c`, along with all 15 `.pred.md` files R1–R15)

---

## 1. Prediction Scorecard (Committed Before Implementing or Running)

| ID | Prediction | Result | Evidence (ran) |
|---|---|---|---|
| **P15.1** | `lṛṅ` conditional (Lakāra #9 of 10): 12 distinct roots (`bhū/kṛ/gam/dṛś/nī/vac/dah/edh/āp/cur/bhū-caus`) + 9-ending active `bhū` + 9-ending middle `labh` = **30/30 forms** | **CONFIRMED** | [r15_all10_lakaras_paricaya.log](file:///home/kingchipo/AGDEV/honeyspeak/fuzz/out/r15_all10_lakaras_paricaya.log): `[12, 9, 9]` (**30/30 PASS**) |
| **P15.2** | `āśīrliṅ` benedictive (Lakāra #10 of 10): 22 active roots (`6.4.67` `deyāt/dheyāt/stheyāt/peyāt`, `2.4.42` `vadhyāt`, `6.1.15` `ucyāt/supyāt/ijyāt/gṛhyāt/uṣyāt`, `7.4.25/28–29` `jīyāt/śrūyāt/kriyāt/smaryāt`) + 9 active `bhū` + 14 middle roots (`bhaviṣīṣṭa/edhiṣīḍhvam/kṛṣīḍhvam/dāsīṣṭa/neṣīṣṭa/lapsīṣṭa/pakṣīṣṭa/dikṣīṣṭa`) + 9 middle `bhū` = **54/54 forms** | **CONFIRMED** | [r15_all10_lakaras_paricaya.log](file:///home/kingchipo/AGDEV/honeyspeak/fuzz/out/r15_all10_lakaras_paricaya.log): `[22, 9, 14, 9]` (**54/54 PASS**) |
| **P15.3** | All **10/10 classical Pāṇinian lakāras** in bilingual `vkvak` (`भू` 3sg active across all 10: `भवति, भवेत्, भवतु, अभवत्, भविष्यति, बभूव, भविता, अभूत्, भूयात्, अभविष्यत्`, plus Devanagari/IAST parity for `"आशीर्लिङ्"` & `"लृङ्"` and duplicate-lakāra refusal) | **CONFIRMED** | [r15_all10_lakaras_paricaya.log](file:///home/kingchipo/AGDEV/honeyspeak/fuzz/out/r15_all10_lakaras_paricaya.log): `[10, 1, 1, 1]` |
| **P15.4** | Multi-lakāra reverse analysis `paricaya_all` recovering exact root & lakāra for 12 forms spanning all 10 lakāras (incl. `diś` `sa`-aorist `अदिक्षत्` & `duh` Grassmann `sa`-aorist `अधुक्षत्`) + bilingual parity (`अकार्षीत्`/`akārṣīt`, `चकार`/`cakāra`) + 2 planted faults (`अखगत्` → `readings 0\n`; wrong lakāra rejected) | **CONFIRMED** | [r15_all10_lakaras_paricaya.log](file:///home/kingchipo/AGDEV/honeyspeak/fuzz/out/r15_all10_lakaras_paricaya.log): `[12, 1, 1, 1]` (**100% PASS** in `26.990 s`) |
| **P15.5** | Zero regressions across Rounds 9–14 + `--orders 12` invariance across all 10 merged libraries | **CONFIRMED** | `r9`..`r14` all `EXIT=0`, `ALL_PASS=1`; [r15_orders12_10lib.log](file:///home/kingchipo/AGDEV/honeyspeak/fuzz/out/r15_orders12_10lib.log): `The same answers in 12 other orders of the 1444 lines.` (`5m29.120s`) |

---

## 2. Live Performance & Honey V1 Runtime Findings Caught & Fixed (Honest Record)

All 84 forward forms (`P15.1`–`P15.3`) passed on their very first execution with zero grammar misses, while optimizing `paricaya_all` across 2,229 Dhātupāṭha roots × 10 lakāras surfaced four important Honey V1 runtime behaviors (all documented and resolved cleanly):
1. **Per-ending `alias(r)` scans inside `paricaya_all` (Run 1 timeout, 120 s):** Calling `anit_rg(r, g)` and `udit_r(r)` inside `paricaya_all` rescanned all 2,229 records per `(record, ending)`. Resolved by adding `lrt_a`/`lut_a`/`lun_a`/`asl_m`/`lrn_a` accepting O(1) per-record `is_an_rec(j)` and `is_ud_rec(j)`.
2. **Nested-list `at` flattening (`[[out, n], B] at 0` returned `0` instead of `["", 0]`):** Indexing a list-of-lists in Honey V1 requires `at [i]` or flat scalar tuples; solved cleanly without nested list selection.
3. **`[a, b] at cond` evaluates both branches eagerly (suppressing walls in the unselected branch), whereas `until(step(init), done)` truly short-circuits at zero cost when `done(init)` is true:** Proved experimentally (`[0, length(paricaya("भवति"))] at 0` = `2.133 s` vs `until(st(9, 0), k >= 9)` = `0.771 s` parse-only).
4. **Inner `until` overhead (~1.5 ms per setup):** Eliminated all inner `until` loops by precomputing a compact byte string `ks` of ONLY the final-sound-compatible `(voice, ending)` pairs (using 90-byte `PA_EA_B`/`PA_EM_B` strings) and packing hits as 4-byte records formatted with `pa_rdg` only after search completes. That dropped the full 14-query Round 15 suite from `> 120 s` down to **`26.990 s`** with **`R15_ALL_PASS = 1`**.

---

## 3. Implementation Summary (2,011 source lines across 10 libraries, 0 collisions)

1. **[src/unified/rupa_engine.hny](file:///home/kingchipo/AGDEV/honeyspeak/src/unified/rupa_engine.hny) (894 lines):**
   - Added `lrn`, `lrn_caus`, `lrn_pas` (`3.3.139` conditional — Lakāra #9 of 10).
   - Added `asl`, `asl_caus`, `asl_pas` (`3.4.102–107`, `6.4.67`, `2.4.42`, `2.4.52`, `1.2.11–12`, `8.3.59`/`8.3.78–79` benedictive — Lakāra #10 of 10).
   - Added O(1) `an`/`ud` entrypoints (`lrt_a`, `lut_a`, `lun_a`, `asl_m`, `lrn_a`) and multi-lakāra reverse analyzer `paricaya_all(t)` covering all 10 classical lakāras in both Devanagari and IAST (while preserving original `paricaya(t)` unchanged).
2. **[src/speak.hny](file:///home/kingchipo/AGDEV/honeyspeak/src/speak.hny) (173 lines):**
   - Added `"आशीर्लिङ्"` (`āśīrliṅ`, mood `m = 8`) and `"लृङ्"` (`lṛṅ`, mood `m = 9`) to `VKL`/`VKLN`/`vp11`/`vkm`/`vkone`/`vkall` — completing **10/10 classical Pāṇinian lakāras** in bilingual `vkvak`.

---

## 4. Twelve-Pattern Check (`MISTAKES.md`)
- **Zero fabricated Sanskrit forms:** Every `lṛṅ`, `āśīrliṅ`, and `paricaya_all` form is generated and reverse-verified mechanically from Pāṇini's rules and the 2,229-root Dhātupāṭha `DS`.
- **Zero regressions & boundary integrity:** Rounds 9–14 all re-verified 100% PASS; `--orders 12` verified across all 10 merged libraries (1,444 active lines); zero writes in `/home/kingchipo/HoneyDev/`; zero Python; all 15 pre-run `.pred.md` SHA-256 hashes (Rounds 1–15) verified `OK`.
