# Honey V1 Light Engine Reference

Companion to [`SKILL.md`](SKILL.md) for computing inside the **Honey Model** light engine: linear-light jumps, prime clocks, crystals, bit-lanes, and gates/circuits. Before building, look up `clock`, `tick`, `wall`, and `choice` via `honey_define`, read crystal limits via `honey_language {"section": "6"}`, and check rule costs via `honey_language {"doc": "costs", "section": "1"}`.

## 1. Task shape: jumps, clocks, and choices

Call `honey_shape` before writing a line. Separate every task into three parts:
- **Linear time (jump):** Any linear rule evolves to tick $T$ as $s^T$ in $O(\log T)$ squarings (`HE-FLR-03` is proved). Tick $10^{30}$ costs roughly what tick $100$ does.
- **Numbers on clocks:** Keep numbers on prime clocks where `+` and `×` take one turn with no carry. Recover true sizes only at the end by joining clocks (`HE-OPN-02` is proved), strictly below the product of primes (`reach`).
- **Choice steps (the real cost):** Comparisons, thresholds, and gates cannot jump; each costs one `choice step` evaluated across all places at once.

Do not rebuild classical gate hardware unless the circuit itself is the object: 256 sixteen-bit products take ~2.0 s as an 834-layer NOR circuit (`circuit_mult16.hny`) versus ~6 ms on clocks (`clock_mult.hny`). Every `honey_run {"trace": true}` judges steps (`Nothing stepped.`, `Stepped by choice: …`, or unfinished `STEPPED, no choice named: …`). Annotate every required step inline with `-- choice <RULE>: <why>` or `-- no jump <RULE>: <why>`.

## 2. Measured jump-vs-step engineering lessons

- **Split layer kinds:** Give each circuit layer kind its own small rule instead of stepping one multi-phase rule 0 ticks off-phase (~82 s → ~9.2 s in `HoneySound/light_engine/multiplier/`).
- **Cross-check by alternate cuts:** Verify a jump $L^{500}$ against $L^{377} L^{123}$ rather than stepping (~1.8 s → 95 ms).
- **Stage choice for far ticks:** Plain primes step near ticks (1M places: $T = 10^3$ in 0.5 s, $T = 10^5$ in 44 s), whereas $p = wk + 1$ jumps $T = 10^{30}$ in ~41 ms.
- **Period/day discovery:** Test `divisors(p - 1)` by single jumps (e.g., $p = 1000003$ takes 7 choices, not $500{,}001$ steps).
- **Conditional skip via 0/1-tick jump:** `(r(args, o) after c) at k` with `r(args, o) = [args, work(args)]` computes nothing when $c = 0$ (gating by `* 0` still evaluates `work`).
- **Inlined walks & named texts:** A `walk` (`until`) stays in machine words only as one flat rule carrying small integers and reading named texts by index — never call helper rules inside `until` and never re-walk a large text per line (walk once; carry an offset, not a slice).
- **Name every pass of a jump:** Never nest `after` inside another `after`'s argument (inner passes re-evaluate on every outer tick); bind `_O1 = pass1(_O0) after k`, `_O2 = pass2(_O1) after k`, etc.
- **Clock hashing for lookups:** Map fixed vocabularies onto distinct residues modulo a prime (or track two clocks `(a * 256 + c) mod p` during a walk and confirm only on dual match).

## 3. Library (`skills-revised/honey-light-engine/library/`)

Join only the files you need (every named list in a joined file is evaluated):
```bash
hny run library/light_engine.hny [library/clocks.hny] [library/read64.hny|read1024.hny|read_near.hny] your.hny
```
- **Program hooks:** Define `beam(u)` as one linear rule of sums and fixed products (e.g., `u + along(u, 0) + 3 * along(u, 1)`, or `beam(u) = u` when static), and `reading(p)` when recovering true sizes.
- **Provided words:** `light_engine.hny` gives `plane`, `places`, `xy`, `spot`, `source`, `at_prime`, `jump`, `towhole`; `clocks.hny` adds `true_size`, `reach`, `age`, `clocks64`, `clocks1024`, `clocks_near`, `by256`. `along(u, 0)` reads $x + 1$ (light travels toward $-x$).
- **Stages:** Far ticks over $> 4096$ places require $p = wk + 1$ (`clocks64`/`clocks1024`); near ticks or small worlds accept any prime (`clocks_near`); binary bit-lanes use stage 2 with `total(lift(h, k))`.

## 4. Crystals, bit-lanes & circuits

- **Crystal laws:** Nothing moves between places (`HE-MOV-06` is proved); `beam` is a Design Choice. Read any crystal tick directly via `c at [x, y] after k` (`HE-TIM-01` is proved). Inspect regions with `walls(c)` and `domains(c)` (`HE-WAL-01` is numerical; `HE-WAL-04` is proved).
- **Planting & growth:** Plant on a full place — the origin decides nothing (`HE-CRT-02` is proved). One `grow` round equals two unit Steps. Read wall differences from `ask c` (planted differences are not wall differences). Limits: side $\le 769$, stage $\le 2^{28}$.
- **Bit-lanes & circuits:** Pack independent cases as parallel lanes on stage 2 (`search_lanes.hny`) so one `choice step` evaluates all lanes simultaneously. Build explicit gate circuits (`circuit_adder16.hny`, `circuit_mult16.hny`) only when the gate graph itself is under study.

## 5. Traps

- Only single-holding rules of sums and fixed scalar products jump; multiplying by another holding or a mask steps (refused past $10^7$ ticks).
- Reserved/library words refused as names: `light`, `lay`, `at`, `on`, `engine`, `grow`, `next`, `digit`, `total`, `closes`, `off`, `world`, `same`, plus library definitions.
- Bracket `div`, `mod`, and `x at [a, b]` before sums (`1 + 4 div 2 == 2`). Guard exponents and divisors even when multiplied by 0: `2 ^ (k * (k >= 0))`.
- Plane wraps as a torus: keep $T < \text{width}$ for open-plane counts. Keep stage $< 2^{30}$ (at $2^{31} - 1$, ~400× slower) and plane side $\le 100{,}000$.
- `until` evaluates its initial state and body even on exit; always add an explicit bound `+ (k >= limit)`. Never carry a holding in `until`'s state; name texts instead of passing slices or values.
- Always `lift(h, k)` before `total` at a stage, and check true sizes against `reach` before claiming exactness.

## 6. `examples/RUN.tsv` & verification

Every light-engine result requires a second independent script and a planted fault that catches a break. `skills-revised/honey-light-engine/examples/RUN.tsv` specifies exact joins for the 12 gate examples:

| Examples (`examples/`) | Joined library files (`library/`) |
|---|---|
| `far_tick`, `search_lanes`, `circuit_adder16`, `circuit_mult16` | `light_engine.hny` |
| `clock_mult` | `light_engine.hny`, `clocks.hny` |
| `choice_between_jumps`, `planted_choice`, `true_size` | `light_engine.hny`, `clocks.hny`, `read64.hny` |
| `trinomial`, `planted_trinomial` | `light_engine.hny`, `clocks.hny`, `read_near.hny` |
| `text_as_light`, `planted_text_day` | *(standalone — no library join)* |
| `examples/crystal/*` (5 files) | *(standalone — run outside `RUN.tsv`)* |

- `honey_compare {"folder": "skills-revised/honey-light-engine/examples"}` (auto-reads `RUN.tsv`) and `{"folder": "skills-revised/honey-light-engine/examples/crystal"}` → `0 differ`.
- `honey_run {"file": "...", "joins": [...], "expect": true}` → 0 diffs, and no unlabelled steps.
- Run `honey_audit {"what": "gate"}` and `honey_versions {}` after any edit.
