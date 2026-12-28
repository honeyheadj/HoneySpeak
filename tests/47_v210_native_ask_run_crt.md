# Round 47 Verification Report — HoneySpeak v2.1.0 Native-Accelerated `ask` / `run --native` (46-Lib), `crt` & `mover` (18/18 ELFs)

- **Date:** 2026-12-28
- **Pre-Run Prediction Sheet:** `tests/47_v210_native_ask_run_crt.pred.md` (canonical mirror of `fuzz/r47_v210_native_ask_run_crt.pred.md`, `sha256sum -c tests/47_v210_native_ask_run_crt.pred.sha256` = `OK`).
- **Stack:** `46` unified libraries (`libs.list`, `0` collisions), `18/18` bare-metal x86-64 CLI ELFs (`out/hs_*.elf`), Library `#46` `src/unified/native_compiler.hny` (`14/14` bilingual Sanskrit builtin-alias parity `nk_builtin_parity_all == 1`), `fuzz/r47_v210_native_ask_run_crt.hny` (`--orders 12 --stepping --assert-all` `ADMITTED`).

---

## Empirical Verification Summary (`ran`)

| # | Check | Observed Result | Status |
|---|---|---|---|
| P1 | `build-native --verify` (18/18 ELFs) | `HS_BUILD_NATIVE_OK: elfs=18/18` (`out/hs_crt.elf` + `out/hs_mover.elf` added), `HS_BUILD_NATIVE_VERIFY_OK: elfs=18/18 bit_exact=1`, `18.8×–24.8×` aggregate speedup (`parse` `147.4×–161.5×`, `word` `64.2×`). | **PASS** |
| P2 | `crt` (`घटिकाचक्रम्` == `ghaṭikācakram`) | Exact `3:2 5:3 7:2 -> 23 (order 105)`, 4-prime 120-bit BigInt CRT bit-exact vs `HS_NATIVE=0`, `crt join` & `crt idem` exact, inconsistent `crt 4:1 6:2` exits non-zero cleanly. | **PASS** |
| P3 | `mover` (`चक्रगतिः` == `cakragatiḥ`) | Exact 96-bit `ratio` rotations (`turn 10 0 45`, `turn 10 0 90`), analytic bounce collisions (`meet1d`), and `wh3` 100% SHA-256 identical between `HS_NATIVE=1` and `HS_NATIVE=0`. | **PASS** |
| P4–P6 | `ask --native`, 46-lib `run --native` & REPL `:native` | Content-hashed ELF cache in `/tmp/honeyspeak_cache_${UID}/`, full 46-lib tree-shaking via `out/hsc_treeshake.elf`, referee routes (`--orders`, `--standing`, `HS_NATIVE=0`) preserved on `~/bin/hny`. | **PASS** |
| P7–P9 | Law L1 Gate, CLI, Skills & Doctor | `fuzz/r45_native_compiler.hny` & `fuzz/r47_v210_native_ask_run_crt.hny` `ADMITTED` at `--orders 12 --stepping --assert-all`, `test_cli.sh` `PASS`, `test_gate.sh` `PASS`, `verify_skills.sh` `19/19 PASS`. | **PASS** |
