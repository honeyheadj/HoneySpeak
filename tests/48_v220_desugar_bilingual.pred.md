# Round 48 Pre-Run Prediction Sheet — HoneySpeak v2.2.0 Bilingual Desugarer (`C16`) Integration, `file:line:col` Diagnostics, `desugar`/`diag`/`silicon-ast`/`check` CLI & Library `#46` v2.2.0 Alignment

**Sealed for Round 48 verification (`fuzz/r48_v220_desugar_bilingual.hny`, `examples/23_bilingual_sanskrit_native.hny`, `honeyspeak.sh`, `honeyspeak_gate.sh`, `src/unified/native_compiler.hny` Section 9, and `verify_all.sh`).**

---

## 1. Objective & Scope

Integrate **HoneySpeakC `v1.4.0` (`C16`–`C19`, `10/10` sovereign bare-metal ELFs)** into **HoneySpeak `v2.2.0`** (100% pure HoneySpeak + POSIX Bash — ZERO Rust/C/C++/LLVM/Python/JS):

1. **Automatic C16 Bilingual Desugaring & Caret Diagnostics:** `honeyspeak.sh` and `honeyspeak_gate.sh` automatically detect `स्थापय`/`sthāpaya`/`let` local bindings, `उपयोगः`/`upayogaḥ`/`use` imports, and multi-line definitions, lower them via `out/hsc_desugar.elf` into canonical `Deva == IAST` Honey V1, and print bilingual `file:line:col` caret diagnostics (`E001–E007`, `W008–W009`) on syntax/lexical faults.
2. **Four New Native CLI Front Doors:** `./honeyspeak.sh desugar`, `diag`, `silicon-ast`, and `check` expose `out/hsc_desugar.elf`, `out/hsc_unified_silicon.elf`, and `out/hsc_check.elf` cleanly.
3. **Library `#46` (`native_compiler.hny`) Section 9 (`v2.2.0`):** Adds `NK_V22_VERSION = "v2.2.0"`, `NK_HSC_LAYERS_CNT = 19`, `NK_HSC_ELFS_CNT = 10`, and `nk_compile_manifest_v22` with `0` collisions and `0` `until()` loops.
4. **Verification Assets:** `fuzz/r48_v220_desugar_bilingual.hny` (24/24 varṇamālā `Deva == IAST` pairs, Library `#46` alignment, lowered `let`/conditional/`min`/`max` semantics, planted faults) and `examples/23_bilingual_sanskrit_native.hny` (multi-line bilingual `स्थापय`/`let` + nested `यदि...तर्हि...अन्यथा` end-to-end native example).

---

## 2. Falsifiable Predictions

| # | Prediction | Expected Outcome |
|---|---|---|
| P1 | `fuzz/r48_v220_desugar_bilingual.hny` passes Law L1 `--orders 12 --stepping --assert-all` | `R48_VARNAMALA_24_PARITY_PASS = 1`, `R48_NATIVE_COMPILER_ALIGN_PASS = 1`, `R48_LOWERED_SEMANTICS_PASS = 1`, `R48_PLANTED_FAULTS_PASS = 1`, `R48_ALL_PASS = 1`, `0 walls`, `0 choices`, `0` unlabelled `until()`. |
| P2 | `examples/23_bilingual_sanskrit_native.hny` passes Law L1 gate via auto-desugar | `./honeyspeak_gate.sh examples/23_bilingual_sanskrit_native.hny --orders 12 --stepping --fast --assert-all` -> `ADMITTED` (`EX23_SCORE_PARITY_PASS = 1`, `EX23_ALL_PASS = 1`). |
| P3 | Planted bilingual error (`E004`) refused with `file:line:col` caret diagnostic | Missing `अन्यथा` in `यदि ... तर्हि ...` refused by `honeyspeak_gate.sh` and `honeyspeak.sh diag` with `E004`. |
| P4 | All 18/18 native ELFs re-verified under HoneySpeakC `v1.4.0` (`85`-routine Arena Runtime + `hsr_opt_prog`) | `./honeyspeak.sh build-native --verify` -> `HS_BUILD_NATIVE_VERIFY_OK: elfs=18/18 bit_exact=1`. |
| P5 | Consolidated runner, CLI, gate, skills & doctor all pass | `./verify_all.sh --quick` -> `ALL CHECKS PASSED`, `fuzz/test_gate.sh` `PASS=13 FAIL=0`, `fuzz/test_cli.sh` `PASS=37 FAIL=0`, `skills/verify_skills.sh` `PASS=19 FAIL=0`, `doctor` reports `version=v2.2.0` & `HoneySpeakC v1.4.0`. |
