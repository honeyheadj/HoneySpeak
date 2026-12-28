# Honey Ecosystem — One-Terminology Canonical Glossary

**Single source of truth for terminology across all 8 HoneySpeak-native skills, `/home/kingchipo/GEMINI.md`, `CLAUDE.md`, `honeyspeakc` MCP, and `honey` MCP.**
Every skill adopts these exact words verbatim and never hardcodes rotting version/commit numbers (always query `honey_versions {}`, `hny version`, `honeyspeak.sh doctor`, or `honeyspeakc.sh version`).

---

## 1. Canonical Stack & Project Names

| Concept | Canonical Name | Retired Variants (DO NOT USE in prose) |
|---|---|---|
| Primary workspace & Sanskrit programming language (`~/AGDEV/honeyspeak/`) | **HoneySpeak** *(1 word; primary default across workspace; `v2.0.0`, 46 unified libraries incl. Library #46 `native_compiler.hny`, full 16/16 bare-metal native CLI ELFs + auto-tree-shaken CLI + native compiler bridge; note `padapāṭha` mode in `post/`)* | `Honey Speak` (2 words), `"the/our agent language"`, unnamed |
| Self-hosted pure-HoneySpeak compiler (`~/AGDEV/honeyspeakc/`) | **HoneySpeakC** (`मधुवाक्संकलकः` / `madhuvāksaṃkalakaḥ`; 15 pure `.hny` layers `C1`–`C15`; general AST parser + bare-metal x86-64 ELF-64 compiler, tree-shaking, `after T` jump lowering, `C13` 32-family bilingual witness compiler, direct SPIR-V 1.3 / x86-64 AVX2 / RISC-V RVV / Verilog silicon emission; zero Rust/C/Python/JS) | Rust/LLVM/Cranelift HoneySpeak compiler |
| Active Zero-Trust swarm intelligence (`~/AGDEV/HoneySwarm/`) | **HoneySwarm** (`मधुसमूहः` / `madhusamūhaḥ`; pure-HoneySpeak Zero-Trust Twelve-Order GPU+CPU+C12/C13-Silicon proof/refutation swarm, Laws ZT-1..ZT-4) | — |
| Host runtime language & binary | **Honey V1 (`hny`)** *(thin host runtime & Law L1 referee beneath HoneySpeak/HoneySpeakC; folder path only: `Honey Lang2/`)* | `Honey Lang 2`, `Honey Lang`, `Honey 1.0` |
| Higher-level closure language (legacy / game repos only) | **Honey Extract (`hx`)** | — |
| Legacy intelligence system (`HoneySound/intelligence_model/`, `AGDEV/honeymind/`) | **HoneyMind** *(composed of **Growth Line** = judge half, **Flow Half** = Law-L1 `flow/` learning; distinct from Honey V1's `flow on` corpus directive)* | `"the intelligence model"` as standalone proper noun, `"self half"` |
| Mathematical record (`Honey-Model/`) | **Honey Model** *(check live version via `honey_versions {}`)* | hardcoded `0.87`/`0.88` headers |
| Dependency graph (`honeygraph/`) | **HoneyGraph** (`honey_graph`) | — |
| Local native compiler MCP server (`~/AGDEV/honeyspeakc/mcp_server.sh`) | **HoneySpeakC MCP (`honeyspeakc`)** *(100% pure HoneySpeak + Bash + `jq`, 13 tools incl. `hsc_compile` & `hsc_graphify`, 0 Python/Rust/Node)* | — |
| Local lookup/post MCP server (`honeymcp/`) | **Honey MCP (`honey`)** | — |
| Local code AST & call-graph MCP server (`honeyspeakc/graphify-out/graph.json`) | **Graphify MCP (`graphify-local`)** *(rebuilt via zero-Python `honeyspeakc/build_graphify.sh`)* | — |
| Cross-session knowledge graph MCP server | **Memory MCP (`memory`)** | — |
| Quarantine directory (nothing deleted) | **`_to_delete/`** | `to_delete/` |

### Canonical HoneySpeakC Sanskrit Vocabulary (`Deva == IAST`, Verified `17/17` via `nsa_sounds`)
`मधुवाक्संकलकः`/`madhuvāksaṃkalakaḥ` (HoneySpeakC) · `संकलकः`/`saṃkalakaḥ` (compiler) · `वृक्षशोधनम्`/`vṛkṣaśodhanam` (tree-shaking) · `लङ्घनम्`/`laṅghanam` (jump lowering) · `कणकूटः`/`kaṇakūṭaḥ` (SPIR-V GPU binary) · `शिलायन्त्रम्`/`śilāyantram` (silicon ELF-64 machine code) · `परिपथजालम्`/`paripathajālam` (Verilog systolic netlist) · `पदविभागः`/`padavibhāgaḥ` (C7 parser & linearity) · `घटिकाचक्रम्`/`ghaṭikācakram` (C8 3-prime CRT) · `षट्कोणम्`/`ṣaṭkoṇam` (C9 2D hex/PCA31/wheels) · `प्रमाणपत्रम्`/`pramāṇapatram` (C10 epistemic silicon ABI) · `एकीकरणम्`/`ekīkaraṇam` (C10 3-layer unifier) · `क्षेत्रगणितम्`/`kṣetragaṇitam` (C11 physics/cyclotomic) · `शिलावेगः`/`śilāvegaḥ` (C12 silicon scouts) · `साक्ष्यसंकलकः`/`sākṣyasaṃkalakaḥ` (C13 witness compiler) · `वाक्यविन्यासः`/`vākyavinyāsaḥ` (C14 AST parser) · `यन्त्रसंकलकः`/`yantrasaṃkalakaḥ` (C15 general native x86-64 ELF compiler).

### Canonical HoneySpeak Native-Program Keywords (`Deva == IAST`, Verified `10/10` in Library `#46` `native_compiler.hny`)
`कार्यम्`/`kāryam` (`fn`) · `पृच्छ`/`pṛccha` (`ask`) · `यदि`/`yadi` (`if`) · `अन्यथा`/`anyathā` (`else`) · `लङ्घनम्`/`laṅghanam` (`jump`) · `धारणम्`/`dhāraṇam` (`holding`) · `संकलय`/`saṃkalaya` (`compile`) · `शिला`/`śilā` (`silicon`) · `कणकूटः`/`kaṇakūṭaḥ` (`spirv`) · `परिपथजालम्`/`paripathajālam` (`verilog`).

---

## 2. Strict Epistemic Layers (Never Mix Across Layers)

1. **Honey V1 Native Answer Standings (exact 6, `LANGUAGE.md` §1):**
   - `decided` — every completion of the premises agrees (judge only).
   - `a choice` — more than one completion remains; engine counts options and names the deciding premise.
   - `a wall` — premises cannot all hold; engine names the conflicting lines.
   - `learned` — counted from read data (`flow on` / witnesses); **never promoted to `decided`**.
   - `new` — nothing read speaks for it.
   - `silent` — engine holds nothing here and says so.
2. **HoneyMind-Only Speech Standing (+1, never native `hny`):**
   - `told` — stated by a speaker's word alone (lives only in HoneyMind's `told` part; never `decided`).
3. **Honey Model Registry Result Statuses (`registry.json` / `HONEY_MODEL.md`):**
   - `proved`, `numerical`, `hypothesis`, `open`, `source`, `definition` — always cite verbatim from `honey_result`; never promote.
4. **Operational Verdicts (distinct from engine standings):**
   - **Auditor (`HE-AUD-01`):** `confirmed`, `a wall` (naming both scripts), `unaudited`.
   - **Honey Extract / HoneySpeak `expect`:** `held` (`सिद्धम्`), `broken` (`भग्नम्`).
   - **Program Gate (`honeyspeak_gate.sh` / `hsc_gate.sh` / `CANON/gate.py`):** `ADMITTED` / `REFUSED` (or pass/wall count).

---

## 3. Disambiguated Overloaded Terms

- **`a choice` vs `Design Choice` vs `choice step`:**
  - `a choice` (lowercase, with article) = **only** the Honey V1 engine standing.
  - `Design Choice` = human/founder modelling choice not forced by the Honey Model (`HE-MNY-01`, explicit `·` separator, patch size).
  - `choice step` = non-linear runtime branch (comparison, threshold, gate) that cannot be jumped.
- **`sound` (4 explicit qualifiers; retire undefined `"tone"`):**
  - **Soundness** (`sound modulus`, `sound family`, `soundness test`) — registry algebra (`HE-TBK-03`, `HE-SND-04`).
  - **Engine sound** (`sound(n)`, `pitch(n)`) — Honey V1 acoustic/gas readings (`HE-ACU-02`, `HE-CHD-02`).
  - **`hx` audio clip (`hx sound`)** — `hx` `.wav` generator (`HX_REFERENCE.md`).
  - **Varṇa / Sanskrit sound** — the 50-element Pāṇinian *varṇamālā* (`0..49`, bytes `48..97`; distinct from the 54 counted post characters in `post/sounds.hny`). Replace `"tone"` with `pitch` or `PCM waveform`.
- **`jump` vs `step` vs `Step` vs `walk` vs checklist `item`:**
  - **Model `Step`** (capitalized, `HE-TBK-01`) = unit move to a neighbouring place on a block.
  - **Execution `jump`** (`METHOD.md`) = $O(\log T)$ linear `after T`.
  - **Execution `step`** (`METHOD.md`) = tick-by-tick `until` or non-jumping `after T`; permitted **only** for a real `choice step` or documented `no jump`, annotated inline with ONE canonical comment tag: `-- choice <RULE>: <why>` or `-- no jump <RULE>: <why>`.
  - **Execution `walk`** (`METHOD.md`) = sequential `until` loop (`UNTIL ... stepped`).
  - **Checklist `item`** = use `"item"` (never `"step"`) inside `agent-checklist` (`सूची`).

---

## 4. Reporting & Verification Discipline

- **Claim provenance tags:** **record** (file/HE-id cited), **ran** (exact command & output observed), **my inference** (explicitly labelled).
- **Session Checklist (`सूची` / `agent-checklist`):** Per-session accountability (post read, job taken, own files committed, post updated).
- **Round Prediction (`.pred.md` + `.sha256` / `ROUND_SHEET.md`):** Per-experiment scientific falsification written & hashed *before* running, with a second script and a planted fault.
- **Single Source for Workspace & 4-MCP Routing:** `/home/kingchipo/GEMINI.md` owns workspace boundaries, zero-Rust/C/Python entanglement, jump discipline, commit policy, and the 8-Skill Routing Table; **`honeyspeakc` MCP** (13 tools) owns self-hosted compilation, tree-shaking, witness compilation, stepping audits, silicon emission, and Graphify rebuild; **`honey` MCP** (`mcp/honey/instructions.md`) owns Honey Model registry, canon gate, HoneyGraph, and `honey_post`; **`graphify-local` MCP** owns AST/call-graph navigation; **`memory` MCP** owns persistent cross-session knowledge.
