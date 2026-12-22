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

1. **Primary Default — HoneySpeak v1.6.0 (`/home/kingchipo/AGDEV/honeyspeak/`):** Use **HoneySpeak** first for all new programs, natural-language Sanskrit reasoning (Devanagari or IAST, bit-for-bit identical under `HE-1` / `HE-HGA-04`), math/proofs, 2D/3D graphics, Layer 12 world engine (**45 unified libraries across 12 layers**, single canonical manifest `libs.list`), PCM WAV & general coupled world audio (8 bilingual modes), NTT/curves/Top-K, epistemic learning, and agent communication.
   - **Layer 12 World Engine (`#39–#45`):** `world_physics` ($O(1)$ kinematics, collisions, Q4 coupled stream-to-vessel containment, rigid impact/elastic bounce, harmonic oscillators & Archimedes buoyancy), `world_pbr` (Q8 microfacet PBR & optical materials), `world_scene_graph` (open CSG SDF DAG & fast sphere tracer), `world_camera` (physical cinema camera, 5 projections, ACES filmic, 4-tap DoF & 3-arg `cm_look`/`cm_studio_cam`), `world_export` (typed constructors, Sanskrit sentence-to-world compiler `we_sentences_world`, unified N-node WGSL/GLSL 450/OpenUSD `#usda 1.0` & `we_compile_world_word`), `world_esfr` (4D Temporal-Spatial ESFR `कालस्थैर्यम्` & 1-call-site 3-pass indirect WGSL), and `world_audio` (8-mode unified multimodal Helmholtz + impact/wind/oscillator/samavāya WAV).
   - **Native GPU Production Binary (`hny_gpu`):** `~/bin/hny_gpu` (symlinked by `./install.sh` from `~/HoneyDev/Honey Lang2/honey/target/release/hny_gpu`, invoked via `./honeyspeak.sh render`, `video [--with-pour-audio]`, `validate-esfr`, `play`, plus `studio`, `pour-wav`, and `world-wav`).
   - **Verified Examples (`examples/01..22`):** Including Layer 12 showcases `13_world_physics_pbr.hny`..`17_world_esfr.hny`, `18_vessel_living_rainbow.hny` (32K lunar render), `19_realistic_water_pour.hny` (10s 16K24/4K60 fill-to-overflow), `20_declarative_water_pour.hny` (38-line zero-WGSL world), `21_sanskrit_world_symphony.hny` (natural Sanskrit 5-node multi-backend world + impact WAV), and `22_alien_world_vista.hny` (16K 4× AA alien world vista in `8.0 MiB` VRAM).
   - **Run, Gate & Verify:** Run via `./honeyspeak.sh`, gate via `./honeyspeak_gate.sh <file.hny> [--assert-all] [--measure]` until `ADMITTED` (`--orders 12` clean), and verify the full stack via `./verify_all.sh --quick` (or `--full`), `./fuzz/test_cli.sh`, `./fuzz/test_gate.sh`, and `./skills/verify_skills.sh`. Load the **`honeyspeak`** skill.
2. **Host Runtime / Low-Level Engine — Honey V1 (`hny`, `~/HoneyDev/Honey Lang2/`):** HoneySpeak compiles and runs natively on stock Honey V1 (`~/bin/hny`). Write raw Honey V1 directly **only** when working on the `hny` compiler/spec itself, adding/maintaining low-level unified library primitives, or maintaining existing raw `hny` suites (`Honey Lang2/`, `Honey-Model/`, low-level `honeyapi/`/`LIGHT_ENGINE`/`honey_gfx`). Load the **`honey-lang-2`** skill.
3. **Web / Game Page DSL — Honey Extract (`hx`, `~/HoneyDev/honeyextract/`):** Use `hx` **only** inside `honeyextract/`, `HoneyIsles/`, `hxassets/`, and `FleeTheTides/`. Load the **`honey-extract`** skill.

- **Jump, never step.** Read linear evolution at any tick via `after T`; step only for a real `choice step` or documented `no jump`, tagged inline as `-- choice <RULE>: <why>` or `-- no jump <RULE>: <why>`.
- **Six native Honey V1 standings** (`LANGUAGE.md` §1): `decided`, `a choice`, `a wall`, `learned`, `new`, `silent` (plus HoneyMind-only `told`). Canonical terminology lives in `skills/GLOSSARY.md`.
- **Single source for MCP & knowledge tools:**
  - **`honey` MCP (`mcp/honey/instructions.md`):** Registry/Model/Canon/Graph/Post lookups (`honey_versions`, `honey_define`, `honey_result`, `honey_object`, `honey_plant`, `honey_shape`, `honey_run`, `honey_compare`, `honey_audit`, `honey_drift`, `honey_graph`, `honey_changed`, `honey_save`, `honey_ask`, `honey_post`/`honey_say`/`honey_keep`/`honey_book`).
  - **`graphify-local` MCP (`~/HoneyDev/graphify/all/graph.json`):** Code-level architecture & symbol graph across all Honey repos **including `honeyspeak`** (`~/HoneyDev/graphify/honeyspeak/`). Refresh via `~/HoneyDev/graphify/refresh.sh`.
  - **`memory` MCP (`~/HoneyDev/.honey-memory/memory.jsonl`):** Persistent cross-session workspace memory for HoneySpeak, Honey Model, and project architecture.

---

## 3. Six-Skill Routing Table (Load ONE Skill Per Task; `honeyspeak` Is Default)

| If your task is... | Load this skill |
|---|---|
| **Default / Primary:** Write, run, or verify programs in **HoneySpeak v1.6.0** (natural Sanskrit Deva/IAST across all 12 layers & 45 unified libraries, Layer 12 Sanskrit World Compiler / 4D-ESFR / Coupled Physics & 8-Mode World Audio, media, NTT, HoneyMind primitives) | **`honeyspeak`** |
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
