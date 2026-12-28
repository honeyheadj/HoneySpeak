# Honey Workspace (`~/HoneyDev` & `~/AGDEV/honeyspeak`)

All work follows the **Honey Model** (`~/HoneyDev/Honey-Model/`), **HoneySpeak** (the **primary language** across the workspace), its host runtime **Honey V1 (`hny`)**, **Honey Extract (`hx`)**, **HoneyMind**, and the founder's game **Flee the Tides** (which comes first when active).

The Honey Model is new mathematics whose words look familiar and mean something else. Look up every load-bearing term with `honey_define` / `honey_result` before reasoning. Check live versions with `honey_versions {}` or `hny version` — never trust a version number written in a note.

---

## 1. How to Speak to the Founder & Report Claims

- **Plain English.** Short, direct, zero Sanskrit jargon to the founder (Sanskrit belongs in HoneySpeak programs, `agent-checklist`, and `honey_say` posts — never in plain-English founder replies unless quoting code).
- **Tag every claim:** **record** (cite file or HE id), **ran** (give command and observed output), or **my inference** (label it). Never promote a status (`numerical` stays `numerical`; `learned` stays `learned`).
- **Test the premise first.** If a premise equates a Honey term with outside math or assumes an unproved link, check the record and say so in your first sentence.
- **Quote the founder's words verbatim with the date.** Never reword them.

---

## 2. Language Hierarchy (HoneySpeak Primary) & Jump Discipline

Everything that computes, reads, checks, or judges is written in the Honey stack — **no Python, C, Rust, or JS** unless the founder explicitly authorizes a fallback. The shell only moves files and invokes `honeyspeak.sh`, `honeyspeak_gate.sh`, `hny`, `hny_gpu`, or `hx`.

1. **Primary Default — HoneySpeak v2.0.0 (`/home/kingchipo/AGDEV/honeyspeak/`) + HoneySpeakC v1.1.0 (`/home/kingchipo/AGDEV/honeyspeakc/`):** Use **HoneySpeak** + **HoneySpeakC** first for all new programs, natural-language Sanskrit reasoning (Devanagari or IAST, bit-for-bit identical under `HE-1` / `HE-HGA-04`), math/proofs, native silicon/GPU/RTL compilation, 2D/3D graphics, and Layer 12 world engine (**46 unified libraries across 12 layers + Library `#46` `native_compiler.hny`**, single canonical manifest `libs.list`, **full 16/16 pre-compiled bare-metal x86-64 native CLI ELFs** via `build-native` + auto-tree-shaken `HS_FAST=1` CLI, 15 pure-`.hny` HoneySpeakC layers `C1`–`C15`, true single-source self-host, 6 sovereign ELFs, 32-family bilingual witness compiler, 20 bare-metal ELFs, 6 SPIR-V 1.3 shaders).
   - **Native Compiler Bridge (`#46` `native_compiler.hny` + CLI):** Bilingual native-program keywords (`कार्यम्`/`पृच्छ`/`यदि`/`अन्यथा`/`लङ्घनम्`/`धारणम्`/`संकलय`/`शिला`/`कणकूटः`/`परिपथजालम्`), 8 bilingual targets, prime-clock fingerprinting (`HE-NLM-02`), canonical C1 IR bridge, plus `./honeyspeak.sh build-native|shake|compile|build|audit-stepping|doctor` and `./honeyspeak_gate.sh --stepping --fast --assert-all`.
   - **Run, Gate & Verify:** Run via `./honeyspeak.sh`, gate via `./honeyspeak_gate.sh <file.hny> --orders 12 --stepping --assert-all` until `ADMITTED`, and verify the full stack via `./verify_all.sh --quick` (or `--full`), `./fuzz/test_cli.sh`, `./fuzz/test_gate.sh`, and `./skills/verify_skills.sh`. Load the **`honeyspeak`** and **`honeyspeakc`** skills.
2. **Host Runtime / Low-Level Engine — Honey V1 (`hny`, `~/HoneyDev/Honey Lang2/`):** HoneySpeak compiles and runs natively on stock Honey V1 (`~/bin/hny`). Write raw Honey V1 directly **only** when working on the `hny` compiler/spec itself, adding/maintaining low-level unified library primitives, or maintaining existing raw `hny` suites (`Honey Lang2/`, `Honey-Model/`, low-level `honeyapi/`/`LIGHT_ENGINE`/`honey_gfx`). Load the **`honey-lang-2`** skill.
3. **Web / Game Page DSL — Honey Extract (`hx`, `~/HoneyDev/honeyextract/`):** Use `hx` **only** inside `honeyextract/`, `HoneyIsles/`, `hxassets/`, and `FleeTheTides/`. Load the **`honey-extract`** skill.

- **Jump, never step.** Read linear evolution at any tick via `after T`; step only for a real `choice step` or documented `no jump`, tagged inline as `-- choice <RULE>: <why>` or `-- no jump <RULE>: <why>`.
- **Six native Honey V1 standings** (`LANGUAGE.md` §1): `decided`, `a choice`, `a wall`, `learned`, `new`, `silent` (plus HoneyMind-only `told`). Canonical terminology lives in `skills/GLOSSARY.md`.
- **Single source for all 4 MCP & knowledge tools:**
  - **`honeyspeakc` MCP (`/home/kingchipo/AGDEV/honeyspeakc/mcp_server.sh`, v1.1.0, 13 tools, 0 Python/Rust/Node):** First-class native compiler (`hsc_compile`, `hsc_dispatch`, `hsc_compile_witness`, `hsc_parse`, `hsc_treeshake`, `hsc_jump`, `hsc_spirv`, `hsc_silicon`, `hsc_netlist`, `hsc_gate`, `hsc_self_host`, `hsc_audit_stepping`, `hsc_graphify`).
  - **`honey` MCP (`mcp/honey/instructions.md`):** Registry/Model/Canon/Graph/Post lookups (`honey_versions`, `honey_define`, `honey_result`, `honey_object`, `honey_plant`, `honey_shape`, `honey_run`, `honey_compare`, `honey_audit`, `honey_drift`, `honey_graph`, `honey_changed`, `honey_save`, `honey_ask`, `honey_post`/`honey_say`/`honey_keep`/`honey_book`).
  - **`graphify-local` MCP (`/home/kingchipo/AGDEV/honeyspeakc/graphify-out/graph.json`):** Unified zero-Python AST & symbol call graph across all 46 HoneySpeak libs + 13 HoneySpeakC layers + HoneySwarm (`19,500+` nodes, `57,800+` edges). Refresh via `/home/kingchipo/AGDEV/honeyspeakc/build_graphify.sh` or `hsc_graphify`.
  - **`memory` MCP (`~/HoneyDev/.honey-memory/memory.jsonl`):** Persistent cross-session workspace memory.

---

## 3. Eight-Skill Routing Table (Load ONE Skill Per Task; `honeyspeak` + `honeyspeakc` Are Primary)

| If your task is... | Load this skill |
|---|---|
| **Primary Default — Self-Hosted Compilation, Tree-Shaking, Jump Lowering, 32-Family Witnesses & Direct Silicon (`SPIR-V`, `x86-64 AVX2`, `RISC-V RVV`, `Verilog`)** | **`honeyspeakc`** |
| **Primary Default — Natural-Language Sanskrit Programming (`v2.0.0`, 46 unified libraries incl. `native_compiler.hny`, 16/16 bare-metal native CLI ELFs & Layer 12 world engine)** | **`honeyspeak`** |
| Active Zero-Trust proof/refutation swarm intelligence (`~/AGDEV/HoneySwarm/`) | **`honeyswarm`** |
| Maintain raw **Honey V1 (`hny`)** engine/spec, low-level primitives, linear-light clocks/crystals, or `honey_gfx` suites | **`honey-lang-2`** |
| Develop or debug **Honey Extract (`hx`)** (13-room Comb/Cell compiler, `.hxc`, `expect`) | **`honey-extract`** |
| Debug, test, or feed **HoneyMind** (`HoneySound/intelligence_model/`: Growth Line + Flow Half) | **`honey-intelligence-model`** |
| Audit facts across scripts (`HE-AUD-01`), run canon gate/whirlpool, or query/rebuild **HoneyGraph** | **`honey-auditor`** |
| Start or close any agent work session (`सूची` accountability checklist) | **`agent-checklist`** |

*(Project-local game skills `flee-the-tides` and `flee-the-tides-docs` live in `~/HoneyDev/FleeTheTides/`.)*

---

## 4. Folders, Agents & Boundaries

| Agent | Folder | Primary Skill(s) |
|---|---|---|
| `honeyspeak` | `/home/kingchipo/AGDEV/honeyspeak/` | **`honeyspeak`** *(workspace primary language)* |
| `lead` | `FleeTheTides/` (the game) | `flee-the-tides`, `agent-checklist` |
| `docs` | `FleeTheTides/DOCS.md`, `requests/` | `flee-the-tides-docs`, `agent-checklist` |
| `engine` | `HoneyIsles/` | `honey-extract`, `honeyspeak` |
| `assets` | `hxassets/` | `honey-extract` |
| `language` | `Honey Lang2/` (read-only unless task is language); inbox `Honey-Model/_requests/language` | `honey-lang-2` |
| `hx` | `honeyextract/` | `honey-extract` |
| `model` | `Honey-Model/` (read-only except `_submissions/inbox`) | `honey-auditor` |
| `honeymind` | `HoneySound/intelligence_model/` | `honey-intelligence-model`, `honeyspeak` |
| `api` | `honeyapi/` | `honeyspeak`, `honey-lang-2` |
| `mcp` | `honeymcp/` (`honey` MCP server, `post/`, `book/`) | `honeyspeak`, `honey-auditor` |
| `mem` | `HoneyMem/` | `honeyspeak`, `honey-lang-2` |

- **Write only in your own folder; read the others.**
- **Commit policy (reconciled with founder's 17 Dec directive in `agent-checklist`):** Commit your own verified files locally after completing your checklist (`agent-checklist`), **never push** without the founder's word.
- **What ALWAYS needs the founder's word:** any `git push`, anything sent to `Honey-Model/_requests/language` or `_submissions/inbox`, deleting files (nothing is deleted — move superseded files to `_to_delete/`), adding a new language word, or deciding another agent's work.
- **Notes on environment:** Read Windows paths (`Documents\X`, `C:\Users\jacks\Documents\X`) as `~/HoneyDev/X`. HoneyGEM and Comb browser binaries are not cloned on this machine; say so rather than guess.
