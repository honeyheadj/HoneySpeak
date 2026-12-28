---
name: honeyspeak
description: Primary programming and agent-communication language across the Honey workspace. Natural-language Sanskrit in HoneySpeak v2.2.0 (Devanagari or IAST, 12 layers, 46 unified libraries incl. native_compiler.hny with 14/14 bilingual builtin parity, C16 auto-desugaring of स्थापय/let, उपयोगः/use & multi-line defs with bilingual file:line:col diagnostics) with full 18/18 pre-compiled bare-metal x86-64 native CLI execution (`build-native`, ALL 18 core commands incl. `crt`/`mover`/`wav`/`world-wav`/`shape`/`world`/`cam`/`film`, cached `ask --native` & 46-lib tree-shaken `run --native`, `desugar`/`diag`/`silicon-ast`/`check`, `HS_NATIVE=auto|1|0`, ~23x aggregate / up to 161x speedup, 100% SHA-256 parity) and integrated HoneySpeakC v1.4.0 19-layer / 10-ELF native compiling (auto tree-shaking, O(log T) jumps, general-AST SPIR-V/AVX2/Verilog silicon emission, bare-metal --orders 12 epistemic verification, zero Rust/C/Python/JS).
---

# HoneySpeak v2.2.0 — Primary Workspace Programming Skill

*Terminology follows `GLOSSARY.md`; self-hosted compilation & silicon emission follow the **`honeyspeakc`** skill (`/home/kingchipo/AGDEV/honeyspeakc/`); swarm intelligence follows **`honeyswarm`** (`/home/kingchipo/AGDEV/HoneySwarm/`); live versions & MCP routing follow `honey_versions {}` and `mcp/honey/instructions.md`.*

**HoneySpeak is the primary language across the entire workspace**, compiled natively by **HoneySpeakC (`मधुवाक्संकलकः`, `/home/kingchipo/AGDEV/honeyspeakc/`)** and hosted on stock Honey V1 (`~/bin/hny`). Everything going forward is natively aligned in HoneySpeak + HoneySpeakC — **ZERO Rust, ZERO C, ZERO LLVM/Cranelift, ZERO Python, ZERO JS**, and **JUMPS & HOLDINGS ONLY (`Nothing stepped.`)**.

- **Unified HoneySpeak v2.2.0 (`/home/kingchipo/AGDEV/honeyspeak/`):** full sandhi + *padapāṭha* across all **46 unified libraries (12 layers + Library `#46` `native_compiler.hny` with `nk_compile_manifest_v22` & 14/14 bilingual builtin parity, single `libs.list` manifest)**, **C16 bilingual Sanskrit desugaring & diagnostics (`स्थापय`/`let`, `उपयोगः`/`use`, multi-line definitions, nested `यदि...तर्हि...अन्यथा`, `Deva == IAST` canonical lowering, bilingual `file:line:col` `E001–E007`/`W008–W009` caret diagnostics wired automatically into `honeyspeak_gate.sh` & `honeyspeak.sh`)**, **full 18/18 pre-compiled bare-metal Linux x86-64 native CLI execution (`./honeyspeak.sh build-native [--verify]`, ALL 18 ELFs: `out/hs_{sandhi,meter,word,parse,export,esfr,stem,mat,next,pour_wav,wav,world_wav,shape,world,cam,film,crt,mover}.elf`, `HS_NATIVE=auto|1|0`, `~23×` aggregate / up to `161×` speedup, cryptographic `.src_stamp` freshness check, 100% byte-for-byte SHA-256 parity with `HS_NATIVE=0`)**, **cached `ask --native` & full 46-lib tree-shaken `run --native` + REPL `:native on/off` / `:crt` / `:mover`**, auto-tree-shaken general CLI execution (`HS_FAST=1`), native compiler bridge commands (`desugar`, `diag`, `silicon-ast`, `check`, `shake`, `compile`, `build-native`, `build`, `audit-stepping`, `doctor`), Law L1 `--stepping`/`--fast` gate, plus portable `~/bin/hny_gpu` production GPU rendering/video/live playback.
- **Self-Hosted HoneySpeak Compiler (`honeyspeakc`, `/home/kingchipo/AGDEV/honeyspeakc/`):** Use **`honeyspeakc`** (or the native 13-tool `honeyspeakc` MCP server) for **tree-shaking multi-MiB `.hny` bundles (`> 99%` reduction)**, **algebraic `after T` jump lowering ($O(\log T)$, `Nothing stepped.`)**, **32-family bilingual witness compilation (`C13`)**, **direct SPIR-V 1.3 GPU compute binaries**, **direct native x86-64/AVX2 SIMD & RISC-V RVV ELF-64 binaries**, and **1-cycle Verilog-2001 systolic hardware netlists** — never concatenate 3+ MiB of dead code or write slow byte-by-byte `until` loops!
- **Graphify-First Navigation (`graphify-local` MCP):** Before grepping across the 46 HoneySpeak libraries, query **`graphify-local`** (`query_graph`, `get_node`, `get_neighbors`, `shortest_path`, `god_nodes`) over `/home/kingchipo/AGDEV/honeyspeakc/graphify-out/graph.json` (rebuilt via zero-Python `honeyspeakc/build_graphify.sh` or `hsc_graphify` MCP tool).
- **Live MCP post bridge (`honeymcp/post/`):** distinct post dialect requiring *padapāṭha* (words-apart) per `honeymcp/post/RULE.md` and `post/sounds.hny` (54 counted post characters vs 50-element *varṇamālā*).

**Core Law (`HE-1` / `HE-HGA-04`):** *"Many scripts, one mathematics."* Write Sanskrit freely in **Devanagari** or **IAST** — both compile to identical canonical 50-element Pāṇinian *varṇamālā* bytes (`0..49`, encoded as bytes `48..97`). Use explicit middle dot `·` in IAST only when separating adjacent colliding *varṇas* (`a·i`, `a·u`, `k·ha`).

**Core Epistemic Rule (Law L1):** Never trust unverified code. Always run your `.hny` program through `/home/kingchipo/AGDEV/honeyspeak/honeyspeak_gate.sh <file.hny> --orders 12 --stepping --assert-all` (or `--fast` during rapid iteration) or `honeyspeakc`'s `hsc_gate.sh` until `ADMITTED` (`0 walls`, `0 choices`, `0` unlabelled `until()`). Call `honey_shape` first and prefer `after T` jumps and all-places-at-once `holding` planes over sequential `until` loops. Never raise `learned` to `decided`. Never write Python, Rust, C, or JS for Honey computation.

---

## 1. The 8 Honey V1 Syntax Rules (Prevent 95% of First-Try Errors)

1. **No `\` escapes in strings:** Never write `\"` or `\n` inside `"..."`. Concatenate with `text(["line1", text(10), text(34), "quoted", text(34)])` (`10` = newline, `34` = `"`, `92` = `\`).
2. **Always parenthesize `div` / `mod` with `+` / `-`:** `a - b div 2` parses as `(a - b) div 2`! Always write `a - (b div 2)`.
3. **Positional list indexing `L at [idx]`:** Use bracketed `L at [i]` (not `L at i`) whenever `L` might contain 2-element pairs (otherwise `L at k` triggers key-value map lookup!).
4. **No negative unary literals after operators/commas:** Write `0 - 1` instead of `-1` inside lists or expressions (e.g. `[0 - 1, 0]`).
5. **Devanagari inherent `a` vs halanta `्`:** `"क्षेत्र"` ends in vowel `a` (`kṣetra`); for consonant-final `kṣetr`, write `"क्षेत्र्"` with halanta `्`!
6. **8-slot Sanskrit lines `W[0..7]`:** `vkvak`, `vkr`, `scene`, `tour`, `paricaya_vakya` always take an 8-element list padded with `""` (e.g. `["रामः", "वनम्", "गच्छति", "", "", "", "", ""]`). Never drop words past slot 7.
7. **One-line definitions, reserved keywords, list equality & lazy `until` branching:** Every definition is `name(args) = expr` on one line (avoid reserved Honey keywords like `on`, `at`, `after`, `zero` as parameter names; no `if/else` keyword; branch eagerly with `[a, b] at (cond)` or lazily with `until`). Honey V1 `==` compares scalars and texts, **NOT lists** — use `mr_list_eq(a, b)` to compare integer lists. No two definitions may share a top-level name across all 46 libraries (prefix your test symbols with e.g. `my_`).
8. **Pure arithmetic inside `after 1` place rules & text display:** Avoid list indexing inside pixel/plane rules; pass scalars directly. Note: `hny run --values` prints Honey texts as packed BigInts — use `ask bytes(my_text)` with `--bytes` to print raw UTF-8 text.

---

## 2. How to Run, Compile & Gate Your Program

```bash
cd /home/kingchipo/AGDEV/honeyspeak

# Pre-compile bare-metal x86-64 native CLI binaries (ALL 18/18: out/hs_{sandhi,meter,word,parse,export,esfr,stem,mat,next,pour_wav,wav,world_wav,shape,world,cam,film,crt,mover}.elf)
./honeyspeak.sh build-native [--verify]                       # Build all 18 ELFs in ~0.85 s & optionally verify SHA-256 parity vs HS_NATIVE=0
# Transparent native CLI dispatch: HS_NATIVE=auto (default), HS_NATIVE=1 (require/auto-build ELF), HS_NATIVE=0 (pure Honey V1 referee)

# Fast tree-shaken & bare-metal native interactive / one-shot CLI (all 46 libraries auto-shaken via HoneySpeakC)
./honeyspeak.sh ask [--native] '<expr>' [--values] [--orders N]
./honeyspeak.sh run [--native] my_program.hny [--values] [--orders N] [-- args...]   # --native supports standalone + full 46-lib programs!
./honeyspeak.sh crt 3:2 5:3 7:2                               # or घटिकाचक्रम् / ghaṭikācakram / "[[3, 2], [5, 3], [7, 2]]" (120-bit+ CRT via whole())
./honeyspeak.sh mover turn 10 0 45                            # or चक्रगतिः भ्रमणम् / mover meet1d 0 2 5 2 0 10 (96-bit BigInt ratio)
./honeyspeak.sh doctor                                        # Instant health check (46 libs, 0 collisions, native_elfs=18/18, HoneySpeakC, 8 skills)

# Integrated HoneySpeakC v1.4.0 Native Compiling (19 layers, 10 ELFs: desugar, diag, general-AST silicon, bare-metal epistemic verifier)
./honeyspeak.sh desugar prog.hny -o /tmp/canonical.hny
./honeyspeak.sh diag prog.hny
./honeyspeak.sh silicon-ast prog.hny --target avx2|spirv|verilog -o /tmp/out
./honeyspeak.sh check prog.hny --orders 12
./honeyspeak.sh compile prog.hny --target native -o /tmp/prog.elf --verify --run
./honeyspeak.sh run --native prog.hny -- 17 -25
./honeyspeak.sh shake '<expr>' -o /tmp/min.hny --verify
./honeyspeak.sh compile "लङ्घनम् w=64 m=65537 c0=3 cr=5 ticks=1000000000000 seed=7" --target jump -o /tmp/jump.hny
./honeyspeak.sh compile "कणकूटः w=256 m=997 c0=3 cr=5 bias=7" --target spirv -o /tmp/kernel.spv
./honeyspeak.sh compile "प्रमेयम् फर्मा 101 सिद्धम् ।" --target witness --verify
./honeyspeak.sh build elf-x86 --m 1000003 --ticks 1000000000000 --c0 3 --bias 5 --seed 7 -o /tmp/jump.elf
./honeyspeak.sh build self-host
./honeyspeak.sh audit-stepping --strict src/unified/native_compiler.hny

# Natural-language Sanskrit, Sound, Media & World CLI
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
./honeyspeak.sh export wgsl out.wgsl            # or glsl/usda; load .wgsl in viewer/index.html
./honeyspeak.sh esfr out_esfr.wgsl              # 3-pass indirect 4D-ESFR WebGPU WGSL (<= 32 MiB VRAM)

# Law L1 Automated Gate (hny check + hny run + 0 walls + 0 'a choice' + --orders 12 + --stepping + --fast)
./honeyspeak_gate.sh my_program.hny --orders 12 --stepping --assert-all
./honeyspeak_gate.sh my_program.hny --orders 12 --stepping --fast --assert-all   # ~11x faster tree-shaken dev gate
```

**Workflow:** Read a matching template in `examples/01_*.hny`..`examples/23_*.hny` → write your program using Sanskrit natural-language calls (including bilingual `स्थापय`/`let`, `उपयोगः`/`use`, and multi-line definitions auto-desugared by `C16`) → run `./honeyspeak_gate.sh my_program.hny --orders 12 --stepping --assert-all` → if `REFUSED`, read the exact bilingual `file:line:col` diagnostic/wall/stepping message, fix, and re-gate until `ADMITTED`.

---

## 3. Natural-Language Sanskrit Programming Reference (All 12 Layers, 46 Libraries)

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

### Layers 6–12 + Native Compiler Bridge (#11–#46)
| Layer & Library | Sanskrit Terms (Deva / IAST) | Call Signature |
|---|---|---|
| **L6 Quasicrystal Symmetry** (`native_frontier`) | `चतुरस्र` `पञ्चकोण` `षट्कोण` `अष्टकोण` `दशकोण` `द्वादशकोण` | `nf_blk_rank(w)`, `length(nf_blk_rotations(w))`, `nf_blk_index(w)` |
| **L7 Honey Object & Gaṇita Proofs** (`api_object_closure`, `api_ganita_proofs`) | `युग्म` `चतुरस्र` `षट्कोण` · `सम` `षट्` `सप्त` `विषमवर्ग` `वर्गयोग` `वृत्त` `वर्ग` `घन` | `ao_obj(w)`, `ag_ganita_holds_all(w)`, `ag_ganita_count(w)` |
| **L8 Trust, Pratyāśā & 3D CSG/Waves** (`hx_trust_laws`, `hx_movers_exact`, `hx_solids_waves`) | `साक्षी` `विश्वासः` `प्रत्याशा` `विरोधः` · `गोलः` `घनाकृतिः` `स्तम्भः` `तरङ्गः` | `ht_dispatch_scalar(w, a, b, c)`, `ht_expect_deva(a, b)` (`"सिद्धम्"`/`"भग्नम्"`), `hs_render_word_ppm(w, t)` |
| **L9 Geometric RAM, NTT, Curves & Top-K** (`mem_geom_ntt`, `mem_curve_interval`, `mem_rank_plan`) | `कोशः` `कुञ्चिका` `भेदनम्` `परिवर्तनम्` · `वक्रम्` `अन्तरालम्` `छन्दनम्` · `क्रमः` `धारणम्` `आनयनम्` | `mg_dispatch(w, h, n, p, a, b)`, `mc_dispatch(w, args)`, `mr_query_plan(w, txt, n, heat, b, used)`, `mr_sthana_topk(txt, b)` (**returns 5-bit 0/1 mask `[c0..c4]` with `b` ones**, compare with `mr_list_eq`) |
| **L10 PCM WAV, Meter, Clocks, Circuits & Audit** (`snd_pcm_dict`, `lt_engine_clocks`, `pc_light_circuits`, `bp_save_audit`) | `स्वरः` `नादकोशः` `छन्दः` `तरङ्गध्वनिः` · `प्रकाशः` `कालचक्रम्` `अन्तरम्` · `कला` `द्वारम्` `परिपथः` `पारगमनम्` · `द्व्यङ्कः` `शोधनम्` `साक्ष्यत्रयम्` | `sd_query(w, n, r, txt)`, `sd_sanskrit_tone_wav(txt, N, rate)`, `le_dispatch(w, a, b, c)`, `ph_query(w, x, y, clocks, d)`, `bp_query(w, h, pr, f, b, c, m)` |
| **L11 Plane Search, Context Tower, Epistemic Gate, Induction, Fidelity & `samīpe`** (`im_*`) | `अन्वेषणम्` `सङ्कलनम्` `न्यूनतमम्` · `स्तम्भः` `अनुगामी` `प्राधान्यम्` · `द्वारपरीक्षा` `विश्रामः` `निर्णयफलम्` · `अनुक्रमः` `नियमः` `आगामि` · `मापनम्` `भेदः` `क्रमसमता` · `समीपे` `बन्धुत्वम्` `प्रातिपदिकम्` | `ip_dispatch(w, a, b)`, `ic_dispatch(w, a, b, c, d)`, `ie_dispatch(w, gate_args, counts, score_args)`, `ir_query(w, seq)`, `im_query(w, h, wa, wb, l1, r1, l2, r2)`, `in_dispatch(w, a, b, p, t1, t2, name)` |
| **L12 World Engine (#39–#45)** (`world_physics`, `world_pbr`, `world_scene_graph`, `world_camera`, `world_export`, `world_esfr`, `world_audio`) | Motions, Shapes, CSG, Materials, Camera, WGSL/GLSL/USD Export, 4D-ESFR, 8-Mode Audio (`जलनादः`..`समवायः`) | `wp_body_sanskrit`, `pm_sentence_mat`, `sg_prim_sanskrit`, `cm_look`, `we_sentences_world`, `we_compile_world_word`, `ef_compile_world_esfr`, `wa_world_wav` |
| **Native Compiler Bridge (#46)** (`native_compiler.hny`, `nk_` / `NK_`, `0` `until()`) | Keywords (`10/10`): `कार्यम्` `पृच्छ` `यदि` `अन्यथा` `लङ्घनम्` `धारणम्` `संकलय` `शिला` `कणकूटः` `परिपथजालम्` · Targets (`8/8`): `शिला` `कणकूटः` `परिपथजालम्` `लङ्घनम्` `वृक्षशोधनम्` `साक्ष्यसंकलकः` `शिलावेगः` `क्षेत्रगणितम्` · Builtins (`14/14`): `सम्पूर्णम्`/`अनुपातः`/`कुलम्`/`धारणम्`/`अनुदिशम्`/`अत्र`/`शून्यम्`/`उन्नयनम्`/`दैर्घ्यम्`/`भाजकाः`/`चिह्नम्`/`यदि`/`तर्हि`/`अन्यथा` | `nk_kw_id(w)`, `nk_target_id(w)`, `nk_target_cli(id)`, `nk_builtin_id(w)`, `nk_builtin_parity_all`, `nk_clock_fp(t)`, `nk_ir_stencil(...)`, `nk_ir_directive(ir)`, `nk_stmt_emit(stmt)`, `nk_prog_emit4(...)`, `nk_compile_manifest_v21` |

---

## 4. Verified Pattern Bank (`examples/01..23`)

Read any matching example before writing from scratch:
- `examples/01_grammar_vkvak.hny` · `02_panini_sutras.hny` · `03_scene_film_2d.hny` · `04_tour_world_3d.hny`
- `examples/05_native_quasicrystal.hny` · `06_honeyapi_ganita.hny` · `07_hx_pratyasa_csg.hny` · `08_honeymem_ntt_curve_topk.hny`
- `examples/09_honeysound_meter_circuits.hny` · `10_honeymind_search_tower.hny` · `11_honeymind_epistemic_induce.hny` · `12_honeymind_samipe_stem.hny`
- `examples/13_world_physics_pbr.hny` · `14_world_scene_graph.hny` · `15_world_camera.hny` · `16_world_export.hny` · `17_world_esfr.hny`
- `examples/18_vessel_living_rainbow.hny` · `19_realistic_water_pour.hny` · `20_declarative_water_pour.hny` · `21_sanskrit_world_symphony.hny` · `22_alien_world_vista.hny` · `23_bilingual_sanskrit_native.hny`
