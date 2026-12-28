---
name: honey-extract
description: Develop Honey Extract (hx) in ~/HoneyDev/honeyextract — design hx words from the Honey Model, extend the 13-room Comb/Cell lowering over Honey V1 (hny), run expect/hxdev checks, and keep docs current.
---

# Honey Extract (`hx`)

> **Legacy/Game Scope Boundary:** Use `honey-extract` (`hx`) **strictly inside `~/HoneyDev/honeyextract/` and `FleeTheTides` / `HoneyIsles` / `hxassets`**. All new development, compilation, tree-shaking, and silicon targeting across the workspace uses **HoneySpeak (`honeyspeak`) + HoneySpeakC (`honeyspeakc`)** with zero Rust/C/Python/JS entanglement. Host **Honey V1 (`hny`)** jump rules: `honey-lang-2`. Canonical terms: `GLOSSARY.md`. MCP routing: `mcp/honey/instructions.md`. Live versions: `honey_versions {}`.

`hx` is the readable closure language over **Honey V1 (`hny`)**, written in Honey V1 in `~/HoneyDev/honeyextract/` (`~/bin/hny`, host repo `../Honey Lang2/`). Its scope is what the **Honey Model** holds (`HE-RTR-01`, `definition`), not a feature list: pages, layout, pictures, films, solids, movers, and worlds are ways to show an answer. Comb, HoneyGEM, `rsvg-convert`, and headless browsers are not on this machine — inspect rendered pages at full size in a browser.

## 13-Room Comb/Cell Architecture (`COMB.md`, `START_HERE.md`)

Every `.hxc` (code) or `.hx` (first page) source flows through five places; new files take their place's prefix (move superseded files to `_to_delete/`, never delete):

1. **Cells** (`lib/cell_*.hny`): clarify each line or refuse ambiguity with a fix. `cell_words.hny` owns `WORDS` and `SHAPES`; `cell_clear.hny` checks every line; `cell_reference.hny` prints `HX_REFERENCE.md`.
2. **Comb** (`lib/comb_00..12_*.hny`, `room_*_open|shut.hny`): 13 rooms assembled at run time into generated `lib/hx.hny` (not in git; never edit directly), emitting `lib/written.hny` with `-- source line K` marks. A room opens only when the source uses it.
3. **Honey** (`honey_*`, `hny`): fills the comb and judges.
4. **Seals** (`seal_*`): reports standings — `the comb: N sealed, N open, N crystal`.
5. **Light** (`light_*`): pages, live pages, pictures, films, movers, seas, and `hx sound` audio clips.

## Standings, `expect`, and 1.x Stability (`RELEASE.md`)

- **Six native Honey V1 standings** (`LANGUAGE.md` §1): `decided` (sealed), `a choice` (open; counts options & names deciding premise), `a wall` (crystal; names conflicting lines), `learned`, `new`, `silent`.
- **`expect E is V` outcomes** (operational verdict, distinct from standings): `held` or `broken` (prints actual value and fails the run). Accepts any Honey V1 line including model words (`expect wholes([4, 6]) is 24`), comparing whole numbers and 1-deep lists (staged values wall; nested lists report `broken`). Printed source snippets are truncated — never rebuild source from them.
- **Stable across 1.x (`RELEASE.md`):** `HX_REFERENCE.md` words & forms, `expect` (`held`/`broken`), standings, and `lib/hx.sh` exit codes:
  - `0` read & no wall (`a choice` gives `0`); `1` refused, `a wall`, `broken` `expect`, or picture `not drawn`; `2` nothing to run; `3` `hny` missing or stopped.
  - Never test against generated `lib/written.hny`, message prose, or page appearance.
- **Stated limits:** no recursive functions (use `loop`); whole numbers & exact fractions only; closed-form worlds on power-of-two sides at a prime with roots or `<= 4,096` places; `[E for x in L]` requires literal length `<= 4,096`; `lib/hx.sh` writes into `lib/` and work folders (cannot run read-only). Nothing new may slow `hx`.

## Session Start & Record Pointers

1. Read `02_PROMPT_honey_extract_agent.md`, `START_HERE.md` (`honey_language {"doc": "hx_start"}`), `RELEASE.md` (`{"doc": "hx_release"}`), and the tail of `JOURNAL.md`.
2. Run `honey_versions {}` at start and again before committing (host `hny` can move mid-round). If `../Honey Lang2/` is ahead of `~/bin/hny`, read the named programs & `DECISIONS.md`, build locally (`cargo build --release --locked --manifest-path "../Honey Lang2/honey/Cargo.toml" --target-dir <yours>`), and pass `HNY=<path>`.
3. Pointers (do not copy):
   - Word groups: `honey_language {"doc": "hx_reference", "section": "..."}` (generated from `lib/cell_words.hny`).
   - Developer glossary: `honey_language {"doc": "hx_glossary", "search": "..."}`.
   - Model lowerings & guides: `HX_CORE.md`, `HX_HANDBOOK.md`, `HX_PARADIGM.md`, `HX_CODE_GUIDE.md`, `programs/RECORD.md`.

## Method & `hx` Jump Patterns

- Start every construct from a **Honey Model** result (`honey_result` / `honey_graph`), never from familiar UI/layout/event-loop tools. Before coding, write the table: holding, planted, read, decided, tick meaning, and named `Design Choice` items.
- Use the judge as engine (`know X = e mod m`); read structured values (`at "count"`, `"options"`, `"decides"`, `"witness"`, `"standing"`), never scrape English. Pages may carry open values (`a choice`), never `a wall`. Compute only in Honey V1; shell is plumbing.
- **Plantings in time** (`plant EXPR at tick M`): jump each planting independently from its own tick to the queried tick and sum (`HE-FLR-03`, `code/planted.hxc`); never carry world state event-to-event. Only a `choice step` (`decide EXPR at tick M`) runs once at its tick.
- **Distance to next delimiter** (`at_` in `lib/cell_clear.hny`): compute all places at once by doubling (`u + (u == w) * (D at [((here at 0) + w) mod N, 0]) + 0`), never start an `until` per word (`until` setup scales with input size).
- Annotate any unavoidable `choice step` inline as `-- choice <RULE>: <why>` (or `-- no jump <RULE>: <why>`). Measure full runs with `HNY=~/bin/hny sh lib/hxdev.sh time SOURCE`.

## Adding an `hx` Word

1. Confirm which Honey Model result asks for it and check `../Honey Lang2/` spec programs + `held(...)` in `honey/src/seed.rs` so you do not duplicate Honey V1.
2. Probe the lowering in plain Honey V1 in a scratch folder: prediction written first, `honey_run {"file": P, "trace": true}`, model check, planted fault, and empty case.
3. Add the word to `WORDS` and its form to `SHAPES` in `lib/cell_words.hny` first (cells refuse unknown words/forms; `lib/cell_reference.hny` updates `HX_REFERENCE.md`). Then in its single owning room `lib/comb_00..12_*.hny`, add `NAME_lines(tl, ln)` using `mark(ln)`, its `jw_` wrapper, `door_<room>` entry, and `MINE_<room>` entry. Never edit the `gx` line; check `lib/reserved_names.txt`.
4. Add `code/NAME.hxc` (with `expect` lines) + `NAME.predicted`; run `sh lib/hx.sh code/NAME.hxc`; inspect rendered pages/pictures and confirm files exist on disk.
5. Run checks below, explain every `CHANGED`, then `HNY=~/bin/hny sh lib/hxdev.sh bless NAME.hxc`.
6. Update `HX_CORE.md`, `JOURNAL.md`, `programs/RECORD.md`, and traps in `02_PROMPT_honey_extract_agent.md`; check `git status` / `git log -1` (merge, never overwrite); commit locally (never push).

## `hx`-Specific Traps

- **Cells & `SHAPES`:** After editing `SHAPES`, check founder sources across `~/HoneyDev/` for newly refused lines, not just `code/`. Never hand-type word/library lists the reader already holds.
- **Indexing & gating:** Read list elements as `l at [k]` (pair lists treat `l at k` as key lookup). Gate keyword lowerings on empty text when absent via `lf_if(GATE, PLACE, WORDS)`, `(jw_x(ARGS, EMPTY) after (GATE)) at K`, or `G * F(G * a, ...)`: both branch/product sides evaluate, and zero-arg defs inside gated steps still run. A product with a comparison first in a place rule walls — append `+ 0`.
- **Walks & state:** Do all source passes in one walk. A walk carrying numbers only over pre-padded text is 20–60x faster than carrying text or helper rules. Carry a packed holding, not `now`/`here`, in stepped rules. Draw once, read many for film frames.
- **Judge & recursion:** An unknown cannot be passed to a function; `whole` on an open fact walls — build open values from parts (`a choice` times `0` stays `a choice`). A lowering cannot call itself (call its core function).
- **Solids, folds & cache:** Turned looks/profiles/shadows trace each shape's run without a lattice (except solids with `-`). Occlusion defaults on (`80^3` patch, a `Design Choice`); turntables share frame 1's patch in one run. Any `NAME(T)` fold (`hxfold.sh`) must know every line feeding the world. Depth volumes dominate whole-run time; cache is bounded by `HX_CACHE_MB` (default `2048`).
- **Runner & checks:** Fix `SRCDIR` before `cd` in `hx.sh`; the runner can say "drawn" even on `not drawn, a wall`. Compare outputs with `--values` (`cat` files for `hny run --values`). A silent check failed (`hxlaws.sh` exits 2 on verdict-count mismatch). Never time during a check, and never run two `hxdev.sh check` processes together.

## Verification

- **Probes & single file:** `honey_compare {"folder": "honeyextract/probes"}`; `honey_run {"file": P, "expect": true, "trace": true}`.
- **Full `hx` suite** (run in background, read once): `HNY=~/bin/hny sh lib/hxdev.sh check` — checks `demo/` and `code/` against `golden/out/`, HE-RTR-01 laws 1–7, 9, 10 (`golden/laws.known`; `HX_LAWS_SHOW=1` shows unconsumed lines), and corpus (`golden/corpus.known`).
- **Links & cleanup:** `sh lib/hxlinks.sh`; remove temporary `lib/sym.*`, `code/*.layout.*`, `code/*.ledger.*`, `code/*.html`.
- **Gate & drift:** `honey_audit {"what": "gate"}` and `honey_versions {}`.
