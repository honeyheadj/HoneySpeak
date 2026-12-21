# Round 43 Pre-Run Prediction Sheet — Phase 2: Law-L1 Gate Hardening, R40–R43 Audit Coverage & Generalized World-WAV CLI

- **Date:** 2026-12-21
- **Status:** Pre-run immutable prediction sheet (hashed via `sha256sum` BEFORE implementing or running Round 43 code).
- **Targets:**
  - `honeyspeak_gate.sh`: add `--assert-all` (catches ANY scalar or `[label, 0]` ask evaluating to `0`, closing the `_PASS|_OK` naming loophole) and `--measure` (runs `hny measure` summary alongside gate).
  - `honeyspeak.sh`: add `world-wav <mode_word> <out.wav> [dur_s=2] [hz=8000] [p0] [p1] [p2] [p3]` CLI command supporting all 8 bilingual Sanskrit world audio modes (`Deva == IAST`).
  - `fuzz/test_gate.sh`: automated Law-L1 gate hardening regression suite (positive + planted-fault negative tests).
  - `tests/40_world_compiler.md`: honest retroactive verification record for commit `dc2204d` (no fabricated pre-run hash).
  - `verify_all.sh`: integrate `skills/verify_skills.sh`, `fuzz/test_gate.sh`, `R42`, Example 21 (`--assert-all` + `hny_gpu validate`), and automated round report / `>= R42` `.pred.sha256` coverage check.

## Predictions (Falsifiable Before Running)

1. **`--assert-all` Closes the Naming Loophole (`fuzz/test_gate.sh`):**
   - A candidate with `ask my_custom_check` where `my_custom_check = 0` is **ADMITTED** by legacy `--assert-pass` (documenting the loophole) and **REFUSED (`assertion-zero`)** by `--assert-all`.
   - A candidate with `ask ["MY_CHECK", 0]` is **REFUSED (`assertion-zero`)** by `--assert-all`.
   - `fuzz/r42_general_world_ergonomics.hny` (all 6 asks `== 1`) is **ADMITTED** by `--assert-all --orders 4`.
   - Planted wall (`1 div 0`), planted symbol collision (`g_abs(x) = x`), and 0-ask file are all **REFUSED** with exact reason tags.

2. **Generalized `world-wav` CLI (`honeyspeak.sh`):**
   - `./honeyspeak.sh world-wav "आघातः" /tmp/test_imp_d.wav 0.1 8000 128 160 440 1` and `./honeyspeak.sh world-wav "āghātaḥ" /tmp/test_imp_i.wav 0.1 8000 128 160 440 1` both succeed, produce exact `1644`-byte valid RIFF/WAVE PCM files, and have identical SHA-256 digests (`HE-1`).

3. **Integrated `verify_all.sh --quick`:**
   - Exits `0` with all checks passing: 45 libraries (`0` collisions, `0` forbidden top-level, `0` Python in core/skills), `40+` pre-run `.pred.sha256` verified, `R30/R31/R35..R42` all `1`, `--orders 12` invariant, Examples `18..21` `ADMITTED`, `hny_gpu validate` OK, `skills/verify_skills.sh` `16/16 PASS`, and `fuzz/test_gate.sh` `PASS`.
