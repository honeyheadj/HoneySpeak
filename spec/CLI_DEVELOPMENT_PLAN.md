# HoneySpeak Interactive CLI Wrapper (`honeyspeak.sh`) — Development Plan

- **Date:** 2026-12-20
- **Target File:** `/home/kingchipo/AGDEV/honeyspeak/honeyspeak.sh` (plus verification suite `fuzz/test_cli.sh`, pre-run prediction sheet `tests/33_cli_wrapper.pred.md` + `.sha256`, and report `tests/33_cli_wrapper.md`)
- **Host Runtime:** Stock Honey Lang 2 (`~/bin/hny 1.0.0`) + POSIX/bash + standard coreutils ONLY (**ZERO Python**, zero Node/JS, zero external daemons, zero edits to the 38 unified libraries, zero writes to `/home/kingchipo/HoneyDev/`).

---

## 1. Design Principles

1. **Zero Computation in Bash:** `honeyspeak.sh` never parses Sanskrit, never runs grammar/math/rendering rules, and never modifies Honey V1 standings. Bash ONLY validates CLI flags, safely encodes user strings into Honey Lang 2 string/word-list literals, merges the 38 unified libraries with the generated query, and invokes `~/bin/hny`.
2. **Safe Honey String Encoding (No Injection, No `\` Escapes):** Honey Lang 2 strings do not accept backslash escapes (`\"` or `\n` walls). A small pure-bash helper `hny_quote()` converts any user string containing `"` or newline into safe Honey `text([...])` concatenation using `text(34)` and `text(10)`, and pads whitespace-delimited Sanskrit sentences cleanly into HoneySpeak's 8-slot `W = [w0..w7]` list (refusing `> 8` words with an explicit message rather than silently dropping words).
3. **Standings Preserved Verbatim:** Every evaluation prints Honey V1's exact standing (`decided`, `a choice`, `a wall`, `learned`, `new`, `silent`) and provenance; `--values` passes straight through to `hny run - --values` for compact display; `--orders 12` passes straight through to `hny run - --orders 12`.
4. **Zero Impact on the 38-Library Stack:** No unified `.hny` library is modified; `./verify_all.sh --quick` (`38` libs, `7,704` lines, `4,607` symbols, `0` collisions) remains 100% unchanged.

---

## 2. Command Surface (One-Shot Subcommands + Interactive REPL)

### A. One-Shot Subcommands

| Command | HoneySpeak Expression Executed (Merged with All 38 Unified Libraries) | Output |
|---|---|---|
| `honeyspeak.sh ask <expr> [--values] [--orders N]` | `ask (<expr>)` | Raw Honey V1 standing & value |
| `honeyspeak.sh run <file.hny> [--values] [--orders N]` | Merges 38 libs + `<file.hny>` | Full program output |
| `honeyspeak.sh word <deva\|iast>` | `ask bytes(paricaya_any(<w>))` | Full morphological analysis (all 10 lakāras, passive/`ṇic`/`san`/`yaṅ`, kṛdanta/`kṛtya`, 16 noun classes, 8 pronouns) |
| `honeyspeak.sh parse "<sent>"` | Pads words to `W[0..7]` → `ask bytes(paricaya_vakya(W))` | Word-by-word analysis + `scene_check(W)` + `tour_check(W)` |
| `honeyspeak.sh sandhi <w1> <w2>` | `ask bytes(text(["Deva: ", todeva(jn(fromany(w1), fromany(w2), 1)), text(10), "IAST: ", toiast(jn(fromany(w1), fromany(w2), 1)), text(10)]))` | Exact external sandhi in both scripts (`HE-1`) |
| `honeyspeak.sh meter "<verse>"` | `ask ["count", sd_anustubh_count(v)]`, `ask ["ok", sd_anustubh_ok(v)]`, `ask ["wall", sd_anustubh_wall(v)]`, `ask ["weights", sd_anustubh_weights(v)]` | 16-syllable Anuṣṭubh śloka weights & wall diagnosis (`Deva == IAST`) |
| `honeyspeak.sh next <n1> <n2> ...` | `ask ir_adjudicate([n1, n2, ...])` | 4-form modular induction (`"lean"` / `"even"` / `"none"`, never `"decided"`) |
| `honeyspeak.sh stem <name>` | `ask bytes(text([in_skt_stem(w), text(10)]))` | Zero-walk foreign-to-Sanskrit stem (`"Isaac" -> "isāka"`) |
| `honeyspeak.sh wav "<text>" <out.wav> [samples=2000] [rate=8000]` | `ask bytes(sd_sanskrit_tone_wav(t, N, rate))` with `--bytes > out.wav` + SHA-256 verification | Playable 16-bit mono PCM `.wav` (pure Honey, zero external CLI) |
| `honeyspeak.sh film "<sent>" <out.ppm> [--480p\|--hd\|--1080p] [frame=36]` | Pads `W[0..7]` → `nm_film_ppm` / `nm_film_ppm_hd` / `nf_film_ppm_1080p` with `--bytes > out.ppm` + SHA-256 verification | Binary P6 `.ppm` frame (Deva == IAST bit-for-bit) |
| `honeyspeak.sh shape <गोलः\|घनाकृतिः\|स्तम्भः\|तरङ्गः\|IAST> <out.ppm> [tick=0]` | `ask bytes(hs_render_word_ppm(w, t))` with `--bytes > out.ppm` + SHA-256 verification | Exact 3D CSG solid or O(1) wave P6 `.ppm` |
| `honeyspeak.sh libs` | Lists all 38 unified libraries in canonical merge order | Library index |
| `honeyspeak.sh help` | Prints concise usage & examples | Help text |

### B. Interactive REPL (`./honeyspeak.sh` with no arguments)
- Launches a clean `honeyspeak> ` loop using `read -r -e -p "honeyspeak> "` (supports line editing & history via `history -s` / optional `$HOME/.honeyspeak_history`, zero external deps; cleanly exits on EOF / `:quit` / `:q`).
- Interactive colon commands mirror the one-shot subcommands:
  - `:ask <expr>`, `:word <w>`, `:parse <sent>`, `:sandhi <w1> <w2>`, `:meter <verse>`, `:next <n1 n2 ...>`, `:stem <name>`, `:wav <out.wav> <text>`, `:film <out.ppm> <sent>`, `:shape <word> <out.ppm> [tick]`
  - `:values on|off` — toggle compact `--values` display vs full Honey Model provenance
  - `:libs`, `:help`, `:quit`
- Bare input (without leading `:`): evaluated cleanly as a Sanskrit sentence (`parse`) if it contains spaces or Devanagari/IAST letters without Honey operators, OR as a raw Honey expression (`ask`) if prefixed with `=` (e.g., `= ph_mul420(17, 10 ^ 30)`). Explicit `:ask` / `:parse` always unambiguous.

---

## 3. Implementation Phases (Single Clean Round — Round 33)

### Phase 1 — Pre-Run Predictions & SHA-256 Lock
- Write `tests/33_cli_wrapper.pred.md` and lock `tests/33_cli_wrapper.pred.sha256` BEFORE writing `honeyspeak.sh`.
- Commit concrete predictions including:
  - Exact script invariance (`Deva == IAST`) across `word`, `parse`, `sandhi`, `meter`, `wav` (bit-for-bit identical `.wav` SHA-256), `film` (bit-for-bit identical `.ppm` SHA-256), and `shape`.
  - Planted faults caught cleanly: unmetrical śloka (`wall > 0`), ambiguous sequence `[1, 2, 4]` (`"even"`), quote-injection safety (`"` inside argument doesn't break Honey syntax), `> 8` word sentence refused cleanly instead of silent truncation, and invalid Honey expression produces native Honey `a wall` / refusal exit code.

### Phase 2 — Build `honeyspeak.sh`
- Implement `/home/kingchipo/AGDEV/honeyspeak/honeyspeak.sh` (`chmod +x`):
  - Reuses the exact canonical 38-library `LIBS38` array from `verify_all.sh`.
  - Uses `mktemp` with `trap 'rm -f "$tmp"' EXIT` so temporary query files never leak.
  - Implements `hny_quote()` for 100% safe Honey string literals and `hny_words8()` for 8-slot padding with `> 8` word guard.
  - Supports `HNY` override env var (defaults to `$HOME/bin/hny`).
  - Supports both one-shot CLI and interactive REPL (including non-interactive piped stdin for automated REPL testing!).

### Phase 3 — Automated Verification (`fuzz/test_cli.sh`)
- Write a pure-bash automated test script `fuzz/test_cli.sh` (zero Python) exercising:
  1. `ask` (expression + `--values` + `--orders 12`)
  2. `run` (running a `.hny` program file against all 38 libs)
  3. `word` (`गच्छति` == `gacchati`)
  4. `parse` (`रामः वनम् गच्छति` == `rāmaḥ vanam gacchati`) + `> 8` word refusal
  5. `sandhi` (`इति` + `अपि` == `iti` + `api` → `इत्यपि` / `ityapi`)
  6. `meter` (BG 1.1 Deva == IAST `ok=1, wall=0` + planted fault `wall > 0`)
  7. `next` (`1 1 2 3 5` → `["lean", 8, ...]`; `1 2 4` → `["even", ...]`)
  8. `stem` (`Isaac` → `isāka`)
  9. `wav` export to `/tmp` or `fuzz/out/r33_cli_deva.wav` & `r33_cli_iast.wav` verifying valid RIFF/WAVE PCM AND **bit-for-bit `sha256sum` equality (`Deva == IAST`)**!
  10. `film` (`--480p`) Deva vs IAST export verifying valid P6 PPM AND **bit-for-bit `sha256sum` equality (`Deva == IAST`)**!
  11. `shape` (`गोलः` vs `golaḥ`) verifying valid P6 PPM AND **bit-for-bit `sha256sum` equality**!
  12. Piped interactive REPL test (`:word`, `:sandhi`, `:next`, `= ph_add420(250, 311)`, `:quit`).
  13. Quote/safety test (`"` inside input handled cleanly without shell/Honey injection).
  14. Re-run `./verify_all.sh --quick` confirming all 38 libraries, `0` collisions, `PY_FILES=0`, and **33/33** `.pred.sha256` OK.

### Phase 4 — Docs, Report & Local Git Commit
- Write `tests/33_cli_wrapper.md` and `checklist/2026-12-20_honeyspeak_cli_wrapper_record.md`.
- Add concise `honeyspeak.sh` usage examples to `RELEASE_v1.0.md` and `UPSTREAM_HANDOFF_MANIFEST.md`.
- Commit cleanly on local `main` in `/home/kingchipo/AGDEV/honeyspeak/` (tag `v1.0.1` if desired; zero writes to `/home/kingchipo/HoneyDev/`).
