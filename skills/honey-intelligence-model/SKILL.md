---
name: honey-intelligence-model
description: Operate, debug, test, and feed HoneyMind (~/HoneyDev/HoneySound/intelligence_model): Growth Line (loop/LOOP1, plant/, measure/), Law-L1 Flow Half (flow/), and all four feeding workflows, audited under HE-AUD-01 without Python.
---

# HoneyMind — Operating, Debugging, Testing & Feeding

> **Active Swarm Note:** Active Zero-Trust multi-bee swarm intelligence now runs in **HoneySwarm** (`/home/kingchipo/AGDEV/HoneySwarm/`, load the **`honeyswarm`** skill) compiled and aligned with **HoneySpeak + HoneySpeakC** (`honeyspeak`, `honeyspeakc`). Use this skill strictly when maintaining the legacy `~/HoneyDev/HoneySound/intelligence_model/` repository (and read-only `~/AGDEV/honeymind/` v6.0.0 corpus).

**HoneyMind** lives in `~/HoneyDev/HoneySound/intelligence_model/` and comprises two halves:
- **Growth Line** (judge half): `loop/LOOP1/`, `plant/`, `measure/`.
- **Flow Half** (`flow/`, stages F0–F7, Law L1): learning where the judge is silent — **distinct from Honey V1's `flow on` corpus directive**.

Check live versions via `honey_versions {}` or `hny version` (never trust version pins in notes). `HE-IMV-01` and the 5 December README predate this build; never take them as current HoneyMind.

**Method:** **HE-AUD-01 is definition** — follow `honey-auditor` for cross-script auditing, `GLOSSARY.md` for canonical terms, and `mcp/honey/instructions.md` for MCP tool routing and `honey_run` step verdicts.

## 1. Read First & Folder Rules

1. `AGENT_PROMPT.md` (note: `AGENT_PROMPT_LANGUAGE_READING.md` and `HONEY_LANGUAGE_MODEL_THEORY.md` are absent under `~/HoneyDev` — say so).
2. `MISTAKES.md` (12 recurring fault patterns), `STATUS.md` (to its last line), and `ROUND_SHEET.md` (10 lines filled and hashed before running).
3. For Flow Half work: `HANDOFF_FLOW_2026-12-19.md`, `ROADMAP_FLOW_2026-12-18.md`, and `flow/README.md`.

- **No Python anywhere** (`AGENT_PROMPT` §4 rule 4): do not run the Python kit here. Every check is a Honey V1 (`hny`) program (`file(a) == file(b)`, a `whole`).
- **Mending a language gap:** edit `~/HoneyDev/HoneySound/honey_lang_copy` (founder, 5 Dec) after checking `honey_versions {}` and model changes; make the smallest fix and verify all specs match recorded answers before use.
- **Experiment discipline:** one change per round, predicted and hashed (`tests/sheets/NAME.md` before; `tests/results/NAME_result.md` after with F1/F2 planted faults and a second script). Never aim at percentages (`MISTAKES` #10); report them only.
- **Boundaries & feeding hygiene:** never edit `Honey Lang2/`, `Honey-Model/` (except `_submissions/inbox`), `honeygraph/`, or Bible study; never delete (move superseded data to `_to_delete/`). When feeding another agent's copy, edit only at the founder's word, keep `NAME_before_<what>.ext` backups, ask the same lines before and after (`honey_ask`, `honey_plant`), log a `tests/sheets/` sheet stating what was not run, and do not commit unasked.

## 2. Epistemic Standings (Carried, Never Raised)

- **Six native Honey V1 (`hny`) standings** (`LANGUAGE.md` §1): `decided`, `a choice`, `a wall`, `learned`, `new`, `silent`.
- **One HoneyMind-only speech standing:** `told` (a speaker's word alone; lives only in HoneyMind's `told` part — **never** native `hny` and **never** promoted to `decided`).
- Feeding changes what HoneyMind holds, never the standing a claim deserves. A conjecture stays a conjecture.

## 3. Architecture & Component Map

| Subsystem | Paths & Entrypoints | Contract, Build & Known Faults |
|---|---|---|
| **Loop runner** | `./speak.sh "line"`, `loop/LOOP1/loop.sh`, `order.txt`, `pick.hny`, `try.sh NAME "line"` (`RUN=dir`) | 3-line contract (`RUN/NAME.txt`): L1 `1` held / `0` not / `2` failed run (never silence/wall; errors in `RUN/NAME.err`), L2 reply/reason, L3 standing/unread. Run `hny` as `HONEY_ONE_CORE=1 timeout 20 "${HNY:-$HOME/bin/hny}" run FILE`. |
| **`parts/speak` & `one`** | `loop/LOOP1/parts/speak` (`SPEAK1`, 1st in `order.txt`), `parts/one` (`BORDER1`) | `speak`: HoneySpeak input; edit `head.part`/`tail.part` → `lay.sh` → `build.sh` (copies `honeymcp/post/sounds.hny`; rebuild `one` first). `one`: holds men as numbers, judges with world + `learned.hny` (`"Learned, not told"`); world merges homonyms (Haran, Edom) — read `m_` lines in `parts/one/data/one.hny` first. |
| **`parts/grammar`** | `loop/LOOP1/parts/grammar` (`GRAMMAR1`/`VOCAB1`/`STAGE1`/`TOLD1`/`JOIN1`) | ≤12-word sentences via LGF + rules (`m_n.txt`, `m_v.txt`, `m_x.txt`, `nouns.txt`; `build.sh` ~6 s). `meanings.sh` lays free `record/dcs` and non-commercial `record/noncommercial` (never expose `second.tsv` or `noncommercial` in a page). Edit in a copy before installing; verify with `tests/rules/read.sh`. |
| **Other & new parts** | `parts/{told,itself,reader,relations,panini,english}` | Every new part needs `part.sh` + `build.sh`, a line in `order.txt`, PK/ANS/GRD in `layer/out.part`, an `about.sh` row, a `ui/www/index.html` example, and a `record/` licence. |
| **Layer & UI** | `loop/LOOP1/layer/` (`LAYER1`), `ui/honeymind.sh` (local) | After any part/data change, run `layer/build.sh` (~14 s), then `tests/prompts60/run.sh loop/LOOP1 OUT` (`TMPDIR` on disk with room; 68/69 record). |
| **Planter (`plant/`)** | `plant/plant.sh "req"` (`honey_plant`), `pl1.hny`–`pl6.hny`, `fa.hny`, `eq.hny`, `scripts.hny`, `order.hny` (`ORDER1`), `doc_read/*.hny` | Forms are built (`./forms.sh "$HOME/HoneyDev/Honey Lang2"` under folder lock), never hand-edited. Always read the generated program before trusting the judge's answer: unmatched clauses may emit letter-holdings (`"silent: not read whole"`), and wrong forms can still return `decided`. `order.hny` checks word order via one running-product jump. Bottleneck: `r1` (`varna.hny`/`hear.hny`) walk → jump target. |
| **Measure (`measure/`)** | `measure/measure.sh "req" ["alt"]` (`MEASURE1`) | Checks request vs planting on one machine (held words/numbers, brought numbers, open answers, turned-clause diffs; `0` apart is whole). `ALTER='s/a/b/'` plants a fault that must wall. See `tests/sheets/MEASURE1_RULE1.md`. |
| **Flow Half (`flow/`)** | `flow/` (`gate.sh`, `kept/`, `refused/`, `learned.hny`, `holdings.txt`), F0–F7, Law L1 (`HE-FLH-01..08`); parts `near` (`samīpe`), `next` (`NEXT1`), `words` (`WORDS1`) | Keeps only what the judge decides (`flow/gate.sh`). Every test MUST use a fresh `FLOW_HOME` under `flow/tests/`. **Never walk long text with `at0`:** `parts/words/find.hny` uses a plane + running-product count + binary halving (0.16 s whole Bible vs 2 m 50 s `at0` walk; 8 s build). Counts never fade; a failed witness loses a whole unit or nothing; holdings join by adding. |

## 4. Four Feeding Workflows (Cheapest First)

Always report which workflow was used (`"Kept as told"` ≠ `"taught the law"`), and report any failed hand reading beside engine output.

1. **Tell it (seconds; standing: `told`)**
   - State a fact via `honey_ask "A is B."` (questions are refused).
   - Neither side may hold joining/asking words (`of, in, on, to, for, from, with, by, at, as, than, so, when, where, which, that, and, or, if, not`); reword plainly (e.g., `"Every even number above 2 is one prime plus one prime."`).
   - Check: `honey_ask "What did I tell you?"`. Retract: `"Forget what I told you about X."` Lives in the agents' run folder, not the founder's.

2. **Rebuild the record (~10 s; standing: `learned` or `decided`)**
   - Use after registry, canon, or `LANGUAGE.md` updates. Check `parts/*/data/laid.txt` and `record/SOURCES.md`, then run part builds on the founder's machine:
     - `told/build.sh` — move `data/` to `_to_delete/told_data_<time>` first (refuses otherwise).
     - `reader/build.sh` — writes in place; copy `data/` to `_to_delete/reader_data_<time>` first.
     - `itself/build.sh` — keeps old data; verify `data/words.txt` is non-empty if `LANGUAGE.md` table markers changed.
     - `relations/build.sh` — rebuild only when King James rows change.
   - Append dated md5 and count rows to `record/SOURCES.md` (example: `honeyapi/runs/honeymind_laws/train.sh`).
   - A new law enters this path only after registry promotion (`Honey-Model/_submissions/inbox` → review → founder promotion); `supply` takes a hypothesis, conditional result, or conjecture — never an open question.

3. **Feed a volume (interactive via `./hoist.sh`; standing: `learned`)**
   - Plain text only (PDF/Word refused).
   - `:look FILE NAME` (dry run) · `:feed FILE NAME LICENCE` (copies to `record/volumes/`, updates `SOURCES.md`, digests on founder's yes) · `:volumes` · `:unfeed NAME`.

4. **Teach the planter new words (~1.5–3 min; writes program + judge answer)**
   - Add a standalone Honey V1 program to `plant/doc_read/` (work answers by hand first; comment block above a line supplies its words, separated by blank lines). Three form kinds:
     - **Single line** starting with `know`, `number`, `state`, `ask`, `crystal`, or `plant`.
     - **Zero-test rule block** (`holds(x) = zero(...)`, stage after `modulo`, `RULE1`): prime-power congruences in 1–2 unknowns or universal/empty whole-number statements (composite stages like 12 stay silent; ambiguous expressions return `a choice`).
     - **Sized block** (`GOLDBACH1`, question under a comment containing `"at the size"` for `every`/`each` clauses): name symbols by request words, put size on its own line, keep multi-digit constants few. Multiple sizes never decide `"for every number"`.
   - **Traps:** built-ins (`order`, `tower`, `chosen`, `engine`) cannot be variable names; rule comparisons take numbers, not placed holdings.
   - **Build & verify:** test code edits (`fa.hny`, `pl2a.hny`, `pl6.hny`, `measure/read.hny`) in a copy first, then `cd plant && ./forms.sh "$HOME/HoneyDev/Honey Lang2"` (holds planter lock). Verify with `./check_requests.sh OUT` vs `after_rebuild.out` (programs and answers must match), `RULE1`'s six requests, and `measure/measure.sh "req"` (`"the same standing"`).

## 5. Ten Yardstick Laws & Gate Pass P4

All ten are stated in HE-RTR-01; HE-RTR-01 is definition. HE-RDN-32 is numerical and carries only the shuffled-baseline clause.

1. Order means nothing (HE-OPN-02).
2. What is planted is kept.
3. More planted never un-decides.
4. Planting the reply back changes nothing.
5. A wall comes exactly when nothing completes.
6. Decided is what every completion shares: it survives the loss of any one witness.
7. A choice is counted, and what decides it does decide it.
8. The same meaning in another script gives the same decided parts.
9. Any depth stands alone (HE-RTR-01).
10. Nothing is lost: a statement read, then asked, is returned (HE-RTR-01).

**Gate P4:** `CANON/gate.py` reads this file as auditor text — every cited `HE-` id must exist, every unbracketed `HE-X is <status>` must match `registry.json`, and Laws 1, 9, and 10 must match their cited result. Bracketed statuses are ignored by P4; verify with `honey_result`.

## 6. Verification Checklist

- Changed part: `loop/LOOP1/try.sh NAME "line"`, then `layer/build.sh` and `tests/prompts60/run.sh`.
- Changed planter/forms: `plant/check_requests.sh OUT` and `measure/measure.sh` (with `ALTER` planted fault).
- After a new `hny`: `tests/results/HNY46/both.sh NAME HNYPATH` (compare `.tsv` line for line), verify `loop/LOOP1/parts/itself/data/laid.txt` hashes, and run `honey_versions {}`.
- After editing this skill: `honey_audit {"what": "gate"}` (must add 0 unreleased walls).
