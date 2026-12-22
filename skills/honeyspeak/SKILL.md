---
name: honeyspeak
description: Primary programming and agent-communication language across the Honey workspace. Natural-language Sanskrit in HoneySpeak v1.6.0 (Devanagari or IAST) across all 12 layers and 45 unified libraries on Honey V1 (`hny`), via `honeyspeak.sh` and Law L1 `honeyspeak_gate.sh`.
---

# HoneySpeak v1.6.0 — Primary Workspace Programming Skill

*Terminology follows `GLOSSARY.md`; live versions & MCP tool routing follow `honey_versions {}`, `mcp/honey/instructions.md`, and `honey_language {"doc": "honeyspeak_api"|"honeyspeak_spec"}`.*

**HoneySpeak is the primary language across the Honey workspace** (hosted natively on stock Honey V1 `~/bin/hny` via `/home/kingchipo/AGDEV/honeyspeak/`). Use this skill by default for all new programs, math/proofs, media, Layer 12 declarative 3D worlds, 4D-ESFR GPU/USD export, coupled physics & multimodal world audio, NTT/curves/Top-K, epistemic learning, and agent communication. Drop to raw `honey-lang-2` only for `hny` engine/spec or low-level primitive maintenance, and `honey-extract` only for `hx` page/game repos.
- **Unified HoneySpeak v1.6.0 (`/home/kingchipo/AGDEV/honeyspeak/`):** full sandhi + *padapāṭha* across all **45 unified libraries (12 layers, single `libs.list` manifest)** on stock Honey V1 (`~/bin/hny`; check `hny version`) plus portable `~/bin/hny_gpu` production GPU rendering/video/validation/live playback.
- **Live MCP post bridge (`honeymcp/post/`):** distinct post dialect requiring *padapāṭha* (words-apart) per `honeymcp/post/RULE.md` and `post/sounds.hny` (54 counted post characters vs 50-element *varṇamālā*).

**Core Law (`HE-1` / `HE-HGA-04`):** *"Many scripts, one mathematics."* Write Sanskrit freely in **Devanagari** or **IAST** — both compile to identical canonical 50-element Pāṇinian *varṇamālā* bytes (`0..49`, encoded as bytes `48..97`). Use explicit middle dot `·` in IAST only when separating adjacent colliding *varṇas* (`a·i`, `a·u`, `k·ha`).

**Core Epistemic Rule (Law L1):** Never trust unverified code. Always run your `.hny` program through `/home/kingchipo/AGDEV/honeyspeak/honeyspeak_gate.sh <file.hny>` and repair until `ADMITTED`. Never raise `learned` to `decided`. Write only inside your own assigned folder (`CLAUDE.md` §4; `Honey Lang2/` and `Honey-Model/` are read-only unless your role owns them). Never write Python.

---

## 1. The 8 Honey V1 Syntax Rules (Prevent 95% of First-Try Errors)

1. **No `\` escapes in strings:** Never write `\"` or `\n` inside `"..."`. Concatenate with `text(["line1", text(10), text(34), "quoted", text(34)])` (`10` = newline, `34` = `"`, `92` = `\`).
2. **Always parenthesize `div` / `mod` with `+` / `-`:** `a - b div 2` parses as `(a - b) div 2`! Always write `a - (b div 2)`.
3. **Positional list indexing `L at [idx]`:** Use bracketed `L at [i]` (not `L at i`) whenever `L` might contain 2-element pairs (otherwise `L at k` triggers key-value map lookup!).
4. **No negative unary literals after operators/commas:** Write `0 - 1` instead of `-1` inside lists or expressions (e.g. `[0 - 1, 0]`).
5. **Devanagari inherent `a` vs halanta `्`:** `"क्षेत्र"` ends in vowel `a` (`kṣetra`); for consonant-final `kṣetr`, write `"क्षेत्र्"` with halanta `्`!
6. **8-slot Sanskrit lines `W[0..7]`:** `vkvak`, `vkr`, `scene`, `tour`, `paricaya_vakya` always take an 8-element list padded with `""` (e.g. `["रामः", "वनम्", "गच्छति", "", "", "", "", ""]`). Never drop words past slot 7.
7. **One-line definitions, list equality & lazy `until` branching:** Every definition is `name(args) = expr` on one line (no `if/else` keyword; branch eagerly with `[a, b] at (cond)` or lazily with `until`). Honey V1 `==` compares scalars and texts, **NOT lists** — use `mr_list_eq(a, b)` to compare integer lists. No two definitions may share a top-level name across all 45 libraries (prefix your test symbols with e.g. `my_`).
8. **Pure arithmetic inside `after 1` place rules & text display:** Avoid list indexing inside pixel/plane rules; pass scalars directly. Note: `hny run --values` prints Honey texts as packed BigInts — use `ask bytes(my_text)` with `--bytes` to print raw UTF-8 text.

---

## 2. How to Run & Gate Your Program

```bash
cd /home/kingchipo/AGDEV/honeyspeak

# Fast interactive / one-shot CLI (all 45 libraries auto-merged)
./honeyspeak.sh ask '<expr>' [--values]
./honeyspeak.sh run my_program.hny [--values]   # inspect exact evaluated values!
./honeyspeak.sh parse "रामः वनम् गच्छति"
./honeyspeak.sh sandhi "इति" "अपि"
./honeyspeak.sh meter "धर्मक्षेत्रे कुरुक्षेत्रे समवेता युयुत्सवः"
./honeyspeak.sh stem "Isaac"
./honeyspeak.sh mat "स्निग्धेन सुवर्णेन गोलः"
./honeyspeak.sh wav "धर्मक्षेत्रे कुरुक्षेत्रे समवेता युयुत्सवः" out.wav
./honeyspeak.sh pour-wav pour.wav               # pure-Honey physics-coupled Helmholtz pouring WAV (Lib #45)
./honeyspeak.sh world-wav "आघातः" hit.wav 1 8000 # 8-mode bilingual Sanskrit world WAV (impact/wind/osc/pour)
./honeyspeak.sh film "सूर्यः पर्वतम् गच्छति" out.ppm --480p
./honeyspeak.sh shape "गोलः" out.ppm 0
./honeyspeak.sh world "गोलः" "सुवर्णेन" out.ppm 0
./honeyspeak.sh cam "चित्रपटः" cam.ppm 0 --dof
./honeyspeak.sh export wgsl out.wgsl            # or glsl/usda; load .wgsl in viewer/index.html (4K/8K/16K)
./honeyspeak.sh esfr out_esfr.wgsl              # 3-pass indirect 4D-ESFR WebGPU WGSL (<= 32 MiB VRAM, 64K acuity)

# Native hny_gpu GPU rendering (up to 32K + 1:1 --crop), 4D-ESFR video + coupled audio, validation & live players
./honeyspeak.sh render examples/20_declarative_water_pour.hny out.png --4k --t 4.0
./honeyspeak.sh render examples/22_alien_world_vista.hny alien_16k.png --16k --aa 4 --crop 9600,2400,1920,1080:macro.png
./honeyspeak.sh video examples/20_declarative_water_pour.hny out.mp4 --1080p --dur 10 --with-pour-audio
./honeyspeak.sh validate-esfr examples/20_declarative_water_pour.hny
./honeyspeak.sh play examples/20_declarative_water_pour.hny        # native X11/Vulkan live player
./honeyspeak.sh studio examples/20_declarative_water_pour.hny      # live WebGPU 4D-ESFR Studio (viewer/index.html)

# Law L1 Automated Gate (hny check + hny run + 0 walls + 0 'a choice' + --orders 12)
# ADMITTED means all asks are decided with 0 walls/'a choice' standings & order-invariant;
# pass --assert-all to require EVERY ask == non-zero (strict), or --assert-pass for *_PASS/*_OK tags!
./honeyspeak_gate.sh my_program.hny
./honeyspeak_gate.sh my_program.hny --orders 4 --assert-all
```

**Workflow:** Read a matching template in `examples/01_*.hny`..`examples/22_*.hny` → write your program using Sanskrit natural-language calls → run `./honeyspeak_gate.sh my_program.hny` → if `REFUSED`, read the exact line/operator/wall message, fix, and re-gate until `ADMITTED`.

---

## 3. Natural-Language Sanskrit Programming Reference (All 12 Layers, 45 Libraries)

Every call below accepts **Devanagari or IAST identically**.

### Layers 1–5: Pāṇinian Grammar, Sūtras, Scenes, Tours & Films
| Capability | Natural-Language Sanskrit Call | Example |
|---|---|---|
| **Declarative word builder** (`vkvak`, all 10 lakāras, `ṇic`/`san`/`yaṅ`, 9 kṛdanta/`kṛtya`, 6 `taddhita`, `samāsa`, `saṃkhyā`, 16 nouns, 8 pronouns) | `vkvak([root, spec1..spec7])` | `vkvak(["गम्", "भ्वादिः", "लट्", "परस्मैपदम्", "प्रथमपुरुषः", "एकवचनम्", "", ""])` |
| **Pāṇinian sūtra compiler** (`6.1.77`, `6.1.87`, `8.2.30`..`8.4.60`) | `vkr([w0..w7])`, `vkcy(R, P)`, `vstep` | `vkr(["इको", "यण्", "अचि", "", "", "", "", ""])` |
| **External sandhi** (compile & decompile) | `todeva(jn(fromany(a), fromany(b), 1))`, `toiast(...)` | `todeva(jn(fromany("इति"), fromany("अपि"), 1))` → `"इत्यपि"` |
| **Reverse word & sentence analysis** | `paricaya_any(w)`, `paricaya_vakya(W)` | `paricaya_any("गच्छति")`, `paricaya_vakya(["रामः", "वनम्", "गच्छति", "", "", "", "", ""])` |
| **2D Kāraka scene & gerund chaining** | `scene(W)`, `scene_check(W)`, `scene_seq(W)` | `scene_seq(["वनम्", "गत्वा", "मुनिः", "ग्रामम्", "आगच्छति", "", "", ""])` |
| **3D Tour world & ray-marched frames** | `tour(W)`, `tour_check(W)`, `tour3d_world(...)` | `tour(["अहम्", "देवालयम्", "पश्यामि", "", "", "", "", ""])` |
| **2D/3D binary PPM & SHA-256** | `nm_film_ppm(st, fr)`, `nf_film_ppm_1080p(st, fr)`, `nm_sha256_hex(raw)` | `film_state([scene(W)], 1, 36)` |

### Layers 6–12: Bilingual Sanskrit Dispatch Across Math, Media, Memory, Sound, Intelligence & World Engine
| Layer & Library | Sanskrit Terms (Deva / IAST) | Call Signature |
|---|---|---|
| **L6 Quasicrystal Symmetry** (`native_frontier`) | `चतुरस्र` `पञ्चकोण` `षट्कोण` `अष्टकोण` `दशकोण` `द्वादशकोण` | `nf_blk_rank(w)`, `length(nf_blk_rotations(w))`, `nf_blk_index(w)` |
| **L7 Honey Object & Gaṇita Proofs** (`api_object_closure`, `api_ganita_proofs`) | `युग्म` `चतुरस्र` `षट्कोण` · `सम` `षट्` `सप्त` `विषमवर्ग` `वर्गयोग` `वृत्त` `वर्ग` `घन` | `ao_obj(w)`, `ag_ganita_holds_all(w)`, `ag_ganita_count(w)` |
| **L8 Trust, Pratyāśā & 3D CSG/Waves** (`hx_trust_laws`, `hx_movers_exact`, `hx_solids_waves`) | `साक्षी` `विश्वासः` `प्रत्याशा` `विरोधः` · `गोलः` `घनाकृतिः` `स्तम्भः` `तरङ्गः` | `ht_dispatch_scalar(w, a, b, c)`, `ht_expect_deva(a, b)` (`"सिद्धम्"`/`"भग्नम्"`), `hs_render_word_ppm(w, t)` |
| **L9 Geometric RAM, NTT, Curves & Top-K** (`mem_geom_ntt`, `mem_curve_interval`, `mem_rank_plan`) | `कोशः` `कुञ्चिका` `भेदनम्` `परिवर्तनम्` · `वक्रम्` `अन्तरालम्` `छन्दनम्` · `क्रमः` `धारणम्` `आनयनम्` | `mg_dispatch(w, h, n, p, a, b)`, `mc_dispatch(w, args)`, `mr_query_plan(w, txt, n, heat, b, used)`, `mr_sthana_topk(txt, b)` (**returns 5-bit 0/1 mask `[c0..c4]` with `b` ones**, compare with `mr_list_eq`) |
| **L10 PCM WAV, Meter, Clocks, Circuits & Audit** (`snd_pcm_dict`, `lt_engine_clocks`, `pc_light_circuits`, `bp_save_audit`) | `स्वरः` `नादकोशः` `छन्दः` `तरङ्गध्वनिः` · `प्रकाशः` `कालचक्रम्` `अन्तरम्` · `कला` `द्वारम्` `परिपथः` `पारगमनम्` · `द्व्यङ्कः` `शोधनम्` `साक्ष्यत्रयम्` | `sd_query(w, n, r, txt)` (for `छन्दः`, `n, r` are unused e.g. `16, 400`, or call `sd_anustubh_ok(txt)` directly), `sd_sanskrit_tone_wav(txt, N, rate)`, `le_dispatch(w, a, b, c)`, `ph_query(w, x, y, clocks, d)`, `bp_query(w, h, pr, f, b, c, m)` |
| **L11 Plane Search, Context Tower, Epistemic Gate, Induction, Fidelity & `samīpe`** (`im_*`) | `अन्वेषणम्` `सङ्कलनम्` `न्यूनतमम्` · `स्तम्भः` `अनुगामी` `प्राधान्यम्` · `द्वारपरीक्षा` `विश्रामः` `निर्णयफलम्` · `अनुक्रमः` `नियमः` `आगामि` · `मापनम्` `भेदः` `क्रमसमता` · `समीपे` `बन्धुत्वम्` `प्रातिपदिकम्` | `ip_dispatch(w, a, b)`, `ic_dispatch(w, a, b, c, d)`, `ie_dispatch(w, gate_args, counts, score_args)`, `ir_query(w, seq)`, `im_query(w, h, wa, wb, l1, r1, l2, r2)`, `in_dispatch(w, a, b, p, t1, t2, name)` & `in_query_num(...)` (pass dummy `0,0,10,"",""` for unused slots, or call `in_mod_dist`/`in_phon_near`/`in_skt_stem` directly) |
| **L12 World Engine (#39–#45): Coupled Physics, PBR, Scene Graph, Cinema Camera, Declarative World Compiler, 4D-ESFR & World Audio** (`world_physics`, `world_pbr`, `world_scene_graph`, `world_camera`, `world_export`, `world_esfr`, `world_audio`) | Motions: `स्थिरम्` `गमनम्` `प्रत्यावर्तनम्` `भ्रमणम्` `तरङ्गप्लवनम्` · Shapes/Declarative: `गोलः` `पेटी` `वलयः` `घनाकृतिः` `रन्ध्रघनः` `स्तम्भः` `कङ्कणम्` `शङ्कुः` `तलम्` `संपुटः` `कलशः` `दण्डः` `धारा` `तरङ्गः` `भित्तिः` · CSG/DAG: `योगः` `छेदः` `अन्तरम्` `सन्धिः` `न्यासः` `आवर्तनम्` `मानम्` `आवृत्तिः` `दर्पणम्` `गतिः` `प्रतिरूपम्` · Materials/Optical: `सुवर्ण`..`मृत्तिका`, `स्वच्छजलम्` `काचः` `काष्ठपीठम्` `सुधाभित्तिः` `इन्द्रधनुष्पात्रम्`, `स्निग्ध` `रूक्ष` `प्रभास्वर` `स्वच्छ` · Camera: `यथादृष्टिः`..`विस्तृतदृष्टिः`, `अग्रे`..`दृष्टिबन्धः`, `विस्तारः`..`विश्वचक्षुः` · Export: `जालचित्रम्` `तेजःसूत्रम्` `विश्वलेखः` · 4D-ESFR: `स्तरावधिः` `अग्रसीमा` `दृष्टिकेन्द्रम्` `कणजालम्` `संकोचः` `कालस्थैर्यम्` · Audio (8 modes): `जलनादः` `पूरणस्वरः` `प्रवाहध्वनिः` `स्थिरमौनम्` `आघातः` `पवननादः` `दोलननादः` `समवायः` | `wp_body_sanskrit`, `ph_stream_hits_vessel`, `ph_bounce_height_q4`, `ph_osc_pos_q4`, `ph_buoyancy_submerge_q4`, `pm_sentence_mat`, `sg_prim_sanskrit`, `cm_look`, `cm_studio_cam`, `we_sphere`..`we_pool`, `we_world_from_list`, `we_sentences_world`, `we_compile_world_word` (WGSL/GLSL/USDA), `ef_compile_world_esfr`, `wa_pour_wav`, `wa_impact_wav`, `wa_world_wav` |

---

## 4. Verified Pattern Bank (`examples/01..22`)

Read any matching example before writing from scratch:
- `examples/01_grammar_vkvak.hny` · `02_panini_sutras.hny` · `03_scene_film_2d.hny` · `04_tour_world_3d.hny`
- `examples/05_native_quasicrystal.hny` · `06_honeyapi_ganita.hny` · `07_hx_pratyasa_csg.hny` · `08_honeymem_ntt_curve_topk.hny`
- `examples/09_honeysound_meter_circuits.hny` · `10_honeymind_search_tower.hny` · `11_honeymind_epistemic_induce.hny` · `12_honeymind_samipe_stem.hny`
- `examples/13_world_physics_pbr.hny` · `14_world_scene_graph.hny` · `15_world_camera.hny` · `16_world_export.hny` · `17_world_esfr.hny`
- `examples/18_vessel_living_rainbow.hny` · `19_realistic_water_pour.hny` · `20_declarative_water_pour.hny` · `21_sanskrit_world_symphony.hny` *(natural-language Sanskrit 5-node world -> WGSL/4D-ESFR/GLSL/OpenUSD + coupled impact WAV)* · `22_alien_world_vista.hny` *(21mm ultra-wide alien world vista -> 16K 4× AA lossless PNG in 8.0 MiB VRAM)*
