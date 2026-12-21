# Honey Ecosystem — Unified Skill Architecture & One-Terminology Synthesis Plan

- **Date:** 2026-12-20
- **Authoring Workspace:** `/home/kingchipo/AGDEV/honeyspeak/spec/SKILL_ARCHITECTURE_SYNTHESIS_PLAN.md`
- **Read-Only Audit Scope:** All 11 active skills in `/home/kingchipo/HoneyDev/skills-revised/`, `_saved_in_claude/`, `/home/kingchipo/.claude/skills/`, `/home/kingchipo/HoneyDev/CLAUDE.md`, `/home/kingchipo/HoneyDev/honeymcp/`, `/home/kingchipo/.gemini/antigravity-cli/mcp/honey/instructions.md`, and `/home/kingchipo/AGDEV/honeyspeak/skills/honeyspeak/SKILL.md`.
- **Boundary Status:** Strictly read-only audit — **zero writes** made to `/home/kingchipo/HoneyDev/` or `~/.claude/`.

---

## 1. Executive Summary of Current Pain Points (record)

A full read-only audit of all **12 active skills** (`11` in `HoneyDev/skills-revised/` + `honeyspeak`, totaling `802` lines / `89,288` bytes / ~`22.3K` tokens of `SKILL.md` plus `78` companion files) uncovered four structural problems hurting every agent:

1. **Fragmentation & ~48% Boilerplate Bloat:** 12 overlapping skills repeat identical `"Nothing stepped."` traces (7×), `honey_audit gate` / `honey_versions` footers (7–9×), Honey syntax traps (5×), and HoneyGEM caveats (7×), while splitting single tools into pairs (`honeygraph` + `honeygraph-update`, `honey-auditor` + `honey-whirlpool`, `honey-intelligence-model` + `feed-honeymind`, `honey-lang-2` + `honey-light-engine` + `honey-graphics`).
2. **Bidirectional Sync Drift & Broken Installation:**
   - `/home/kingchipo/.claude/skills/synced/` has **0 Honey skills** installed (only 13 built-in Claude skills; 9 legacy Honey folders sit in `.trash/`).
   - `skills-revised/` and `_saved_in_claude/` have diverged **in both directions**: `_saved_in_claude/` is **newer** on `honey-extract` (has the real 13-room Comb/Cell architecture!) and `honey-lang-2` (has `hny carry` + `digest(t)` on `feeaf31`/`0.89`), while `skills-revised/` is **newer** on 8 other skills (`honey-intelligence-model` with Dec 18 `flow/`, `agent-checklist`, etc.).
3. **12 Concrete Terminology & Version Conflicts:** Four names for Honey V1, four names for HoneySpeak, standings listed inconsistently as 3/5/6/7 (dropping `new` or mixing HoneyMind-only `told`), 3-way `Choice` collision, 5-way `sound` collision, `jump`/`step`/`Step`/`walk` + `-- choice step:` vs `-- choice RULE:` mismatch, `_to_delete/` vs `to_delete/`, conflicting commit rules (`CLAUDE.md` vs `agent-checklist`), and hardcoded `0.87`/`2b35c31` pins rotting across 9 skills (live ground truth: `Honey-Model 0.90`, `hny 1.0.0` `feeaf31`/`0.89`, `hx 1.1.0` `ff69887`, `honeygraph 6,437 nodes / 23,541 edges`).
4. **Hard-Coded Tooling Couplings (Must Preserve to Avoid Breaking `gate.py` & `honeymcp`):**
   - `Honey-Model/CANON/gate.py:L35` reads `skills-revised/honey-intelligence-model/SKILL.md` for Pass **P4**.
   - `Honey-Model/CANON/gate.py:L69-81` globs `skills-revised/*/examples` + `RUN.tsv` for Pass **P6**.
   - `Honey-Model/CANON/costs/CLAIMS.tsv:L5-11` regex-matches phrases in `skills-revised/honey-lang-2/SKILL.md` for Pass **P5**.
   - `honeymcp/{server.py,method.py,gateway.py,test_server.py}` hardcode `honey-lang-2/SKILL.md`, `honey-light-engine/SKILL.md`, and `examples/` + `honey_gfx.hny` paths.

---

## 2. Canonical One-Terminology Standard (Single Vocabulary Across All Skills & MCP)

Every unified skill adopts these exact terms verbatim and removes all local redefinitions:

### A. Canonical Names
| Concept | Canonical Term | Retired Variants |
|---|---|---|
| Host language & binary | **Honey V1 (`hny`)** *(folder path only: `Honey Lang2/`)* | `Honey Lang 2`, `Honey Lang`, `Honey 1.0` |
| Sanskrit programming & agent language | **HoneySpeak** *(1 word; note `padapāṭha` mode for `post/`)* | `Honey Speak`, `"the/our agent language"`, unnamed |
| Higher-level closure language | **Honey Extract (`hx`)** | — |
| Intelligence system | **HoneyMind** *(with **Growth Line** = judge half, **Flow Half** = Law-L1 `flow/` learning; distinct from `flow on` corpus directive)* | `"the intelligence model"` as proper noun, `"self half"` |
| Mathematical record | **Honey Model** *(never hardcode version; query `honey_versions`)* | hardcoded `0.87`/`0.88` headers |
| Dependency graph | **HoneyGraph** (`honey_graph`) | — |
| Lookup/post MCP server | **Honey MCP (`honey`)** | — |
| Quarantine directory | **`_to_delete/`** | `to_delete/` |

### B. Strict Epistemic Layers (Never Mix Across Layers)
1. **Honey V1 Native Standings (exact 6, `LANGUAGE.md` §1):** `decided`, `a choice`, `a wall`, `learned` *(never promoted to `decided`)*, `new`, `silent`.
2. **HoneyMind Speech Standing (+1, HoneyMind only):** `told` *(speaker's word alone; never native `hny`, never `decided`)*.
3. **Honey Model Registry Statuses:** `proved`, `numerical`, `hypothesis`, `open`, `source`, `definition` *(quoted verbatim from `honey_result`)*.
4. **Operational Verdicts (distinct from engine standings):**
   - Auditor (`HE-AUD-01`): `confirmed`, `a wall` (naming both scripts), `unaudited`.
   - `hx` / HoneySpeak `expect`: `held` (`सिद्धम्`), `broken` (`भग्नम्`).
   - Program Gate (`honeyspeak_gate.sh` / `CANON/gate.py`): `ADMITTED` / `REFUSED`.

### C. Disambiguated Overloaded Terms
- **`a choice` vs `Design Choice` vs `choice step`:**
  - `a choice` (lowercase, with article) = **only** the Honey V1 engine standing.
  - `Design Choice` = human/program modelling choice not forced by the Honey Model (e.g., `HE-MNY-01`, explicit `·` separator).
  - `choice step` = non-linear runtime branch/comparison/threshold that cannot be jumped.
- **`sound` (4 explicit qualifiers; retire undefined `"tone"`):**
  - **Soundness** (`sound modulus`, `soundness test`) — registry algebra (`HE-TBK-03`, `HE-SND-04`).
  - **Engine sound** (`sound(n)`, `pitch(n)`) — Honey V1 acoustic/gas readings (`HE-ACU-02`).
  - **`hx` audio clip** (`hx sound`) — `hx` `.wav` generator.
  - **Varṇa / Sanskrit sound** — 50-element Pāṇinian *varṇamālā* (`0..49`; distinct from 54 counted post characters). Replace `"tone"` with `pitch` or `PCM waveform`.
- **`jump` vs `step` vs `Step` vs `walk` vs checklist `item`:**
  - **Model `Step`** (capitalized, `HE-TBK-01`) = unit move on a block.
  - **Execution `jump`** = $O(\log T)$ linear `after T`.
  - **Execution `step`** = tick-by-tick `until` or non-jumping `after T`; allowed only for a real `choice step` or documented `no jump` using ONE canonical comment format: `-- choice <RULE>: <why>` / `-- no jump <RULE>: <why>`.
  - **Execution `walk`** = sequential `until` loop.
  - **Checklist `item`** = use `"item"` (never `"step"`) inside `agent-checklist` (`सूची`).

### D. Single Source of Truth (Zero Duplicated Boilerplate)
- **`mcp/honey/instructions.md`** owns: cheapest-first MCP routing (add missing `honey_graph`, `honey_drift`, and agent `mem` from `post/AGENTS.tsv`), `honey_run` step-verdict rules, and `honey_post`/`honey_save` rules.
- **`CLAUDE.md`** owns: workspace rules, reporting tags (`record` / `ran` / `my inference`), unified commit policy (reconciling Dec 17 founder rule: commit own files, never push), folder map, and the **6-Skill Routing Table**.
- **Individual skills** contain **zero** duplicated MCP routing tables, **zero** hardcoded version/commit/node numbers (point to `honey_versions {}`), **zero** partial reserved-word lists (point to `honey_language {"doc": "canon_words"}`), and **zero** repeated `"HoneyGEM not cloned"` banners.

---

## 3. Consolidated Skill Architecture: 12 Active Skills → 6 Focused Skills

Cuts active skill count by **50%**, frontmatter index by **~55%**, and total `SKILL.md` corpus from **89.3 KB (~22.3K tokens)** to **~46 KB (~11.5K tokens)** with **0% capability loss**:

| # | Canonical Skill Folder | Absorbs / Reconciles | Scope & Agent Trigger | Companion Docs / Gate Preservation |
|---:|---|---|---|---|
| **1** | **`honeyspeak`** | `AGDEV/honeyspeak/skills/honeyspeak` | **Primary natural-language Sanskrit programming skill** (all 11 layers, 38 unified libraries, `honeyspeak.sh`, `honeyspeak_gate.sh`, `Deva == IAST` via `HE-1`). Clarifies relationship to `honeymcp/post/` Sanskrit post bridge. | `AGDEV/honeyspeak/examples/01..12` |
| **2** | **`honey-lang-2`** *(keep folder name for `honeymcp`/`CLAIMS.tsv`)* | `honey-lang-2` (reconciled with `_saved_in_claude/`'s `hny carry` & `digest(t)`) + `honey-light-engine` + `honey-graphics` | **Low-level Honey V1 (`hny`) programming**, jumps/clocks/crystals, and `honey_gfx` rendering. One canonical syntax-trap list and one `"jump, never step"` rule. | `LIGHT_ENGINE.md`, `GRAPHICS_METHODS.md`, `examples/` (preserving `RUN.tsv` for P6 & `CLAIMS.tsv` phrases for P5; thin shim or lockstep update for `honeymcp/server.py:L41`) |
| **3** | **`honey-extract`** | `honey-extract` (**reconciled with `_saved_in_claude/`'s 13-room Comb/Cell architecture!**) | Developing **Honey Extract (`hx` v1.1.0)** in `~/HoneyDev/honeyextract/` (`cell_*.hny`, `comb_00..12_*.hny`, `.hxc`, `expect`). Strips duplicated Honey V1 syntax/step boilerplate. | Points to `honeyextract/COMB.md`, `START_HERE.md` |
| **4** | **`honey-intelligence-model`** *(keep folder name for `gate.py:L35` P4)* | `honey-intelligence-model` + `feed-honeymind` | Operating, debugging, and feeding **HoneyMind** (`~/HoneyDev/HoneySound/intelligence_model/`): Growth Line (`loop/LOOP1`, `plant/`), Flow Half (`flow/`, Law L1, `HE-FLH-01..08`), and 4 feeding workflows. Replaces dense prose changelog with crisp component table. | Preserves unbracketed `"HE-X is <status>"` P4 block for `gate.py`; moves `_to_delete/` drafts out of active skill |
| **5** | **`honey-auditor`** | `honey-auditor` + `honey-whirlpool` + `honeygraph` + `honeygraph-update` | **Audit, Verification & Dependency Graph** (`HE-AUD-01`, `CANON/gate.py`, whirlpool passes, `honey_graph` queries, `honeygraph/build.py` rebuilds). Drops duplicate `scripts/{audit,whirlpool}.py` (canonical copies live in `Honey-Model`). | Points to `honey_audit`, `honey_graph`, `honey_drift` |
| **6** | **`agent-checklist`** | `agent-checklist` (`सूची`) | **Session lifecycle & accountability** (start/end checklist in HoneySpeak Deva+IAST, `check.sh`, `check.hny`). Renames checklist `"steps"` → `"items"`, standardizes `_to_delete/`, reconciles commit rule with `CLAUDE.md`. | `core.txt`, `check.hny`, `check.sh` |

### Agent Convenience: Single 6-Row Routing Table (Lives in `CLAUDE.md`)

| If your task is... | Load this ONE skill |
|---|---|
| Write, run, or verify Sanskrit programs / bilingual dispatch / media / NTT / HoneyMind primitives in HoneySpeak | **`honeyspeak`** |
| Write raw Honey V1 (`hny`) code, linear-light jumps, crystals, or `honey_gfx` pictures | **`honey-lang-2`** |
| Develop or debug Honey Extract (`hx` `.hxc` / 13-room Comb compiler) | **`honey-extract`** |
| Debug, test, or feed HoneyMind's live home (`HoneySound/intelligence_model`) | **`honey-intelligence-model`** |
| Audit facts across scripts (`HE-AUD-01`), run canon gate/whirlpool, or query/rebuild HoneyGraph | **`honey-auditor`** |
| Start or close an agent work session (`सूची` accountability checklist) | **`agent-checklist`** |

*(Optional project-local skills `flee-the-tides` / `flee-the-tides-docs` remain inside `~/HoneyDev/FleeTheTides/`, outside the 6 global Honey skills.)*

---

## 4. Phased Execution & Safe Migration Plan (Zero Breakage)

### Phase 1 — Stage the Complete Unified 6-Skill Suite in `/home/kingchipo/AGDEV/skills-unified/` (100% Read-Only on `~/HoneyDev/`)
- **Can run in parallel with 3–6 subagents right now, zero risk to `~/HoneyDev/`!**
- Draft all **6 unified `SKILL.md` files** + `GLOSSARY.md` + `CLAUDE_ADDENDUM.md` + `MCP_INSTRUCTIONS_PATCH.md` + `SYNC_INSTALL.sh` strictly inside `/home/kingchipo/AGDEV/skills-unified/`.
- Reconcile every single bidirectional drift item (`_saved_in_claude/` Comb/Cell `honey-extract` + `hny carry`/`digest` `honey-lang-2` + `skills-revised/` Dec 18 `flow/` `honey-intelligence-model` + `agent-checklist` + `AGDEV/honeyspeak` `v1.0.2`).
- Run automated validation checks inside `/home/kingchipo/AGDEV/skills-unified/`:
  - **Terminology linter (pure bash/awk, zero Python):** Verifies 0 retired terms (`Honey Lang 2` in prose, `Honey Speak` two words, `to_delete` without underscore, hardcoded `0.87`/`2b35c31` pins, `"tone"`, dropped `new` standing, or `-- choice step:` mismatch).
  - **Gate compatibility simulator:** Verifies `CLAIMS.tsv` P5 regexes still match `honey-lang-2/SKILL.md`, P4 HE-id citations remain intact in `honey-intelligence-model/SKILL.md`, and frontmatter YAML parses cleanly across all 6 skills.

### Phase 2 — Founder Review & Authorized Cutover to `~/HoneyDev/` (Only When You Say "Apply")
1. Back up current `~/HoneyDev/skills-revised/` to `~/HoneyDev/skills-revised/_before_unified_2026-12-20/` (nothing deleted!).
2. Install the 6 unified skills into `~/HoneyDev/skills-revised/` (plus minimal compatibility pointer or lockstep update to `honeymcp/server.py:L41` if `honey-light-engine/` is folded into `honey-lang-2/`).
3. Update `~/HoneyDev/CLAUDE.md` (with the 6-row routing table & reconciled Dec 17 commit rule) and `~/HoneyDev/honeymcp/server.py` instructions (adding `honey_graph`, `honey_drift`, and agent `mem`).
4. Run `honey_audit {"what": "gate"}` (verifying P4, P5, P6 pass with 0 new walls!) and `honeymcp` tests (`test_post.sh` / `test_server.py`).
5. Sync the 6 unified skills cleanly into `~/.claude/skills/` (or `~/.gemini/antigravity-cli/skills/` if desired) so **every** agent session automatically discovers the exact same 6 skills with zero drift!
