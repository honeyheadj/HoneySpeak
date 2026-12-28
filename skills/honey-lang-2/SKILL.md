---
name: honey-lang-2
description: "Write, run, and reason in low-level Honey V1 (hny): native programs, linear-light jumps, clocks, crystals (LIGHT_ENGINE.md), and front-based honey_gfx rendering (GRAPHICS_METHODS.md). Use for any raw hny code, engine rules, or tests."
---

# Honey V1 (`hny`) — Host Runtime & Low-Level Engine

A program is a holding of the engine; its answer is what that holding leaves no alternative to. **HoneySpeak (`honeyspeak`) + HoneySpeakC (`honeyspeakc`) are the primary sovereign language and compiler across the workspace**; stock **Honey V1 (`hny`)** is strictly the thin host runtime & Law L1 (`--orders 12`) referee beneath them. Use raw `honey-lang-2` directly only for low-level primitives, clocks/crystals, `LIGHT_ENGINE`, `honey_gfx`, or existing raw `hny` suites — never fall back to Python, Rust, C, or JS. For tree-shaking, algebraic jump lowering, and direct NUL-safe binary silicon emission (`bytes(n, k)` → SPIR-V 1.3, x86-64 AVX2, RISC-V RVV, Verilog-2001), load **`honeyspeakc`**.

- **Primary workspace language & compiler:** load **`honeyspeak`** (`/home/kingchipo/AGDEV/honeyspeak/`) and **`honeyspeakc`** (`/home/kingchipo/AGDEV/honeyspeakc/`).
- **Companion references:** [`LIGHT_ENGINE.md`](LIGHT_ENGINE.md) (linear-light jumps, clocks, crystals, bit-lanes, circuits, `examples/RUN.tsv`) and [`GRAPHICS_METHODS.md`](GRAPHICS_METHODS.md) (shapes as fronts, ridged hills, `honey_gfx`, `examples/`).
- **MCP tool routing & cheapest-first order:** follow `mcp/honey/instructions.md`. Query live builds and model alignment with `honey_versions {}`, `hny version`, `hny model check`, and `hny measure FILE` — never trust hardcoded version pins.

## First, before writing

- `Honey Lang2/` and `Honey-Model/` are **read-only** unless the task is the language itself. Write programs in your own branch folder; move superseded files to `_to_delete/` (nothing is deleted).
- Call `honey_shape {"object": "...", "linear": "...", "choice": "..."}` before writing a line; never write a loop and translate it. See failure modes in `honey_language {"doc": "agent_prompt", "section": "Your training is the hazard"}`.
- Docs on demand (never read whole): `honey_language {"doc": "start"}` (one-page overview; `Honey Lang2/learn/` has 8 lessons), `{"doc": "reference"}` (`hny features --markdown`), `{"doc": "costs", "search": "..."}` (`CANON_COSTS.md`), `{"doc": "canon_ground"}`, `{"doc": "canon_words"}` (reserved words), `docs/STATUS.md`, and `LANGUAGE.md` sections `1` (standings), `7` (commands & `HONEY_*`), `9` (outline of words), `10` (ordinary programs).
- Look up every load-bearing word with `honey_define` and every HE id with `honey_result` before citing it. Start from the closest file in `examples/` or `Honey Lang2/honey/programs/spec/` (each beside `.answers`). Never invent a word; write a proposal for the language agent.
- Standard library (`Honey Lang2/honey/lib/`): `numbers.hny`, `texts.hny`, `lists.hny` — join via `joins` in `honey_run` or `hny run LIB P.hny`.
- Search live paths only (`Honey-Model/CANON/`, `02_THEOREM_REGISTRY/`, `05_RESEARCH_NOTES/`; `Honey Lang2/docs/`, `honey/programs/spec/`, `honey/lib/`, `honey/src/`). Skip copies (`99_SOURCE_SNAPSHOT/`, `_registry_staging/`, `_to_delete/`, `_scratch/`, `_submissions/reviewed|accepted/`, `HoneySound/honey_lang_copy/`). HoneyGEM, Comb, and `HoneySound/kit` are not on this machine.

## The way of writing & the 6 native standings

- Order of lines means nothing; verify with `--orders 12`. Arithmetic is exact (`/` is refused; use `ratio(a, b)`). Branches are values (multiply by a comparison); equality is `zero(a - b)`.
- No loops, no recursion. Encode sequences in a base (`s * b + x`), texts as bytes in base 256, and tables as `[key, value]` pairs read with `at`.
- The engine moves nothing between places (`HE-MOV-06` is proved): every move (`along`) is the program's own. A premise decides a residue on its ring, not a whole number. Where the judge disagrees with you, the judge is right.

Six native Honey V1 answer standings (`LANGUAGE.md` §1 — never mix with HoneyMind's `told` or promote across standings):
- `decided` — every completion of the premises agrees (judge only).
- `a choice` — more than one completion remains; engine counts options and names the deciding premise.
- `a wall` — premises cannot all hold; engine names the conflicting lines.
- `learned` — counted from read data (`flow on` / witnesses); never promoted to `decided`.
- `new` — nothing read speaks for it.
- `silent` — engine holds nothing here and says so.

## Jumps, never steps

Prefer a closed form read at the tick, laid at every place at once:
1. **Linear jump (`after T`):** A rule of sums and fixed products — including nested shifts `along(along(u, 0), 1)` — jumps to any tick in $O(\log T)$ (`examples/06`: tick $10^{30}$; nested shifts at $10^{12}$ in ~4 ms).
2. **All-places-at-once rules:** Single-place rules with `along(u, d)` or place-local rules reading the tick (`TN(t)`, `now`) evaluate every place together (`examples/07`). For far reach $K$, double in $\lceil \log_2 K \rceil$ products (`examples/08`).
3. **Decisions across $K$ places:** Prefix-largest by doubling plus $\log_2 K$ halvings — never $K$ ticks of a front.
4. **Binary decisions:** Evaluate yes/no at stage 2 (`read(h, 2, 1)`), then `lift` before `total`.
5. **Sequential `until` (slow road):** Only for genuinely sequential `choice step` work. Exception: an `until` incrementing one counter by 1 until `zero(i - e)` while summing per-tick reads collapses to a direct sum (`HONEY_SLOW_UNTIL=1` checks the uncollapsed road).

Cost is `places × steps × per-step payload` — shrink in that order. Every `honey_run` reports a step verdict (`Nothing stepped.`, `Stepped by choice: …`, or unfinished `STEPPED, no choice named: …`). Annotate every intentional step inline with `-- choice <RULE>: <why>` or `-- no jump <RULE>: <why>`. Use `"trace": true`, judge rules by `PLACES` (not slot lines), time rules that keep moving, and quote `hny time` + peak memory.

## Verified performance & cost bounds (`CANON_COSTS.md`)

Check `honey_language {"doc": "costs", "search": "..."}` before assuming any rule's cost. Verified canon-gate bounds:
- Whole-number shifts: a sum with `along` past 2^31 stays at once (CANON_COSTS F24), and fixed-width stage arithmetic stays at once past 2^31 (CANON_COSTS F21).
- Sizing & growth: whole numbers below 2^31 stay at once whether given or grown (CANON_COSTS F19).
- Nested shifts: `along` nested $k$ times runs in one turn — 32 nested cost about what 16 do (CANON_COSTS F13, F14).
- Mixed list/scalar holdings: R51 (a rule given a holding laid from a list beside a whole number panicked) is answered (CANON_COSTS F25).

## Equations & universal residue proofs

Every function on $\mathbb{Z}/p^k$ is built from the engine's four operations (including `zero`) and runs at every place at once (`HE-SIL-22`, `-23`, `-29`). Never write a premise with a product of unknowns or search by loop:

```hny
x = read(holding(square(2), [343, 1], [0..342]), 7, 3)  -- every residue of x at stage 7^3
root(a) = zero(a * a - 2)                                -- equation rule
ask total(root(x) after 1)                               -- solution count: 2
ask (root(x) after 1) at [108, 0]                        -- check 108: 1
```

Two unknowns live as two holdings on a plane (`circle(x, y) = [zero(x * x + y * y - 1), y]`, read `at 0`; avoid `here`, which steps place by place). Because stage projection preserves sums and products (`HE-SIL-35`), universal whole-number identities hold iff they hold at every residue (`total(lift(even(n) after 1, 6))` at stage 2). Worked lines: `honeyapi/object/honey.closure.hny` parts 5–6; plain-word generation: `honey_plant`.

## Inter-machine lines & digests

No Honey V1 program opens the network directly. Use `hny carry FOLDER PORT` (`LANGUAGE.md` §7): it sends `FOLDER/said` to peers listed in `FOLDER/peers` and stores each peer's newest line in `FOLDER/heard`, read by programs via `file(...)`. Compute a text's SHA-256 with `digest(t)` (`9.7b.hny`, a Design Choice) and mark lines as that spec program does.

## Traps

- **Reserved words:** Built-ins (`digit`, `total`, `text`, `read`, `same`, `land`, `link`, `beat`, `carry`, `tower`, …) are refused as names; check `honey_language {"doc": "canon_words"}` and `honey_run {"mode": "check"}`.
- **Rule arity:** A place rule MUST return as many values as it receives (fewer walls at the rule; more walls at `at 0`). Pad arguments and run to read every wall (`check` only counts them).
- **Chaining & recursion:** Applying a rule directly to a rule's result walls — bind `v1 = s1(u) after 1` first. Self-calling rules pass `check` but wall on every `ask` (use `until`). Cyclic crystals are refused with the cycle named.
- **Stages & precedence:** `total` at stage $2^8$ wraps mod 256 (`lift(h, 15)` first). Residues refuse `div` and `<` (compute in whole numbers, project last; `text` on a holding requires a stage). `div`/`mod` take everything to their left (`1 + 4 div 2 == 2`); bracket sums after `div`, `mod`, `at`, `after`. Holding-level `x mod m` works outside rules without stepping; whole-number sums with `along` past ~2^63 wall (read at a stage).
- **Geometry & CLI:** `along(u, 0)` at $x$ reads $x + 1$; patches wrap at edges; hex holdings require even row counts. `--orders` takes one file (`hny merge lib.hny P.hny > m.hny` first). `--values` prints UTF-8 (send binary as base64). Isolate walls one variable at a time before blaming `hny`.

## Examples (`skills-revised/honey-lang-2/examples/`)

| File | Shows |
|---|---|
| `01_sum_a_csv_line` | Parse a text with a state stepped `until` the end |
| `02_read_a_file` | `file(...)`; count, sum, largest; a branch as a value |
| `03_a_list_grown_in_a_base` | Sequence in a base; `lists.hny` joined |
| `04_tables_and_texts` | Keyed table `at`; `for ... ask`; texts |
| `05_what_is_known` | `decided`, `a choice`, `a wall` |
| `06_read_at_any_tick` | Rule of sums jumped to tick $10^{30}$ |
| `07_every_place_at_once` | `along` everywhere; bits, `lift` |
| `08_far_along_a_line` | Doubling checked against direct product |
| `09_clocks_and_light` | Clock states, ticking, light |
| `10_answers_are_values` | Answer parts; `ratio`; recursion's wall |
| `11_refused` | First refusals via `hny check` |

## Workflow & verification

1. Copy the closest example and write `P.answers` first.
2. Run `honey_run {"file": "P.hny", "mode": "check"}`, fix every refusal, then verify `{"expect": true, "orders": 12}` and confirm `Nothing stepped.` (or every step tagged).
3. Regression check: `honey_compare {"folder": "skills-revised/honey-lang-2/examples", "joins": {"03_a_list_grown_in_a_base.hny": ["Honey Lang2/honey/lib/lists.hny"]}}` → `0 differ`.
4. After any skill or language change: `honey_audit {"what": "gate"}` and `honey_versions {}`.
