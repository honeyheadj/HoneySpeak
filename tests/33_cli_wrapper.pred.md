# Round 33 Pre-Run Predictions: HoneySpeak Interactive CLI Wrapper & REPL (`honeyspeak.sh`)

Date: 2026-12-20
Workspace: `/home/kingchipo/AGDEV/honeyspeak/` (all `/home/kingchipo/HoneyDev/` files strictly read-only, zero writes)
Host Runtime: Stock Honey Lang 2 (`~/bin/hny 1.0.0`) + pure bash + standard coreutils ONLY — **ZERO Python**, **ZERO edits** to any of the 38 unified libraries.

## 1. Deliverables
1. **`honeyspeak.sh`** — executable pure-bash CLI & interactive REPL (`ask`, `run`, `word`, `parse`, `sandhi`, `meter`, `next`, `stem`, `wav`, `film`, `shape`, `libs`, `help`, plus interactive `honeyspeak> ` REPL with `:ask`, `:word`, `:parse`, `:sandhi`, `:meter`, `:next`, `:stem`, `:wav`, `:film`, `:shape`, `:values on|off`, `:libs`, `:help`, `:quit`, and `= <expr>`).
2. **`fuzz/test_cli.sh`** — executable pure-bash end-to-end automated verification harness exercising all subcommands, binary exports, piped REPL, and planted faults.
3. **`tests/33_cli_wrapper.md`** & **`checklist/2026-12-20_honeyspeak_cli_wrapper_record.md`** — verification report & checklist record, plus concise CLI usage added to `RELEASE_v1.0.md` and `UPSTREAM_HANDOFF_MANIFEST.md`.

## 2. Predictions (committed BEFORE writing `honeyspeak.sh`)
- **P33.1 (Core Expression & Program Execution):**
  - `./honeyspeak.sh ask 'ph_mul420(17, 10 ^ 30)' --values` outputs `340` (`decided` without `--values`), and `--orders 12` confirms order invariance across all 38 unified libraries.
  - `./honeyspeak.sh run <file.hny>` merges all 38 unified libraries with `<file.hny>` cleanly.
- **P33.2 (Sanskrit Grammar, Sandhi, Meter, Stemmer & Induction — `Deva == IAST`):**
  - `word` produces byte-for-byte identical output for `"गच्छति"` and `"gacchati"`.
  - `parse` produces byte-for-byte identical output for `"रामः वनम् गच्छति"` and `"rāmaḥ vanam gacchati"`, and cleanly refuses a 9-word sentence with non-zero exit code instead of silently truncating.
  - `sandhi` produces identical output for `"इति"` `"अपि"` and `"iti"` `"api"` (`Deva: इत्यपि`, `IAST: ityapi`).
  - `meter` returns `count=16`, `ok=1`, `wall=0` for Bhagavadgītā 1.1 in both Devanagari and IAST, and catches a planted unmetrical śloka (`ok=0`, `wall > 0`).
  - `next` returns `"lean"` with prediction `8` on `1 1 2 3 5`, and `"even"` on ambiguous `1 2 4`.
  - `stem` maps `"Isaac"` → `"isāka"` and `"Honey"` → `"honeya"`.
- **P33.3 (Direct Binary Media Export — Bit-for-Bit `Deva == IAST` SHA-256):**
  - `wav` exports valid 16-bit mono PCM RIFF/WAVE `.wav` (`4,044` bytes at `2000` samples, `8000 Hz`) with **identical `sha256sum`** (`e95141361ae5b314a29ae399efbfd120c58c76eb5990e8238fb4bb6598c7138e`) for Devanagari and IAST Bhagavadgītā 1.1!
  - `film` (`--480p`) exports valid `480×270` P6 `.ppm` with **identical `sha256sum`** for `"सूर्यः पर्वतम् गच्छति"` and `"sūryaḥ parvatam gacchati"`!
  - `shape` exports valid P6 `.ppm` (`129,615` bytes) with **identical `sha256sum`** for `"गोलः"` and `"golaḥ"`!
- **P33.4 (Interactive REPL, Safe Quoting & Regression Integrity):**
  - Piped REPL input (`:word`, `:sandhi`, `:next`, `= ph_add420(250, 311)`, `:quit`) executes cleanly and exits `0`.
  - Double-quote characters (`"`) inside user arguments are safely encoded via `text(34)` without Honey syntax errors or shell injection.
  - `./verify_all.sh --quick` passes 100% with **33/33** `.pred.sha256` OK, `PY_FILES=0`, `DUPLICATE_SYMBOLS_38=0`, and zero edits to any of the 38 unified libraries.
