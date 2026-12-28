---
name: honey-auditor
description: Cross-script auditing (HE-AUD-01), running the canon gate and whirlpool (P1–P6 via honey_audit), and querying or rebuilding HoneyGraph (honey_graph, honeygraph/build.py) and its published pages.
---

# Honey Auditor, Canon Gate & HoneyGraph

Adopt canonical terms from `GLOSSARY.md` and workspace rules from `/home/kingchipo/GEMINI.md`. Never hardcode stale version or graph counts—query `honey_versions {}` and `honey_graph {"command": "stats"}`.

> **HoneySpeak-Native Alignment Boundary:** The Python/Rust commands listed in §2–§3 (`gate.py`, `whirlpool.py`, `build.py`, `cargo`) belong **strictly to read-only legacy `~/HoneyDev/` upstream maintenance**. For all new work in `~/AGDEV/` (`honeyspeak`, `honeyspeakc`, `HoneySwarm`), auditing and gating remain **100% Pure HoneySpeak + HoneySpeakC (`hsc_gate.sh`, `verify_all.sh 12`, `--orders 12`, ZERO Python/Rust/C/JS)**. For HoneyMind's folder, also read `honey-intelligence-model` (and `honeyswarm` for active swarm intelligence).

## 1. Auditor Method (`HE-AUD-01`)

HE-AUD-01 is definition: the model's reading turned on its own work (Law 8 of `HE-RTR-01`, definition: the same meaning in another script gives the same decided parts). A bug is a fact two scripts (presentations of one structure, `HE-1`) state differently; find it by reading the fact everywhere, not by guessing.

**Epistemic boundary:** Keep **Auditor verdicts** (`confirmed`, `a wall` naming both scripts, `unaudited`) distinct from the **6 native Honey V1 standings** (`decided`, `a choice`, `a wall`, `learned`, `new`, `silent`). Never promote (`learned` never becomes `decided`); `a choice` or `a wall` is an answer.

1. **Name one fact as one value:** e.g., "this rule is read at once" or "HE-RDN-32 is numerical"—never vague ("it is slow").
2. **Read every script that states it:**
   - Canon (`honey_language` `canon_ground` / `costs`) and model (`honey_result`, `honey_define`, `honey_graph`).
   - Language (`honey_language` `language` / `status`, spec `.answers`, `hny features`) and another implementation in the program.
   - Fresh run (`honey_run` with `expect`/`trace`, `hny run P --orders 12`) and record/ledgers (`honey_drift {}`).
3. **Judge via Honey V1 `whole`:** two agree → `confirmed`; two differ → `a wall` naming both scripts; one only → `unaudited` (say so).
4. **Read both sides of the wall:** usually one script writes a thing as something it is not (e.g., a move as index arithmetic). The registry and proved model results outrank a trace, note, or guess.
5. **Correct in the model's own words:** coin no word; prefer closed-form jumps (HE-SIL-36 is proved: a fixed move is one turn; sums at any tick; yes/no in bits). Before saying something cannot be written, search the model wider and try another form; if truly unwritable in Honey V1, brief the language agent naming which part and why—never fall back silently to Python.
6. **Falsify & verify:**
   - Write and SHA-256 hash your prediction (`.pred.md` + `.sha256`) *before* running; one change per round.
   - Match every byte over real cases via a **second independent script**; verify a **planted fault** (e.g., offset +1) walls.
   - Confirm `--orders 12`, jump discipline (`Nothing stepped.` or named `-- choice <RULE>:`), before/after timing, `honey_compare` on any changed folder, and checksum readback of every write.
7. **Report:** fact, readings, wall, correction, checks with numbers, and what remains open (correct wrong claims in place, dated).

**Auditor traps:**
- **Two scripts, two forms:** `CANON_COSTS` F21 (`u + u` past 2^31, at once) vs F24 (with `along`, place by place)—verify both scripts measure the same form on the same build.
- **Totals hide moves:** a sum over a closed patch survives shifts; check individual places, not only totals.
- **Copies are one witness:** a split test set or two files read through one parser is not a second script.
- **Learned ≠ decided:** weights are `learned` (HE-WWT-01 is definition); chance is over the whole search (HE-RDN-32 is numerical).
- **Overstated grounds & parser blind spots:** read the cited statement directly; scan every ID on a line (e.g., `weakest ground: open (HE-…)`). P4 only parses `HE-X is <status>` (not `HE-X (proved)`—verify bracketed citations via `honey_result`). `audit.py` hashes values mod 1,000,003 (walls are real; confirmations hold up to hash collision).

## 2. Canon Gate & Whirlpool (`honey_audit`)

Run after every new `hny` build, registry/canon rebuild, or skill change: `honey_audit {"what": "gate"}` or `honey_audit {"what": "whirlpool", "texts": [...]}`. Run with `"plant": true` to confirm every pass walls a planted fault.

| Pass | Scripts compared | Facts checked |
|---|---|---|
| **P1** | Language `status(id)` ↔ `CANON_GROUND.md` | Each ground result's status |
| **P2** | `canon.json` ↔ spec `.answers` ("rests on" + certificate lines, not merely named IDs) ↔ fresh spec runs | "X is shown by S"; "X is in the ground" |
| **P3** | Canon text ↔ `registry.json` | Ground names; reach status words |
| **P4** | Auditor texts (`gate.py` reads `honey-intelligence-model/SKILL.md` + kit) ↔ `registry.json` | Every ID exists; `HE-X is <status>`; laws 1, 6, 9, 10 key phrases |
| **P5** | `gate.py`: `CANON_COSTS.md` ↔ fresh trace ↔ `CANON/costs/CLAIMS.tsv` (`whirlpool.py`: `ground.tsv`, `MODEL_PIN.tsv`, `hny version`, `HONEY_MODEL.md`, registry) | Form reading (`at once` \| `place by place` \| `panics`; times >3× off listed as `learned`, never judged); ground & version pins |
| **P6** | Skill `examples/[0-9]*.hny` or `examples/RUN.tsv` (top folder only) ↔ recorded `.answers` | Fresh run matches recorded `.answers` block by block |

**Canonical scripts (no duplicate `.py` files):** `KIT=~/HoneyDev/Honey-Model/03_VERIFICATION/independent_checks/data/version/` (`audit.py`, `whirlpool.py`, `METHODS.md`; `HoneySound/kit` 1.1 is not on this machine) and `~/HoneyDev/Honey-Model/CANON/gate.py`. Python only reads files and writes lines; Honey V1 `whole` decides. Custom TSV checks: `audit.py FACTS.tsv NAME [orders]` (rows `fact<TAB>script<TAB>value`).

Manual runs (from your own folder; `-B` keeps `__pycache__` out of the kit):
```bash
K=~/HoneyDev/Honey-Model/03_VERIFICATION/independent_checks/data/version
head -3 ~/HoneyDev/Honey-Model/HONEY_MODEL.md > hm_head.txt
HNY=~/bin/hny HM_HEAD=$PWD/hm_head.txt python3 -I -B ~/HoneyDev/Honey-Model/CANON/gate.py \
  ~/HoneyDev/Honey-Model ~/HoneyDev/"Honey Lang2" ~/HoneyDev/honeygraph/graph.json "$K" <SKILLS_DIR> <NAME> [--plant]
# Standalone whirlpool (writes <round>.hny, .audit.tsv, .rows.jsonl.gz + /tmp/<round>_status.hny — delete the /tmp file; verify --orders 12):
HNY=~/bin/hny HM_HEAD=$PWD/hm_head.txt python3 -I -B "$K/whirlpool.py" \
  ~/HoneyDev/Honey-Model/CANON ~/HoneyDev/Honey-Model/02_THEOREM_REGISTRY/registry.json ~/HoneyDev/"Honey Lang2" <texts...> -- <round>
```

**`CANON/gate_released.tsv` & wall ownership:** Release only walls read and confirmed non-faults (discovery agent's file; released walls stay listed, never dropped). Keep each round's `.audit.tsv`. Never edit others' folders—patch copies in your own folder and route walls by owner:
- **Canon** (`build_canon.py`, P2/P3/P5 table) → discovery agent (rebuild copy, run `audit_canon.py`, report diff).
- **`Honey Lang2/`** (`ground.tsv`, `MODEL_PIN.tsv`, `src/`, P1/STATUS) → language agent (build with `cargo build --release --locked --target-dir <yours>`, match every spec `.answers` byte-for-byte, run `cargo test --no-fail-fast`).
- **Registry / `HONEY_MODEL.md`** → founder (`Honey-Model/_submissions/inbox`).
- **Skills** (P4/P6) → skill owner (propose edit).

## 3. HoneyGraph (`honey_graph` & Rebuilds)

`~/HoneyDev/honeygraph/` holds one read-only dependency graph joining **Honey Model**, **Honey V1**, and **Honey Extract (`hx`)**. Never edit upstream repos or hand-edit `graph.json`, `nodes.tsv`, `edges.tsv`, or `data.json` (change `index.html` or scripts only when the founder asks). **HoneyGEM is not cloned here** (no gem nodes/edges; say so and never answer HoneyGEM questions from the graph or memory). Excluded copies: `_to_delete/`, `_scratch/`, `_x*/`, `golden/`, `history/`.

### Querying (first, before grepping source folders)
- Use `honey_graph` for where a node lives, what it rests on (`under`), what rests on it (`over` / change impact), how two connect (`path`), `UNREGISTERED` citations, `lowers to` / `shown by`, and which source made a page.
- Start with `honey_graph {"command": "stats"}`, then `find`, `show`, `under`, `over`, or `path` with `args` and optional `type` (`result`, `word`, `program`, `module`, `term`, `hxconstruct`, ...), `kind` (edge kind), `depth`, `limit`. CLI in `~/HoneyDev/honeygraph`: `python3 hg.py <cmd> ... [--type ...] [--kind ...] [--depth N] [--limit N] [--json]`.
- IDs: `HE-1`, `word:clock`, `hny:honey/programs/blocks.hny`, `hx:lib/hx.hny`, `hxconstruct:page`, `hxproposal:P5` (short names resolve; full types/kinds in `honeygraph/AGENTS.md`).
- **Graph traps:**
  - Edges read **source rests on target**, except `audits` (exclude via `kind` when tracing grounds).
  - `under` via `uses` fans across `program.rs`—for a word's own grounds use `kind: "made in"` and `cites` with `depth: 2`, `type: "result"`.
  - Links are parsed from source text: a missing link is not independence, and `hx` `speaks` links can be loose. Always verify wording/status via the node's `path`, `honey_result`, or `honey_define`, and confirm every quoted ID with `honey_graph {"command": "show", "args": [ID]}`.

### Rebuilding (`build.py` — founder-authorized Python graph tool)
Run each step as its own shell call in `~/HoneyDev/honeygraph` (temporary files outside the five repos; reflects only research already in `registry.json`):
1. **Staleness check:** `honey_drift {}` (or `python3 ../honeymcp/drift.py`). If `graph newer than its sources` is `agree` (not `LAG`) and no update was asked, say so and stop.
2. **Snapshot & rebuild:** `cut -f1,2 nodes.tsv | sort > "$TMPDIR/hg_old.txt"; python3 build.py` (~7 s; overrides: `--model`, `--lang`, `--hx`, `--gem`, `--out`). If counts fall sharply or `build.py` fails, stop and do not republish.
3. **Diff nodes (shell only):** `cut -f1,2 nodes.tsv | sort > "$TMPDIR/hg_new.txt"`, then `comm -13` (added) and `comm -23` (gone), `head -40`. Exclude any accidental `_to_delete`/`_scratch`/`golden` additions in `build.py` + `AGENTS.md` and rebuild. If totals rose more than listed IDs, note that an earlier build rewrote `nodes.tsv`.
4. **Regenerate page data** (deterministic; needs `numpy`): run `python3 pages/pages.py model`, `lang`, `hx` (skip `gem` unless HoneyGEM was built; report odd layouts following big graph changes):
   - `pages/model/` → `0e226d3f-3e4c-46b1-8b1d-8d05dba87028` · `pages/lang/` → `0fb6efb2-631f-4264-8333-3fe621db5644`
   - `pages/hx/` → `a998b3b2-5da2-4e09-984f-deb43e9dfcb2` · `pages/gem/` → `613f217b-e4d7-47ee-b7bb-8baa5ffc05ee` (leave untouched without HoneyGEM)
5. **Republish (only if founder asked):** per slug, call `get_artifact` for `version`, then `publish_files` (`slug`, `base_version`, `mode: "patch"`, label `rebuilt from honeygraph`, files `index.html` + `data.json`; `unchanged` is fine; on conflict re-read version and retry). If a slug is gone, create a new page, return the link, and note this skill needs updating.
6. **Verify & report:** confirm `honey_graph {"command": "stats"}`, `honey_graph {"command": "show", "args": [<changed id>]}`, `honey_drift {}` (`agree` on `graph newer than its sources`), and `honey_versions {}`; summarize what changed, new counts, and which pages updated or stayed untouched.
