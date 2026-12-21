# Honey Ecosystem — One-Terminology Canonical Glossary

**Single source of truth for terminology across all 6 unified skills, `CLAUDE.md`, and `honey` MCP.**
Every skill adopts these exact words verbatim and never hardcodes rotting version/commit numbers (always query `honey_versions {}` or `hny version`).

---

## 1. Canonical Stack & Project Names

| Concept | Canonical Name | Retired Variants (DO NOT USE in prose) |
|---|---|---|
| Primary workspace & Sanskrit programming language | **HoneySpeak** *(1 word; primary default across workspace; note `padapāṭha` mode in `post/`)* | `Honey Speak` (2 words), `"the/our agent language"`, unnamed |
| Host runtime language & binary | **Honey V1 (`hny`)** *(host engine beneath HoneySpeak; folder path only: `Honey Lang2/`)* | `Honey Lang 2`, `Honey Lang`, `Honey 1.0` |
| Higher-level closure language | **Honey Extract (`hx`)** | — |
| Intelligence system (`HoneySound/intelligence_model/`) | **HoneyMind** *(composed of **Growth Line** = judge half, **Flow Half** = Law-L1 `flow/` learning; distinct from Honey V1's `flow on` corpus directive)* | `"the intelligence model"` as standalone proper noun, `"self half"` |
| Mathematical record (`Honey-Model/`) | **Honey Model** *(check live version via `honey_versions {}`)* | hardcoded `0.87`/`0.88` headers |
| Dependency graph (`honeygraph/`) | **HoneyGraph** (`honey_graph`) | — |
| Local lookup/post MCP server (`honeymcp/`) | **Honey MCP (`honey`)** | — |
| Quarantine directory (nothing deleted) | **`_to_delete/`** | `to_delete/` |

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
   - **Program Gate (`honeyspeak_gate.sh` / `CANON/gate.py`):** `ADMITTED` / `REFUSED` (or pass/wall count).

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
- **Single Source for MCP Routing:** `mcp/honey/instructions.md` owns tool routing, cheapest-first order, `honey_run` step verdicts, and `honey_post`/`honey_save` rules; `CLAUDE.md` owns workspace boundaries, commit policy, and the 6-Skill Routing Table.
