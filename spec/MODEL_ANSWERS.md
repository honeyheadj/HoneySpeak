# Direct Answers from the Honey Model & HoneySpeak (`HoneyMind`)

Date: 2026-12-20
Method: Queried the Honey Model read-only via `honey` MCP (`honey_result`, `honey_define`, `honey_book`, `honey_object`) and queried HoneyMind / HoneySpeak directly via `honey_ask` (zero writes to `/home/kingchipo/HoneyDev/`).
Marks: **record** (cited `HE-*` id at exact registry status or doc line), **ran** (live `honey_ask` / `honey_object` output), **my inference** (application to HoneySpeak's four open questions from `spec/HONEYSPEAK_SPEC.md` §7).

---

## Summary Table

| Question | Verdict from the Model & HoneySpeak | Grounding (`HE-*` / live run) |
|---|---|---|
| **Q1. Unify Stack A & Stack B (two scripts)?** | **Decided by the model: YES.** | `HE-1` / `HE-HGA-04` (**proved**), `HE-SCT-03` (**proved**), `HE-AUD-01` (**definition**), `HE-RTR-01` (**definition**); `honey_ask` already reads both scripts identically |
| **Q2. IAST digraph collisions (12/2,500 pairs)?** | **Silent corruption forbidden by model; exact orthography stays a founder Choice.** | `HE-RTR-01` (*"nothing read is lost"*), `HE-AUD-01` (differing scripts must wall), `HE-CHO-06` (author's Choice vs derivation) |
| **Q3. Syncretism (`वने`, `वनम्`) & Choices in `scene`/`tour`?** | **Decided by the model: allow neuter `kartṛ`; emit `a choice` (with count & decider) wherever completions divide.** | `HE-OPN-02` (**proved**), `HE-RTR-01` (**definition**), `HE-RQA-01` (**definition**), `LANGUAGE.md:14`; `honey_ask` already parses `vanam tiṣṭhati` (`kartṛ`) and `rāmaḥ vane carati` / `vane gacchāmi` (`adhikaraṇa`) |
| **Q4. Silence wording (`whatis`) & fused-vowel `undo`?** | **Decided by the model & live HoneyMind: state the reason on silence; bring `JOIN1` fused-vowel splitting to `undo`.** | `LANGUAGE.md:18` (`silent`), `honey_object` (all `silent` replies state reasons), `HE-RTR-01`; `honey_ask` already splits fused `tasyāśvo` (`6.1.101`) |

---

## Q1 — Stack Unification (`sounds.hny` vs `rupa.hny`, Devanagari-Only Stack B)

- **Model record:**
  - `HE-1` / `HE-HGA-04` (**proved**): *"Changing the script changes the presentation, not the set."* / *"the ornament is local; the mathematics is the invariant."*
  - `HE-SCT-03` (**proved**): *"Changing glyphs does not change the integer or residue."*
  - `HE-AUD-01` (**definition**): *"Every fact is read from every script that states it, a script being a presentation of the same structure (HE-1, HE-HGA-04). Two scripts agreeing: confirmed. Two differing: a wall naming both places (HE-RJW-01). One script: unaudited, and said so."*
  - `HE-RTR-01` (**definition**, law 8): *"another script gives the same decided parts."*
- **HoneySpeak live (`honey_ask`, ran):**
  - `honey_ask("रामः ग्रामम् गच्छति")` → `I understand: Rama goes to the village.` (`grammar|told`, 1.8 s)
  - `honey_ask("rāmaḥ vane carati")` → `I understand: Rama walks in the forest.` (`grammar|told`, 2.0 s)
- **Model's answer (my inference):** **Not a founder Choice — already decided by `HE-1` (proved) and `HE-AUD-01` / `HE-RTR-01` (definitions).** Keeping `speak.hny`, `scene.hny`, and `tour.hny` Devanagari-only leaves every Stack B reading *unaudited* under `HE-AUD-01`, and `rupa.hny`'s silent `fromiast("z") == fromiast("a")` violates `HE-RTR-01` (*"nothing read is lost"*). Stack A and Stack B must share one sound-grid codec.

---

## Q2 — IAST Digraph Collisions (12 / 2,500 Sound Pairs: `a+i`, `a+u`, 10 `stop+h`)

- **Model record:**
  - `HE-RTR-01` (**definition**): *"another script gives the same decided parts"* and *"nothing read is lost."*
  - `HE-AUD-01` (**definition**): *"Two differing: a wall naming both places (HE-RJW-01)."*
  - `honey_book` (`[docs/41]`): `onemessage` enforces sound-for-sound, in-order identity across Devanagari and IAST.
  - `HE-CHO-06` (**proved** contrast / **hypothesis** rule): distinguishes derived laws from explicit author/founder Choices.
- **Model's answer (my inference):**
  1. **Decided by `HE-RTR-01` & `HE-AUD-01`:** Silently collapsing `"क्ह"` → `"kha"` → `"ख"` is **prohibited** — two scripts that read to different sounds must **wall**, never silently mutate.
  2. **True remaining Founder Choice (the model is silent here):** Whether to **(a)** add an explicit IAST separator (e.g., `k·h`, `a·i`, `a·u`) so all 2,500 sound pairs round-trip bijectively, or **(b)** define HoneySpeak's legal input domain as valid Sanskrit padapāṭha and emit `a wall` on raw colliding pairs.

---

## Q3 — Syncretism (`वने`, `वनम्`) & Choice Reporting in `scene` / `tour`

- **Model record:**
  - `HE-OPN-02` (**proved**): *"gives each held place the value all completions share there."*
  - `HE-RTR-01` (**definition**): *"a place is decided where every completion agrees, **a choice with its count where they divide** ... **a choice is counted and its decider decides**."*
  - `HE-RQA-01` (**definition**): *"It is **a choice of** the values the families give, when they all decide it but do not agree."*
  - `LANGUAGE.md:14` (`honey_define "a choice"`): *"a choice: more than one completion is left; the answer says exactly how many, and the one further premise that would decide it."*
- **HoneySpeak live (`honey_ask`, ran):**
  - `honey_ask("vanam tiṣṭhati")` → `I understand: The forest stands. Word by word: vanam forest (who acts); tiṣṭhati stand (now, he or it).` (`grammar|told`, 1.9 s)
  - `honey_ask("rāmaḥ vane carati")` → `I understand: Rama walks in the forest. Word by word: rāmaḥ Rama (who acts); vane forest (where); carati walk (now, he or it).` (`grammar|told`, 2.0 s)
  - `honey_ask("vane gacchāmi")` → `I understand: I go in the forest. Word by word: vane forest (where); gacchāmi go (now, I).` (`grammar|told`, 1.9 s)
  - `honey_ask("vanam phalam gacchati")` → `I understand: The forest goes to the fruit.` (`grammar|told`, 2.1 s — **new live finding:** HoneyMind itself collapsed the genuinely symmetric double-neuter sentence to positional order without emitting `a choice`, unlike `sounds.hny` `parse3("वनं", "फलं", "गच्छति")` which preserved both readings!)
  - Volume `honey_speak 7:1` (quoted by HoneyMind): *"In Honey Speak the grammatical person decides who moves. Every sentence has one reading…"*
- **Model's answer (my inference):** **Decided by `HE-OPN-02` (proved) and `HE-RTR-01` (definition).**
  1. Neuter `kartṛ` (`vanam tiṣṭhati`) is already valid in both `parse3` and HoneyMind — `scene.hny`'s prohibition is a **grammar fault**, not a Choice.
  2. When completions genuinely divide (such as `वने` before transitivity/agreement fixes it, or `"vanam phalam gacchati"`), the model forbids silently picking the first table hit (`fd == 0`): the engine MUST report **`a choice`** with its count and the deciding premise, UNLESS an explicit disambiguation premise (e.g., verb transitivity, `1.4.21–22`, or an explicitly named `HE-CHO-06` word-order rule) is supplied and stated.

---

## Q4 — Silence Wording (`whatis`) & Fused-Vowel `undo`

- **Model record:**
  - `LANGUAGE.md:18` (`honey_define "silent"`): *"silent: the engine holds nothing here, and the language says so."*
  - `honeyextract/07_GLOSSARY.md:17`: *"silent: nothing known / the engine holds nothing here; say so, do not fill."*
  - `honey_object` (`find "silent"`, ran): every single `silent` answer states both the standing and the exact reason why the model holds nothing there.
  - `HE-RTR-01` (**definition**): *"silent where nothing speaks"* and *"nothing read is lost."*
- **HoneySpeak live (`honey_ask`, ran):**
  - Out-of-lexicon `honey_ask("kṭpaḥ grāmaṃ gacchati")` → *"I have not worked out an answer to that... They are what my books say, not an answer I have worked out."* (explicit silence with reason, never bare `""`).
  - Fused vowel sandhi `honey_ask("tasyāśvo nagaraṃ gacchati")` → *"I understand: His horse goes to the city. ... How I parted it: tasya + aśvaḥ: two like vowels become one long one (6.1.101); aśvaḥ + nagaram: aḥ before a voiced sound is o (6.1.114)."* (2.0 s).
  - Avagraha sandhi `honey_ask("rāmo'śvaṃ gacchati")` → *"How I parted it: rāmaḥ + aśvam: aḥ before a is o, and the a is taken in (6.1.113); aśvam + gacchati: m before a consonant is ṃ (8.3.23)."* (2.0 s).
- **Model's answer (my inference):** **Both parts are decided by the model & live HoneyMind.**
  1. `whatis` (user-facing) must explicitly say it is silent and why (`"not in lexicon"`, matching `LANGUAGE.md:18`, `honey_object`, and `scword`), keeping bare `""` only for internal machine helpers if needed.
  2. Single-token fused vowel sandhi decompilation (`6.1.101`, `6.1.87`, `6.1.88`, `6.1.77`) already exists in HoneyMind (`JOIN1`) and belongs in `post/sounds.hny` alongside `undo(a, b)` so *"nothing read is lost"* (`HE-RTR-01`).

---

## Single Remaining Genuine Founder Choice (Where the Model Is Silent)
Out of the four original questions, **three are already settled by the Honey Model and live HoneyMind**, leaving **one narrow founder Choice**:
- **Q2b (IAST orthography for the 12/2,500 colliding sound pairs):** Whether to define an explicit IAST separator (e.g. `a·i`, `a·u`, `k·h`) for full 2,500-pair bijectivity, or scope HoneySpeak's legal words to valid Sanskrit padapāṭha and wall on colliding raw pairs. *(Plus, under Q3, if you want HoneyMind's `"vanam phalam gacchati"` to pick subject-before-object rather than emit a 2-way Choice, that positional rule must be named explicitly as a supplied Choice per `HE-CHO-06`.)*
