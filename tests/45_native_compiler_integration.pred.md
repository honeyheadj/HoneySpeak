# Round 45 Pre-Run Prediction Sheet — HoneySpeak v1.7.0 Native Compiler Bridge (Library #46) & CLI/Skill/MCP Integration

**Sealed BEFORE creating or running `src/unified/native_compiler.hny` and `fuzz/r45_native_compiler.hny`.**

---

## 1. Objective & Architecture Scope

Integrate **HoneySpeakC (`v0.4.3`, 13 layers `C1`–`C13`)** directly into **HoneySpeak (`v1.7.0`, 46 unified libraries)** and synchronize all **8 canonical skills** and **4 MCP servers** (`honeyspeakc`, `honey`, `graphify-local`, `memory`):
1. Add pure Library `#46` (`src/unified/native_compiler.hny`, strict prefix `nk_` / `NK_`, `0` `until()` loops, `Nothing stepped.`, `0` forbidden top-level statements, `0` symbol collisions across all 46 HoneySpeak + 13 HoneySpeakC + HoneySwarm libraries).
2. Wire `honeyspeakc` directly into `honeyspeak.sh` (auto-cached 46-lib bundle + tree-shaken fast execution `HS_FAST=1`, plus `shake`, `compile`, `build`, `audit-stepping`, and `doctor` subcommands) and add `--stepping` C7 strict audit to `honeyspeak_gate.sh`.
3. Synchronize all 8 skills, `GLOSSARY.md`, `skills/verify_skills.sh`, `install.sh`, `mcp/mcp_config.template.json`, `honeyspeakc/mcp_server.sh` (`v0.4.3`, 12 tools), and unified zero-Python Graphify.

---

## 2. Falsifiable Pre-Run Predictions (`fuzz/r45_native_compiler.hny` & CLI/Gate/Skill/MCP Checks)

| # | Prediction | Expected Outcome |
|---|---|---|
| P1 | **Zero symbol collisions across all 46 HoneySpeak + 13 HoneySpeakC + HoneySwarm libraries** | `DUPLICATE_SYMBOLS_46=0`, `FORBIDDEN_TOPLEVEL_11_46=0`, 3-layer native `collisions=0`. |
| P2 | **Zero `until()` stepping in Library #46 (`native_compiler.hny`)** | `audit_stepping.sh --strict --c7-check src/unified/native_compiler.hny` reports `total_until=0 unlabelled_until=0 status=CLEAN`. |
| P3 | **10/10 Bilingual Sanskrit Native-Program Keywords (`Deva == IAST` via `nsa_sounds`)** | `nk_kw_parity_all == 1`; Devanagari and IAST forms for `कार्यम्`/`पृच्छ`/`यदि`/`अन्यथा`/`लङ्घनम्`/`धारणम्`/`संकलय`/`शिला`/`कणकूटः`/`परिपथजालम्` map identically to `1..10`; unknown word returns `0`. |
| P4 | **8/8 Bilingual + English Native Compilation Targets (`Deva == IAST == EN`)** | `nk_target_parity_all == 1`; all 8 targets map cleanly to `1..8` and valid `honeyspeakc.sh` CLI target names; unknown target returns `0`. |
| P5 | **Prime-Clock Text Fingerprinting (`HE-NLM-02`, zero byte walking)** | `nk_clock_fp` and `nk_clock_eq` match identical texts and separate distinct texts (`"इत्यपि"` vs `"अपि"`) in `O(1)`. |
| P6 | **Canonical `C1` IR Descriptor & `C7` Directive Bridge** | `nk_ir_stencil`/`nk_ir_affine`/`nk_ir_gate` pass `nk_ir_valid == 1`; invalid kind/width/modulus (`0`, `1`) caught with `nk_ir_valid == 0`; `nk_ir_directive` compiles directly through `honeyspeakc.sh parse --emit ir`. |
| P7 | **Bilingual Sanskrit Surface Program Emission (`Deva == IAST` byte-for-byte SHA-256)** | A 4-statement program written in Devanagari (`कार्यम्`, `यदि`, `लङ्घनम्`, `पृच्छ`) emits the exact byte-for-byte identical `.hny` source text as the IAST equivalent (`kāryam`, `yadi`, `laṅghanam`, `pṛccha`), AND planted invalid statements return `""` / `nk_prog_valid_stmt == 0`. |
| P8 | **Law L1 Order-Independence (`--orders 12`)** | `honeyspeak_gate.sh fuzz/r45_native_compiler.hny --orders 12 --assert-all --stepping` exits `0` (`ADMITTED`, `0 walls`, `0 choices`, `12 other orders`). |
| P9 | **Tree-Shaken `honeyspeak.sh` Fast Execution Parity & Speedup** | `HS_FAST=1` and `HS_FAST=0` produce bit-for-bit identical output across `ask`, `sandhi`, `word`, `parse`, `meter`, `stem`, `wav`, `film`, `shape`, `world`, `cam`, `export`, `esfr`; `honeyspeak.sh shake/compile/build/audit-stepping/doctor` all pass cleanly. |
| P10 | **Planted Fault Refusal in `honeyspeak_gate.sh --stepping`** | A candidate `.hny` containing an unlabelled `until()` is `REFUSED (unlabelled-stepping)` under `--stepping`, while a clean program is `ADMITTED`. |
| P11 | **All 8 Unified Skills & 4 MCP Servers Verified** | `skills/verify_skills.sh` passes `0` failures across all 8 skills (`honeyspeak`, `honeyspeakc`, `honeyswarm`, `honey-lang-2`, `honey-extract`, `honey-intelligence-model`, `honey-auditor`, `agent-checklist`); `honeyspeakc/verify_all.sh 12` passes all 12 MCP tools (`v0.4.3`), and `honeyspeak/verify_all.sh --quick` + `test_cli.sh` + `test_gate.sh` pass `0` failures. |
