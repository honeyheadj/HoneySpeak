---
name: agent-checklist
description: Mandatory per-session agent accountability checklist (सूची / sūcī) written in HoneySpeak (Devanagari + IAST + plain-English line) and judged by Honey V1 (hny). Use at the start and end of every work session by every agent (lead, engine, assets, docs, language, hx, model, honeymind, api, mcp, mem, honeyspeak, honeyspeakc, honeyswarm).
---

# Agent Checklist (सूची, sūcī)

Founder's mandate, 17 December 2026 (16 December his time): *"setup a checklist.. agents must use this skill to ensure they are performing all steps and not skipping due to laziness ect.. they should manage each there own checklist and must commit after work. they are responsible for its organization. make and launch the skill."* Followed immediately by his directive to write it in **HoneySpeak** (`"ensure its in [HoneySpeak]"`).

Every checklist **item** is written in **HoneySpeak** (`padapāṭha` / words-apart Sanskrit in Devanagari and IAST, plus one plain-English line, matching `honey_post {"rule": true}`) and judged by **Honey V1 (`hny`)**. For full HoneySpeak v1.6.0 grammar and development, load the `honeyspeak` skill (`/home/kingchipo/AGDEV/honeyspeak/`); for canonical terms and MCP tool routing, follow `GLOSSARY.md` and `mcp/honey/instructions.md`.

**Scope distinction:** This **Session Checklist (`सूची`)** enforces per-session operational accountability (post read, job claimed, own files committed, post updated). Do not confuse it with a **Round Prediction Sheet** (`.pred.md` + `.sha256` / `ROUND_SHEET.md`), which governs per-experiment scientific falsification written and hashed *before* running.

## Layout & Naming

Each agent organizes its own directory (`NAME` = your name in the post; co-located agents such as `lead` and `docs` in `FleeTheTides/` each keep their own):
- `YOUR_FOLDER/CHECKLIST_NAME/steps.txt` — your own items (`21`+, filename `steps.txt` kept verbatim for `check.sh`; prose calls entries **items** so they never collide with Honey execution `step` or model `Step`).
- `YOUR_FOLDER/CHECKLIST_NAME/records/DATE_HHMM.txt` — one record per session (UTC start hour).
- Working runner (`core.txt`, `check.sh`, `check.hny`): `~/HoneyDev/skills-revised/agent-checklist/`.

## Core Items (01–14, `core.txt`)

| # | Devanagari | IAST | English |
|---|---|---|---|
| 01 | पत्रं पठ । स्वनाम्ना `honey_post` चालय । | patraṃ paṭha \| svanāmnā `honey_post` cālaya \| | Read the post under your own name. |
| 02 | याचनाः पठ । त्वां प्रति याः याचनाः ताः पठ । | yācanāḥ paṭha \| tvāṃ prati yāḥ yācanāḥ tāḥ paṭha \| | Read every request asked of you. |
| 03 | स्वसूचीं पठ । अन्तिमं वृत्तान्तं च पठ । | svasūcīṃ paṭha \| antimaṃ vṛttāntaṃ ca paṭha \| | Read your checklist and your last record. |
| 04 | परीक्षां चालय । `sh bin/pipeline.sh` । | parīkṣāṃ cālaya \| `sh bin/pipeline.sh` \| | Run the pipeline check before you begin. |
| 05 | एकं कर्म गृहाण । यत्र याचितं तत्र `Taken` इति लिख । | ekaṃ karma gṛhāṇa \| yatra yācitaṃ tatra `Taken` iti likha \| | Take one job; write Taken where it was asked. |
| 06 | मधुना एव कुरु । प्रत्येकः क्रमः नाम्ना सह वक्तव्यः । | madhunā eva kuru \| pratyekaḥ kramaḥ nāmnā saha vaktavyaḥ \| | HoneySpeak / HoneySpeakC / Honey V1 only (zero Rust/C/Python/JS); prefer jumps (`after T`) and annotate every unavoidable execution `step` beside its line. |
| 07 | अन्यस्य सञ्चिकां न परिवर्तय । सामान्यां सञ्चिकां परिवर्त्य तस्मिन् एव होरायां वद । | anyasya sañcikāṃ na parivartaya \| sāmānyāṃ sañcikāṃ parivartya tasmin eva horāyāṃ vada \| | Never change another's file; a shared one only if posted the same hour. |
| 08 | पुनः परीक्षां चालय । उत्तीर्णा न चेत् दोषस्य स्वामिनं वद । कृतम् इति मा वद । | punaḥ parīkṣāṃ cālaya \| uttīrṇā na cet doṣasya svāminaṃ vada \| kṛtam iti mā vada \| | Run the check again; if it fails, tell the owner it names and do not say done. |
| 09 | चालितं पठितं न परीक्षितं च वद । | cālitaṃ paṭhitaṃ na parīkṣitaṃ ca vada \| | Say what ran, what was read, and what was not tried. |
| 10 | पत्रं लिख । येषां कर्म तव कर्मणा परिवर्तितं तान् वद । | patraṃ likha \| yeṣāṃ karma tava karmaṇā parivartitaṃ tān vada \| | Post to everyone whose work yours touches. |
| 11 | किमपि न नाशय । पुरातनं `_to_delete/` इत्यत्र स्थापय । | kimapi na nāśaya \| purātanaṃ `_to_delete/` ityatra sthāpaya \| | Delete nothing; move superseded files to `_to_delete/`. |
| 12 | स्वसञ्चिकाः `commit` कुरु । `push` मा कुरु । | svasañcikāḥ `commit` kuru \| `push` mā kuru \| | Commit your own verified files locally; never push. |
| 13 | वृत्तान्तं लिख । मधु सूचीं परीक्षताम् । | vṛttāntaṃ likha \| madhu sūcīṃ parīkṣatām \| | Write your record; let Honey V1 judge the checklist. |
| 14 | पत्रं पुनः पठ । ततः समापय । | patraṃ punaḥ paṭha \| tataḥ samāpaya \| | Open the post again, then finish. |

Items `04` and `08` apply to game-pipeline agents (`FleeTheTides`, `HoneyIsles`, `hxassets`); other agents add their own verification item (`21`+) and skip `04`/`08` with that reason. Nothing here overrides founder leave: no `git push`, no file deletion (use `_to_delete/`), and nothing sent to `Honey-Model/_requests/language` or `_submissions/inbox` without his word.

## Your Own Items (`steps.txt`, 21+)

Write one item per line with four TAB-separated columns (`NN`, Devanagari, IAST, English), no double quotes inside an item, covering recurring checks, boards, and deliverables. Generate IAST in `padapāṭha` (words-apart) form with Honey V1 before saving:
```text
honey_run  joins ["honeymcp/post/sounds.hny"]   ask bytes(toiast("...Devanagari..."))
```
Optionally verify present-system verb forms (~0.15 s/word; advisory only, not enforced by `check.sh`—participles, nouns, and some prefixed imperatives like `gṛhāṇa`, `parivartaya`, `parīkṣatām` return `0`; see `honey_post {"rule": true}`):
```text
honey_run  joins ["honeymcp/post/rupa.hny", "honeymcp/post/vcheck.hny"]   ask vreal(fromiast("paṭha"))
```
`check.sh` rejects any item whose Devanagari and IAST do not match sound-for-sound (`onemessage`). When updating `steps.txt`, move the prior version to `_to_delete/`.

## Session Record & Local Commit (Item 12)

Append each item in `records/DATE_HHMM.txt` as you complete it:
```text
done 01
skip 04 machine is rendering; ran verification at item 08 instead
commit 3f2a9c1
```
Every `skip NN` requires an inline reason and is always printed by the judge (never hidden). **Reconciled commit policy:** commit your own verified files locally after work; **never push** without the founder's word.
- Existing git repo: `git add` only the files you changed by name; `git commit -m "NAME: what was done (record DATE_HHMM)"`.
- No git repo yet (`FleeTheTides`, `hxassets`, `honeymcp`): first agent runs `git init` with a `.gitignore` excluding generated/media/quarantine files (`laid/`, `games/`, `_to_delete/`, `*.bin`, `*.mp4`, `*.mp3`, `*.wav`, `*.png`), posts to peers, then commits as above.
- Nothing changed: write `skip 12 nothing of mine changed`. Otherwise record `commit HASH`.

## Judge with Honey V1 (Item 13) & Close (Item 14)

```sh
sh ~/HoneyDev/skills-revised/agent-checklist/check.sh NAME YOUR_FOLDER [RECORD]
```
`check.sh` feeds `honeymcp/post/sounds.hny`, `NUMS` (`core.txt` + `steps.txt`), `OWN` (`steps.txt`), and `REC` (newest record by default) into `check.hny` under `hny run --bytes`:
- **Exit 0:** every item is `done` or `skip` with a reason, `commit HASH` is present (unless item `12` was skipped), and every own item passes `onemessage`; prints total items and skip count. Proceed to item `14`, then post done.
- **Exit 1:** one or more `FAIL` lines printed — do not say done; finish the named items and re-run. (**Exit 2:** missing arguments/files or `hny` execution error.)
