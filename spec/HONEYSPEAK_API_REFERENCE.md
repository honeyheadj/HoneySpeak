# HoneySpeak — Complete API Reference (v1.0.3)

- **Role:** Primary programming and agent-communication language across the Honey workspace (`CLAUDE.md`)
- **Host Runtime:** Stock **Honey V1 (`hny`)** (`~/bin/hny`; check live build via `hny version`)
- **Unified Stack:** **38** collision-free pure-Honey libraries across **11** layers (`7,704` source lines, `4,607` top-level symbols, `0` duplicate symbols, `0` Python in core & skills)
- **Core Invariant (`HE-1` / `HE-HGA-04`):** *"Many scripts, one mathematics."* Devanagari and IAST compile bit-for-bit identically to canonical 50-element Pāṇinian *varṇamālā* codes (`0..49` stored as bytes `48..97`). Use explicit middle dot `·` (`U+00B7`) in IAST only to separate adjacent colliding *varṇas* (`a·i`, `a·u`, `k·ha`).
- **Source Verification:** Every symbol signature documented below is verified directly against the 38 `.hny` libraries in `src/`.

---

## 1. Interactive CLI & REPL (`honeyspeak.sh`)

`honeyspeak.sh` automatically merges all 38 unified libraries with your query or `.hny` file and runs them on stock `hny`.

### Subcommands

| Command | Description |
|---|---|
| `./honeyspeak.sh` | Open interactive REPL (`honeyspeak>`) |
| `./honeyspeak.sh ask <expr> [--values] [--orders N]` | Evaluate any HoneySpeak expression |
| `./honeyspeak.sh run <file.hny> [--values] [--orders N]` | Run a `.hny` file merged with all 38 libraries |
| `./honeyspeak.sh word <deva\|iast>` | Reverse-analyze a Sanskrit word across all 7 strata (`paricaya_any`) |
| `./honeyspeak.sh parse "<sentence>"` | Parse Sanskrit sentence (`scene_check` + `tour_check`) |
| `./honeyspeak.sh sandhi <w1> <w2>` | External Pāṇinian sandhi in both Devanagari & IAST (`jn`) |
| `./honeyspeak.sh meter "<verse>"` | 16-syllable Anuṣṭubh meter weights, cadence & wall check (`sd_anustubh_*`) |
| `./honeyspeak.sh next <n1> <n2> ...` | 4-form modular sequence induction (`lean` / `even` / `none`, `ir_*`) |
| `./honeyspeak.sh stem <name>` | Foreign-name-to-Sanskrit stemmer (`in_skt_stem`) |
| `./honeyspeak.sh wav "<text>" <out.wav> [N=2000] [Hz=8000]` | Pure-Honey 16-bit PCM RIFF/WAVE `.wav` export (`sd_sanskrit_tone_wav`) |
| `./honeyspeak.sh film "<sent>" <out.ppm> [--480p\|--hd\|--1080p] [frame=36]` | 2D Sanskrit film frame P6 PPM (`nm_film_ppm*` / `nf_film_ppm_1080p`) |
| `./honeyspeak.sh shape <word> <out.ppm> [tick=0]` | 3D CSG solid or $O(1)$ wave P6 PPM (`गोलः`/`golaḥ`/`घनः`/`तरङ्गः`) |
| `./honeyspeak.sh libs` | List all 38 unified libraries in canonical merge order |
| `./honeyspeak.sh help` | Print CLI and REPL help |

### REPL Colon Commands

`:ask <expr>` (or `= <expr>`), `:word <w>`, `:parse <sent>`, `:sandhi <w1> <w2>`, `:meter <verse>`, `:next <n1 n2 ...>`, `:stem <name>`, `:wav <out.wav> <text>`, `:film <out.ppm> <sent>`, `:shape <word> <out.ppm> [tick]`, `:values on|off`, `:libs`, `:help`, `:quit`.

---

## 2. Law L1 Epistemic Gate (`honeyspeak_gate.sh`) & Verifier (`verify_all.sh`)

### Law L1 Gate

```bash
./honeyspeak_gate.sh <candidate.hny> [--orders N] [--pure-lib] [--assert-pass] [--verbose]
```

- **Exit codes:** `0` = `ADMITTED`, `1` = `REFUSED (<reason>)`.
- **Flags:**
  - `--orders N` (default `12`): checks line-order invariance across `N` permutations (`--orders 0` skips).
  - `--pure-lib`: enforces zero top-level side-effect keywords (`ask`, `flow on`, `state`, `crystal`, `number`, `know`, `plant`, `file`) and accepts clean merge + `hny check` without requiring `ask`.
  - `--assert-pass`: refuses if any `*_PASS` or `*_OK` tagged `ask` evaluates to `0`.
  - `--verbose`: prints full `hny run` output before gating.
- **Refusal classes (8):** `missing-file`, `pure-lib-violation`, `symbol-collision`, `merge-error`, `check/syntax`, `no-asks`, `problem` / `wall` / `choice` / `not-all-decided`, `assertion-zero`, `order-drift`.

### Consolidated Verification Runner

```bash
./verify_all.sh --quick   # Zero-Python core+skills audit, 0 collisions, 34 .pred.sha256, R30+R31 masters, --orders 12, WAV SHA-256
./verify_all.sh --full    # Everything in --quick PLUS all 23 unified suites (r9..r31) on all 38 libraries
```

---

## 3. 38-Library Summary Index

| # | Library | Layer | Prefix | Lines | Symbols |
|---:|---|---|---|---:|---:|
| 1 | `src/unified/core.hny` | 1–2: Varṇamālā, Sandhi, Declensions, Samāsa, Taddhita | *(core)* | 335 | 285 |
| 2 | `src/unified/sandhi_tools.hny` | 1–2: Sandhi Decompile (`undo`/`undo1`), Padapāṭha, `parse3` | *(core)* | 134 | 119 |
| 3 | `src/unified/rupa_engine.hny` | 2: 2,229-Root Dhātupāṭha, 10 Classes, 10 Lakāras, Kṛdanta/Kṛtya | *(core)* | 1044 | 689 |
| 4 | `src/vcheck.hny` | 2–3: Verb Form Verification (`vreal`) | `v*` | 80 | 47 |
| 5 | `src/speak.hny` | 3: Bilingual `vkvak` Builder & Pāṇinian Sūtra Compiler (`vkr`) | `vk*` | 220 | 190 |
| 6 | `src/scene.hny` | 4: 2D Kāraka Scene Discourse & Gerund Chaining (`scene_seq`) | `sc*` | 200 | 144 |
| 7 | `src/tour.hny` | 4: 3D Kāraka Tour Discourse & `paricaya_any` / `paricaya_vakya` | `tu*`/`pany*` | 200 | 138 |
| 8 | `src/unified/gfx.hny` | 5a: Pure-Arithmetic Graphics Primitives | `g_` | 53 | 45 |
| 9 | `src/unified/film.hny` | 5b: 480×270 2D Sanskrit Film Renderer | `fl_`/`film_` | 97 | 78 |
| 10 | `src/unified/tour3d.hny` | 5c: 320×180 3D Perspective Ray-Marcher | `t3_`/`tour3d_` | 119 | 75 |
| 11 | `src/unified/native_crystal.hny` | 6a: Native Honey V1 Crystals, Standings & Certificates | `nc_` | 164 | 98 |
| 12 | `src/unified/native_media.hny` | 6b: Binary P6 PPM, HD 640×360 & SHA-256 Digest | `nm_` | 85 | 46 |
| 13 | `src/unified/native_sound_agent.hny` | 6c: Acoustic Sthāna/Chandas & Agent Carry/Digest/Mark | `nsa_` | 163 | 103 |
| 14 | `src/unified/native_frontier.hny` | 6d: Flow/Next Learning, Quasicrystals & 1080p PPM | `nf_` | 107 | 62 |
| 15 | `src/unified/native_physics.hny` | 6e: Icosahedral Waves, Leech Rounding, Fluid & 1080p Clip | `np_` | 88 | 46 |
| 16 | `src/unified/api_object_closure.hny` | 7a: Honey Object & 10 Laws of a Closure (`HE-RTR-01`) | `ao_` | 136 | 85 |
| 17 | `src/unified/api_ganita_proofs.hny` | 7b: Modular Solvers, Universal Gaṇita Proofs & p-adic Math | `ag_` | 191 | 125 |
| 18 | `src/unified/api_algebra_dynamics.hny` | 7c: Cyclotomic Gluing, Holonomy, Harper/Hall & Dynamics | `aa_` | 246 | 149 |
| 19 | `src/unified/api_primes_spectral.hny` | 7d: Zero-Loop Primes, Mirror-Meeting & Sound-Chord Spectra | `ap_` | 148 | 93 |
| 20 | `src/unified/api_panini_discover.hny` | 7e: Varṇamālā 6-Axis Metric, Mora Ledger & 8.2.1 Order | `av_` | 280 | 152 |
| 21 | `src/unified/api_panini_compile.hny` | 7f: 294 Śiva Sūtra Classes & Vowel-Fusion Maximality | `ac_` | 241 | 126 |
| 22 | `src/unified/hx_trust_laws.hny` | 8a: N-1 Witness Trust, Drift, Seal Laws & `प्रत्याशा` (`expect`) | `ht_` | 216 | 105 |
| 23 | `src/unified/hx_movers_exact.hny` | 8b: Exact Rational/Trig, $O(1)$ Movers, Meet & Convergents | `hm_` | 227 | 140 |
| 24 | `src/unified/hx_crystal_memory.hny` | 8c: Multi-Region Crystal Memory, Spare, Walls & Dyadic Tower | `hc_` | 153 | 71 |
| 25 | `src/unified/hx_solids_waves.hny` | 8d: Exact 3D CSG Solids, $O(1)$ Waves & Reference Table | `hs_` | 162 | 89 |
| 26 | `src/unified/mem_geom_ntt.hny` | 9a: Geometric RAM, Turn-Keys, CRT Isolation, Halving NTT | `mg_` | 165 | 95 |
| 27 | `src/unified/mem_curve_interval.hny` | 9b: Digit-Product Interval Curves & `HE-SIL-35` Pruning | `mc_` | 212 | 131 |
| 28 | `src/unified/mem_rank_plan.hny` | 9c: Sort-Free Ring-Product Top-K & Sanskrit Sthāna Ranker | `mr_` | 139 | 60 |
| 29 | `src/unified/snd_pcm_dict.hny` | 10a: Pure-Honey PCM WAV, Sound Dictionary & Anuṣṭubh Meter | `sd_` | 245 | 119 |
| 30 | `src/unified/lt_engine_clocks.hny` | 10b: Linear-Light Jumps, `le_day`, Text Diff & Affine Scan | `le_` | 172 | 95 |
| 31 | `src/unified/pc_light_circuits.hny` | 10c: Multi-Clock Phase Calculator, Tropical & Optical Circuits | `ph_` | 214 | 102 |
| 32 | `src/unified/bp_save_audit.hny` | 10d: Stage-2 64-Bit GF(2)/CSP & 3-Closure CSV/TSV Auditor | `bp_` | 232 | 117 |
| 33 | `src/unified/im_plane_search.hny` | 11a: HPLANE Jump Search, Prefix Sums & 64-Bit Tree Reduce | `ip_` | 215 | 109 |
| 34 | `src/unified/im_context_tower.hny` | 11b: 256-Adic Context Tower & Salience Past Rest | `ic_` | 152 | 72 |
| 35 | `src/unified/im_flow_epistemic.hny` | 11c: Flow-Half Gate (Law L1), Holdings, Rest & Lean Scoring | `ie_` | 227 | 95 |
| 36 | `src/unified/im_rule_induce.hny` | 11d: 4-Form Modular Rule Induction & `.hny` Emitter | `ir_` | 195 | 105 |
| 37 | `src/unified/im_plant_measure.hny` | 11e: 6-Axis Semantic Fidelity & `HE-OLN-01` Alignment | `im_` | 220 | 96 |
| 38 | `src/unified/im_memory_near.hny` | 11f: MEM3 Firewall Crystals, `samīpe`, Kinship & Stemmer | `in_` | 227 | 111 |
| **Total** | **38 Unified Libraries** | **11 Layers (0 Collisions)** | — | **7,704** | **4,607** |

---

## 4. Bilingual Sanskrit Dispatch Index (`Deva == IAST`)

Every Layer 6–11 dispatcher resolves Devanagari and IAST identically via `nsa_sounds(w)`:

| Layer / Lib | Dispatcher | Sanskrit Keywords (Devanagari / IAST) |
|---|---|---|
| L6d (`nf_`) | `nf_blk_rank`, `nf_blk_rotations`, `nf_blk_index` | `चतुरस्र`/`caturasra`, `पञ्चकोण`/`pañcakoṇa`, `षट्कोण`/`ṣaṭkoṇa`, `अष्टकोण`/`aṣṭakoṇa`, `दशकोण`/`daśakoṇa`, `द्वादशकोण`/`dvādaśakoṇa` |
| L7a (`ao_`) | `ao_obj`, `ao_blk`, `ao_family` | `युग्म`/`yugma`, `चतुरस्र`/`caturasra`, `षट्कोण`/`ṣaṭkoṇa` |
| L7b (`ag_`) | `ag_ganita_holds_all`, `ag_ganita_count` | `सम`/`sama`, `षट्`/`ṣaṭ`, `सप्त`/`sapta`, `पञ्च`/`pañca`, `अष्ट`/`aṣṭa`, `त्रय`/`traya` |
| L8a (`ht_`) | `ht_dispatch_scalar`, `ht_cmd_id` | `साक्षी`/`sākṣī`, `विश्वासः`/`viśvāsaḥ`, `प्रत्याशा`/`pratyāśā`, `चलनम्`/`calanam` |
| L8b (`hm_`) | `hm_motion_dispatch` | `गमनम्`/`gamanam`, `प्रत्यावर्तनम्`/`pratyāvartanam`, `भ्रमणम्`/`bhramaṇam`, `मेलनम्`/`melanam` |
| L8c (`hc_`) | `hc_query_mem`, `hc_query_stage`, `hc_query_wall_sym` | `क्षेत्रम्`/`kṣetram`, `सीमा`/`sīmā`, `स्मृतिः`/`smṛtiḥ`, `भित्तिः`/`bhittiḥ` |
| L8d (`hs_`) | `hs_shape_id`, `hs_render_word_ppm` | `गोलः`/`golaḥ`, `घनः`/`ghanaḥ`, `संयोगः`/`saṃyogaḥ`, `तरङ्गः`/`taraṅgaḥ` |
| L9a (`mg_`) | `mg_dispatch` | `कोशः`/`kośaḥ`, `परिवर्तनम्`/`parivartanam`, `भेदः`/`bhedaḥ`, `व्युत्क्रमः`/`vyutkramaḥ` |
| L9b (`mc_`) | `mc_dispatch` | `वक्रम्`/`vakram`, `अन्तरालम्`/`antarālam`, `छन्दनम्`/`chandanam` |
| L9c (`mr_`) | `mr_query_plan`, `mr_query_list`, `mr_query_count` | `क्रमः`/`kramaḥ`, `धारणम्`/`dhāraṇam`, `आनयनम्`/`ānayanam` |
| L10a (`sd_`) | `sd_query`, `sd_query_sound` | `स्वरः`/`svaraḥ`, `नादकोशः`/`nādakośaḥ`, `छन्दः`/`chandaḥ`, `तरङ्गध्वनिः`/`taraṅgadhvaniḥ` |
| L10b (`le_`) | `le_dispatch` | `प्रकाशः`/`prakāśaḥ`, `कालचक्रम्`/`kālacakram`, `अन्तरम्`/`antaram` |
| L10c (`ph_`) | `ph_query`, `ph_query_pair` | `कला`/`kalā`, `द्वारम्`/`dvāram`, `परिपथः`/`paripathaḥ`, `पारगमनम्`/`pāragamanam` |
| L10d (`bp_`) | `bp_query`, `bp_query_csv` | `द्व्यङ्कः`/`dvyaṅkaḥ`, `शोधनम्`/`śodhanam`, `साक्ष्यत्रयम्`/`sākṣyatrayam` |
| L11a (`ip_`) | `ip_dispatch`, `ip_dispatch_pair` | `अन्वेषणम्`/`anveṣaṇam`, `सङ्कलनम्`/`saṅkalanam`, `न्यूनतमम्`/`nyūnatamam` |
| L11b (`ic_`) | `ic_dispatch` | `स्तम्भः`/`stambhaḥ`, `अनुगामी`/`anugāmī`, `प्राधान्यम्`/`prādhānyam` |
| L11c (`ie_`) | `ie_dispatch`, `ie_query` | `द्वारपरीक्षा`/`dvāraparīkṣā`, `विश्रामः`/`viśrāmaḥ`, `निर्णयफलम्`/`nirṇayaphalam` |
| L11d (`ir_`) | `ir_query` | `अनुक्रमः`/`anukramaḥ`, `नियमः`/`niyamaḥ`, `आगामि`/`āgāmi` |
| L11e (`im_`) | `im_query` | `मापनम्`/`māpanam`, `भेदः`/`bhedaḥ`, `क्रमसमता`/`kramasamatā` |
| L11f (`in_`) | `in_dispatch`, `in_dispatch_count`, `in_query_num` | `समीपे`/`samīpe`, `बन्धुत्वम्`/`bandhutvam`, `प्रातिपदिकम्`/`prātipadikam` |

---

## 5. Layer-by-Layer Verified API Reference (Libraries #1–#38)

### Layers 1–2: Varṇamālā, Sandhi & Pāṇinian Morphology (Libs #1–#3)

#### #1 `src/unified/core.hny` (335 lines, 285 symbols)
Single shared foundation for script conversion, Śiva Sūtra classes, patched external sandhi, declensions, compounds (*samāsa*), and secondary derivatives (*taddhita*).
- **Varṇamālā & Śiva Sūtras:** `rw(s)`, `stop(s)`, `cm(s)`, `mk(r, c)`, `sb(s)`, `sv(s)`, `cls(s, a, b)` (membership in pratyāhāra `[a..b]`).
- **Word-level script conversion ($\le 64$ bytes, strict Sanskrit):** `fromiast(t)`, `fromdeva(t)`, `fromany(t)`, `toiast(s)`, `todeva(s)`, `ji(a, b)`, `jd(a, b)`.
- **Message-level script conversion ($\le 2048$ bytes, supports `·` separator & punctuation):** `sounds(t)`, `iast(s)`, `devanagari(s)`, `msg_to_iast(t)`, `todevanagari(t)`, `onemessage(a, b)`, `sw(t)`, `wl(s)`.
- **External Sandhi Engine:** `jn(a, b, pd)` (join sound strings `a`, `b`; `pd=1` word boundary), `jnp(a, b, pd, p)`, `pause(s)`, plus rule stages `vjn(a, b, x, y, ra, rb, pd)`, `mjn(...)`, `sjn(...)`, `hjn(...)`, `njn(...)`, `rjn(...)`.
- **Declensions, Compounds & Taddhita:** `noun(...)`, `neut(...)`, `dvandva(a, b, k, g)`, `tad_tva(s)`, `tad_ta(s)`, `tad_matup(s)`, `tad_matup_m(s)`, `tad_an(s)`, `tad_in(s)`, `tad_dhak(s)`, `tad_cha(s)`, `adivrd(s)`.

#### #2 `src/unified/sandhi_tools.hny` (134 lines, 119 symbols)
- **Sentence & paradigm helpers:** `sent2(sub, root, n)`, `sent3(sub, obj, root, n)`, `sentv2(sub, gs, root, n, v)`, `sentv3(sub, gs, obj, go, root, n, v)`, `joiniast(a, b)`, `joindevanagari(a, b)`, `presentiast(t)`, `presentdevanagari(t)`, `presentmiddleiast(t)`, `presentmiddledevanagari(t)`, `declineiast(t)`, `declinedevanagari(t)`, `declineneuteriast(t)`, `declineneuterdevanagari(t)`, `sentenceiast(s, o, r, n)`, `sentencedevanagari(s, o, r, n)`, `sentencefulliast(s, gs, o, go, r, n, v)`, `sentencefulldevanagari(s, gs, o, go, r, n, v)`.
- **Reverse analysis & sandhi decompilation:** `analyze(f, NS, NG, NLAB, RS, RLAB)`, `whatis(t)`, `pada(L)`, `decomp(A, B)`, `undo(a, b)` (2-token sandhi decompiler), `decomp1(W)`, `undo1(w)` (single-token fused vowel sandhi decompiler).

#### #3 `src/unified/rupa_engine.hny` (1,044 lines, 689 symbols)
Complete 2,229-root *Dhātupāṭha* reader (SLP1), all 10 verb classes (*gaṇas*), all 10 classical *lakāras*, passive, causative (*ṇic*), desiderative (*san*), intensive (*yaṅ*), 9 *kṛdanta*/*kṛtya* categories, and reverse morphological parser.
- **Root & form generation:** `codes(s)`, `root(s)`, `pres(r, g)`, `form(r, g, v, k)`.
- **Extended reverse analysis:** `pe_hits(f)`, `paricaya_ext(t)` (full derived-verb & *kṛdanta*/*kṛtya* reverse parser for Devanagari or IAST).

---

### Layers 3–4: Declarative Builder, Sūtra Compiler & Discourse (Libs #4–#7)

#### #4 `src/vcheck.hny` (80 lines, 47 symbols)
- **Verb authenticity verifier:** `vreal(w)` (accepts sound string from `fromiast`/`fromdeva`; decides whether `w` is a valid Pāṇinian verb form), `tails(w)`, `unaug(s)`, `unaug2(s)`.

#### #5 `src/speak.hny` (220 lines, 190 symbols)
Operates on 8-slot Sanskrit word arrays `W = [w0, w1, ..., w7]` (padded with `""`).
- **Declarative form builder:** `vkvak(W)` (builds verb/noun/compound forms from Sanskrit grammatical descriptors, Deva == IAST).
- **Pāṇinian Sūtra Compiler:** `vkr(W)` (compiles a Sanskrit sūtra such as `["इको", "यण्", "अचि", "", "", "", "", ""]` into a 14-element rule tuple), `vfires(R, A, B)`, `vout(R, A, B)`, `vstep(R, A, B)`, `vklw(R, lab, A, B, prev)`, `vknone(A, B)`, `vkroles(W)`, `vkmembers(a, b)`, `vkread(R)`.

#### #6 `src/scene.hny` (200 lines, 144 symbols)
- **2D Kāraka scene parser & gerund discourse:** `sninfo(w)`, `snoun(w)`, `sverb(w)`, `sger(w)`, `sc_all(W)`, `scene_seq(W)` (parses *ktvā* gerund `3.4.21` into multi-shot sequences), `scene_seq_check(W)`.

#### #7 `src/tour.hny` (200 lines, 138 symbols)
- **3D existential/camera tour parser:** `tninfo(w)`, `tverb(w)`, `tu_all(W)`.
- **Universal 7-stratum reverse analyzer:** `paricaya_any(t)` (single entry point analyzing any Devanagari/IAST word across all 10 *lakāras*, derived verbs, *kṛdanta*/*kṛtya*, 8 pronouns, 10 numerals, 35-stem noun lexicon, and dynamic *tatpuruṣa* compounds) and `paricaya_vakya(W)` (full 8-slot sentence analysis).

---

### Layer 5: Pure-Arithmetic 2D/3D Graphics & Film (Libs #8–#10)

#### #8 `src/unified/gfx.hny` (53 lines, 45 symbols)
- **Scalar math & SDF primitives:** `g_abs(v)`, `g_pos(v)`, `g_top(a, b)`, `g_low(a, b)`, `g_clamp(v, lo, hi)`, `g_between(v, lo, hi)`, `g_ramp(v, lo, hi)`, `g_mix(a, b, w)`, `g_root(s, above)`, `g_dist(a, b)`, `g_box(d, v, hd, hv)`, `g_round(d, v, r)`, `g_wedge(d, v, hd, hv)`, `g_lens(d, v, r, c)`, `g_arcwall(d, v, r, t)`, `g_cone(dist, reach, height)`.
- **Color & shading:** `g_rgb(r, g, b)`, `g_red(k)`, `g_green(k)`, `g_blue(k)`, `g_mixrgb(a, b, w)`, `g_lit(k, l)`, `g_dim(k, s)`, `g_face(a, b, unit, pi, pj, pk, plen)`.

#### #9 `src/unified/film.hny` (97 lines, 78 symbols)
- **2D Sanskrit film renderer (480×270):** `film_state(sh, ns, fr)`, `film_pixel(st, fr, x, y)`, `film_plane(st, fr)`, `film_rgb_hex(st, fr)`.

#### #10 `src/unified/tour3d.hny` (119 lines, 75 symbols)
- **3D perspective ray-marcher (320×180):** `tour3d_world(wl, nw)`, `tour3d_state(wl, nw, sh, ns, fr)`, `tour3d_pixel(st, x, y)`, `tour3d_plane(st)`, `tour3d_rgb_hex(st)`.

---

### Layer 6: Native Honey V1 Standings, Media, Acoustics, Quasicrystals & Physics (Libs #11–#15)

#### #11 `src/unified/native_crystal.hny` (164 lines, 98 symbols)
Bridges Layer 4 Sanskrit scenes/tours to native Honey V1 `whole(R)`, `newcomer(6, R)`, conflict certificates, and clocks.
- **Scene & tour judges:** `nc_scene_turn(W)`, `nc_tour_turn(W)`, `nc_scene_status(W)`, `nc_tour_status(W)`, `nc_scene_whole(W)`, `nc_tour_whole(W)`, `nc_scene_judge(W)`, `nc_tour_judge(W)`, `nc_scene_standing(W)`, `nc_tour_standing(W)`, `nc_scene_decided(W)`, `nc_tour_decided(W)`, `nc_scene_options(W)`, `nc_tour_options(W)`.
- **Certificates, choices & clocks:** `nc_scene_cert(W)`, `nc_tour_cert(W)`, `nc_scene_refused(W)`, `nc_tour_refused(W)`, `nc_scene_off(W)`, `nc_tour_off(W)`, `nc_scene_choice(W)`, `nc_tour_choice(W)`, `nc_clock_holding(t)`.

#### #12 `src/unified/native_media.hny` (85 lines, 46 symbols)
- **Binary P6 PPM & SHA-256 hex:** `nm_ppm_header(w, h)`, `nm_plane_ppm(pl, w, h)`, `nm_digest_hex(d)`, `nm_sha256_hex(t)`.
- **Standard (480×270 / 320×180) & HD (640×360) renderers:** `nm_film_ppm(st, fr)`, `nm_tour3d_ppm(st)`, `nm_film_plane_hd(st, fr)`, `nm_film_ppm_hd(st, fr)`, `nm_tour3d_plane_hd(st)`, `nm_tour3d_ppm_hd(st)`, `nm_film_digest(st, fr)`, `nm_tour3d_digest(st)`, `nm_film_digest_hd(st, fr)`, `nm_tour3d_digest_hd(st)`.

#### #13 `src/unified/native_sound_agent.hny` (163 lines, 103 symbols)
- **Varṇamālā sthāna & Piṅgala chandas:** `nsa_sounds(t)` (fast canonical encoder used across Layers 6–11), `nsa_sthana(s)`, `nsa_sthana_name(k)`, `nsa_sthana_iast(k)`, `nsa_matra(s)`, `nsa_chandas_weight(t)`, `nsa_chandas_matras(t)`, `nsa_chandas_syllables(t)`, `nsa_chandas_pattern(t)`, `nsa_sthana_counts(t)`, `nsa_dominant_sthana(t)`, `nsa_phase(t)`, `nsa_phase_at(t, r)`.
- **Native Honey V1 acoustics:** `nsa_orders(t)`, `nsa_audible_orders(t)`, `nsa_pitch(t, tick)`, `nsa_pitch_hertz(t, tick)`, `nsa_pitch_period(t, tick)`, `nsa_sound_gas(t)`, `nsa_sound_c2(t)`, `nsa_sound_damping(t)`, `nsa_beat(t)`, `nsa_beat_period(t)`, `nsa_figures(t, hertz)`.
- **Native agent messaging & `hny carry`:** `nsa_canonical(t)`, `nsa_msg_digest(t)`, `nsa_msg_digest_hex(t)`, `nsa_msg_agree(t1, t2)`, `nsa_msg_mark(shared, t)`, `nsa_msg_mark_agree(sh1, t1, sh2, t2)`, `nsa_carry_len(h, p, n)`, `nsa_carry_read(h, p, n)`.

#### #14 `src/unified/native_frontier.hny` (107 lines, 62 symbols)
- **Sanskrit corpus `flow`/`next` learning (`HE-NLM-01`/`02`):** `nf_next_snd(prompt, corpus, k)`, `nf_next_byte(prompt, corpus, k)`, `nf_next_count(prompt, corpus, k)`, `nf_next_total(prompt, corpus, k)`, `nf_next_iast(prompt, corpus, k)`.
- **Bilingual quasicrystal symmetry blocks (4/5/6/8/10/12-fold):** `nf_blk_id(w)`, `nf_blk_rank(w)`, `nf_blk_rotations(w)`, `nf_blk_index(w)`, `nf_lay_words(w1, w2, k, sc)`, `nf_ico_cut(win, rad)`, `nf_ico_zoom(x)`, `nf_ico_point(x, win)`, `nf_golden_tile(x, e)`, `nf_golden_tiles(rad)`, `nf_five_world(n)`.
- **Full 1080p (`1920×1080`) binary PPM:** `nf_film_plane_1080p(st, fr)`, `nf_film_ppm_1080p(st, fr)`, `nf_film_digest_1080p(st, fr)`, `nf_tour3d_plane_1080p(st)`, `nf_tour3d_ppm_1080p(st)`, `nf_tour3d_digest_1080p(st)`.

#### #15 `src/unified/native_physics.hny` (88 lines, 46 symbols)
- **Icosahedral Space-A waves & Leech rounding:** `np_ico_origin(pts, a)`, `np_ico_spread(o)`, `np_ico_wave(pts, a)`, `np_ico_wall_at(pts, pt)`, `np_leech_round(v, d)`, `np_leech_point(v, d)`, `np_leech_dist2(v, d)`, `np_coarsen_sq(fine, m)`, `np_coarsen_conserved(fine, m)`.
- **Engine physics & 1080p 3D clip:** `np_front_places(w, k)`, `np_rest_norm(w, v)`, `np_fluid_shear(n)`, `np_fluid_bulk(n)`, `np_fluid_keeps(n)`, `np_channel_plane(h, f, u, y)`, `np_channel_open_24(h, f, u, y)`, `np_sthana_flux(t)`, `np_flux_split(orders)`, `np_model_status(id)`, `np_clip3d_frame_ppm(wl, nw, sh, ns, fr)`, `np_clip3d_frame_digest(wl, nw, sh, ns, fr)`.

---

### Layer 7: `honeyapi` Mathematical Capabilities (Libs #16–#21)

#### #16 `src/unified/api_object_closure.hny` (136 lines, 85 symbols)
- **Honey Object & Growth:** `ao_obj_id(w)`, `ao_obj(w)`, `ao_blk(w)`, `ao_family(w, m)`, `ao_order(w, m)`, `ao_complete(w, m)`, `ao_obj_wholes(w, m)`, `ao_obj_decides(w, m, r)`, `ao_link(r, s)`, `ao_wholes(f)`, `ao_growth(w, m)`, `ao_growth_ok(w, m)`, `ao_grows(w, m)`, `ao_light(w, m)`, `ao_light_energy(w, m, pt)`, `ao_lines(n, divs)`.
- **The 10 Laws of a Closure (`HE-RTR-01`):** `ao_law1_perm_decided(r, p1, p2)`, `ao_law2_kept(prem)`, `ao_law3_mono(r, p_base, p_ext)`, `ao_law3_family_mono(f_sub, f_sup, r)`, `ao_law3_depth_mono(h_shallow, h_deep, mask)`, `ao_law4_idemp(r, p_base, p_with_reply)`, `ao_law4_holding_idemp(n, h)`, `ao_law5_altered_walls(r, p_bad)`, `ao_law5_altered_parts(h_good, h_bad, mask)`, `ao_law6_survives(r, p_all, p_drop1, p_drop2)`, `ao_law6_single_witness(h, mask, thresh)`, `ao_law7_choice_decides(r, p_open, expected_opts, p_decided)`, `ao_law8_same_script(w_deva, w_iast, m)`, `ao_law8_same_plane(h1, h2, mask)`, `ao_law9_depth_alone(w, m)`, `ao_law10_conserved(fine, m)`, `ao_law10_tick_conserved(h, k)`, `ao_law10_period_invariant(h, period)`.

#### #17 `src/unified/api_ganita_proofs.hny` (191 lines, 125 symbols)
- **Modular equation & universal rule proofs:** `ag_eq_sq2(a)`, `ag_eq_neg1(a)`, `ag_eq_cube1(a)`, `ag_eq_idem(a)`, `ag_eq_circle(x, y)`, `ag_eq_unit(x, y)`, `ag_rule_even(a)`, `ag_rule_six(a)`, `ag_rule_fermat7(a)`, `ag_rule_never5(a)`, `ag_rule_some5(a)`, `ag_rule_odd_sq8(a)`, `ag_rule_sum2sq3(x, y)`.
- **Bilingual Gaṇita dispatcher:** `ag_ganita_id(w)`, `ag_ganita_domain(w)`, `ag_ganita_count(w)`, `ag_ganita_holds_all(w)`, `ag_ganita_holds_none(w)`.
- **$p$-adic & classical arithmetic:** `ag_read(n, p, k)`, `ag_carry(n, p, k)`, `ag_delta(a, p)`, `ag_lift(n, p, k)`, `ag_nearest_12(p)`, `ag_precision(p, k)`, `ag_convergents(r)`.

#### #18 `src/unified/api_algebra_dynamics.hny` (246 lines, 149 symbols)
- **Cyclotomic gluing & obstructions:** `aa_engine(ords)`, `aa_parts(ords)`, `aa_parts_glued(ords)`, `aa_parts_defect(ords)`, `aa_gluing(ords)`, `aa_idempotents(ords)`, `aa_pieces(ords)`, `aa_seams(h)`, `aa_grades(ms)`, `aa_spare(m)`, `aa_meets(a, b)`, `aa_agree(r, s)`, `aa_closes(m, n)`, `aa_clocks(p)`, `aa_readings(sp, p)`, `aa_observe(m, p1, p2)`.
- **Holonomy & dynamics:** `aa_holonomy(mat)`, `aa_mat_order(mat)`, `aa_same(m1, m2)`, `aa_periods(mat, p, ks)`.
- **Bilingual dispatcher:** `aa_dispatch(w)`, `aa_dispatch_val(w)`, `aa_dispatch_aux(w)`, `aa_dispatch_agree(w1, w2)`.

#### #19 `src/unified/api_primes_spectral.hny` (148 lines, 93 symbols)
- **Zero-loop prime sieve & finite-depth mirror-meeting (depth 128/256 only; general conjecture remains open `a choice`):** `ap_mirror_chord_128(n)`, `ap_mirror_meet_128(n)`, `ap_goldbach_ways_128(n)`, `ap_goldbach_parity_128(n)`, `ap_clock_sieve_128(n)`, `ap_crt_completions(n)`, `ap_c2_clock_ways_256(n)`.
- **Parseval energy, 4th moment & Sanskrit sound-chord spectra:** `ap_prime_energy_128(r)`, `ap_prime_f4_128(r)`, `ap_prime_peakedness_128(r)`, `ap_prime_noise_128(r)`, `ap_sound_chord(t, r)`, `ap_sound_count(t)`, `ap_sound_energy(t, r)`, `ap_sound_f4(t, r)`, `ap_sound_peakedness(t, r)`, `ap_sthana_gather(t)`, `ap_sthana_energy(t)`, `ap_sthana_f4(t)`.

#### #20 `src/unified/api_panini_discover.hny` (280 lines, 152 symbols)
- **6-axis 1.1.9 coordinate space & step metrics:** `av_sound_coords(s)`, `av_dist_raw(s1, s2)`, `av_dist_6vv(s1, s2)`, `av_dist_119(s1, s2)`, `av_rule_range(r)`, `av_word_step_info(a, b)`, `av_word_step_raw(a, b)`, `av_word_step_119(a, b)`.
- **Mora conservation, ambiguity & precision duality:** `av_mora_str(s)`, `av_mora_delta(a, b)`, `av_vowel_mora_audit_pd(pd)`, `av_vowel_collision_count(s)`, `av_vowel_collisions_pd(pd)`, `av_prec_newcomer(erased_bits)`, `av_prec_options(erased_bits)`, `av_undo_count(w1, w2)`, `av_order_pair(w1, w2, ord)`, `av_order_821_check`.

#### #21 `src/unified/api_panini_compile.hny` (241 lines, 126 symbols)
- **294 Śiva Sūtra `1.1.71` pratyāhāra algebra & verifier:** `ac_in_praty(s, a, b)`, `ac_praty_valid(a, b)`, `ac_praty_mask(a, b)`, `ac_praty_size(a, b)`, `ac_verify_rule_reach(W)`.
- **Row-escaping & 196-pair vowel-fusion maximality:** `ac_escapes_row(final_s, init_s)`, `ac_class_has_row(a, b, r)`, `ac_noclass_cause(ga, gb, la, lb)`, `ac_vowel_fusion_audit`, `ac_vf_holds(gi, li, op)`.

---

### Layer 8: Honey Extract (`hx`) Capabilities (Libs #22–#25)

#### #22 `src/unified/hx_trust_laws.hny` (216 lines, 105 symbols)
- **Multi-agent N-1 witness trust (`HE-AUD-01`, zero failure simulation):** `ht_texture(w, known_mod, target_mod)`, `ht_texture_deva(t)`, `ht_texture_iast(t)`, `ht_fact(name, w, known_mod, target_mod)`, `ht_fact_dark(e, ag)`, `ht_lose_count(facts, ag)`, `ht_lose_dark_names(facts, ag)`, `ht_lose_dark(facts, ag)`.
- **Timeline drift & 3-peer outlier repair (`HE-RQA-01`):** `ht_drift_first(tl, ref)`, `ht_drift_last(tl, ref)`, `ht_drift_count(tl, ref)`, `ht_drift_span(tl, ref)`, `ht_since_counts(cs, t0)`, `ht_majority_val(a, b, c)`, `ht_outlier_idx(a, b, c)`, `ht_tl_outlier_first(a, b, c)`.
- **Closure law predicates & Sanskrit `प्रत्याशा` (`expect`):** `ht_laws_same(r1, m1, r2, m2)`, `ht_laws_more(r1, m1, r2, m2)`, `ht_laws_wall(m2)`, `ht_laws_lost(m, m2, p)`, `ht_laws_kept(c, ok)`, `ht_laws_choice(n, cnt, nopt, d, dv, r, m, q, o, c)`, `ht_expect_deva(actual, expected)` (`"सिद्धम्"`/`"भग्नम्"`), `ht_expect_iast(actual, expected)`, `ht_expect_all(flags)`, `ht_dispatch_scalar(w, a, b, c)`.

#### #23 `src/unified/hx_movers_exact.hny` (227 lines, 140 symbols)
- **Exact rational/integer math:** `hm_fl(x)`, `hm_ce(x)`, `hm_rd(x)`, `hm_den(x)`, `hm_over(x, y)`, `hm_rem(x, p)`, `hm_root(n)` (wall-verified integer `isqrt`), `hm_cos_deg(deg)`, `hm_sin_deg(deg)`.
- **$O(1)$ jump movers, bounce & rotation:** `hm_pos1(p0, v0, t)`, `hm_pos_planted(p0, v0, dv, m, t)`, `hm_vel_planted(v0, dv, m, t)`, `hm_jump(d, m, c, t)`, `hm_gain(d, m, c, t)`, `hm_bounce(p, v, t, lo, hi)`, `hm_turn_orbit(pt, start_center, now_center, deg)`, `hm_turn_about(pt, center, deg)`.
- **Bilingual motion dispatcher:** `hm_motion_dispatch(w, args)`, `hm_motion_deva(id)`, `hm_motion_iast(id)`.

#### #24 `src/unified/hx_crystal_memory.hny` (153 lines, 71 symbols)
- **Multi-region crystal memory (`HE-MEM-05`/`06`):** `hc_mem_row_ok(regions, borders)`, `hc_mem_row_product(regions, borders)`, `hc_mem_conditions_ok(regions, borders)`, `hc_mem_verified(regions, borders, judge_count)`, `hc_mem_summary(regions, borders, judge_count)`.
- **Spare memory (`HE-GAP-06`), symmetric walls (`HE-TSD-04`) & dyadic tower (`HE-SAR-04`):** `hc_spare_wholes(m)`, `hc_spare_clocks(m)`, `hc_spare_factor(m)`, `hc_has_spare(m)`, `hc_spare_report(m)`, `hc_wall_inv(g, ck)`, `hc_wall_sym(g, ck)`, `hc_wall_sym_eq(g1, g2, ck)`, `hc_wall_mul(g1, s1, g2, s2, ck)`, `hc_is_dyadic_down(hi, lo)`, `hc_dyadic_steps(hi, lo)`, `hc_tower_agree(c_read_lo, c_grown_lo)`.
- **Bilingual dispatch:** `hc_query_mem(w, regions, borders, judge_count)`, `hc_query_stage(w, m, g, ck)`, `hc_query_wall_sym(w, g, ck)`.

#### #25 `src/unified/hx_solids_waves.hny` (162 lines, 89 symbols)
- **Exact 3D CSG solids & $O(1)$ ocean waves:** `hs_ball(x, y, z, cx, cy, cz, r)`, `hs_block(x, y, z, x0, y0, z0, x1, y1, z1)`, `hs_round_cube(x, y, z, cx, cy, cz, s, r)`, `hs_union(a, b)`, `hs_inter(a, b)`, `hs_diff(a, b)`, `hs_solid_plane(kind, ca, sa, h)`, `hs_solid_ppm(kind, ca, sa, h)`, `hs_solid_digest(kind, ca, sa, h)`, `hs_wave_plane(t)`, `hs_wave_ppm(t)`, `hs_wave_digest(t)`.
- **Bilingual shape dispatcher & self-reference:** `hs_shape_id(w)`, `hs_render_word_ppm(w, t)`, `hs_render_word_digest(w, t)`, `hs_reference_table`.

---

### Layer 9: HoneyMem Geometric RAM, NTT, Curves & Top-K (Libs #26–#28)

#### #26 `src/unified/mem_geom_ntt.hny` (165 lines, 95 symbols)
- **Geometric RAM & turn-keys (`HE-FLR-01`, `HE-HLD-01`):** `mg_hold(n, p)`, `mg_lay(n, p, vs)`, `mg_dump(h)`, `mg_get(h, i)`, `mg_put(h, n, p, i, v)`, `mg_turn(h, k)`, `mg_unturn(h, n, k)`, `mg_km_turn(k, n)`, `mg_km_compose(a, b, n)`, `mg_km_undo(a, n)`, `mg_km_view(h, a)`, `mg_km_get(h, a, n, p, i)`.
- **CRT prime-split isolation (`HE-JON-02`):** `mg_join(pa, a, pb, b)`, `mg_idem(pa, pb)`, `mg_on(h, p)`, `mg_put_on(h, n, i, pa, pb, v)`, `mg_differ(a, b, n, p)`.
- **Halving NTT & bilingual dispatch (`HE-FLR-02`/`03`, `HE-SIL-22`):** `mg_row(n, p, vs)`, `mg_place(h, n, p)`, `mg_powrow(n, p, w, m)`, `mg_ray(n, p, w)`, `mg_reading(h, n, p, w)`, `mg_mpow(b, e, p)`, `mg_rev(q, n)`, `mg_dispatch(w, h, n, p, a, b)`.

#### #27 `src/unified/mem_curve_interval.hny` (212 lines, 131 symbols)
- **Digit-product interval-exact curves (`HE-HGA-03`, `HE-SHR-02`):** `mc_silu_lo(g)`, `mc_silu_hi(g)`, `mc_silu_width(g)`, `mc_silu_interval(g)`, `mc_sig_lo(g)`, `mc_sig_hi(g)`, `mc_sig_interval(g)`, `mc_first(g, u)`, `mc_next(g, u)`, `mc_decided_at_first(g, u)`.
- **`HE-SIL-35` winner pruning & bilingual dispatch:** `mc_vakram(g)`, `mc_antaralam(g)`, `mc_chandanam(hi_scores, win)`, `mc_dispatch(w, args)`.

#### #28 `src/unified/mem_rank_plan.hny` (139 lines, 60 symbols)
- **Sort-free ring-product Top-K & residency planner (`HE-SIL-29`):** `mr_kept(n, heat, b)`, `mr_bring(n, used, kept)`, `mr_kept_at(k_hld, i)`, `mr_kept_count(n, heat, b)`, `mr_bring_count(n, used, kept)`, `mr_kept_list(n, heat, b)`, `mr_bring_list(n, used, kept)`, `mr_list_eq(a, b)` *(reusable list-equality helper)*.
- **Sanskrit sthāna Top-K & bilingual dispatch:** `mr_sthana_heat(t)`, `mr_sthana_topk(t, b)` *(returns 5-bit residency mask, e.g. `[1, 0, 1, 0, 0]`)*, `mr_sthana_topk_count(t, b)`, `mr_query_plan(w, t, n, heat, b, used)`, `mr_query_list(w, n, heat, b, used)`, `mr_query_count(w, n, heat, b, used)`.

---

### Layer 10: HoneySound PCM WAV, Clocks, Circuits & 3-Closure Audit (Libs #29–#32)

#### #29 `src/unified/snd_pcm_dict.hny` (245 lines, 119 symbols)
- **Pure-Honey PCM oscillator & RIFF/WAVE `.wav` encoder:** `sd_wheel(n, r)`, `sd_wav_header(n_samples, rate)`, `sd_peak(h, n)`, `sd_peak_norm(h, n, target)`, `sd_wav_encode(h, n_samples, rate)`, `sd_tone_holding(period, n_samples)`, `sd_tone_wav(period, n_samples, rate)`, `sd_sanskrit_period(t)`, `sd_sanskrit_holding(t, n_samples)`, `sd_sanskrit_tone_wav(t, n_samples, rate)`.
- **Closed-form Acoustic Sound Dictionary:** `sd_lpf(n)`, `sd_phi(n)`, `sd_kind(n)`, `sd_kept_chars(n)`, `sd_cut_count(n)`, `sd_sound_pairs(n)`, `sd_has_heat(n)`, `sd_dir_order(n)`, `sd_c2_even(n)`, `sd_r2_even(n)`, `sd_r_rest_even(n)`, `sd_gamma_even(n)`, `sd_exchanges(n)`, `sd_kept_qty(n)`, `sd_two_suffice(n)`, `sd_frozen_shear(n)`.
- **16-syllable Anuṣṭubh meter & bilingual dispatch:** `sd_anustubh_weights(t)`, `sd_anustubh_count(t)`, `sd_anustubh_cadence(t)`, `sd_anustubh_wall(t)`, `sd_anustubh_ok(t)`, `sd_query(w, n, r, t)`, `sd_query_sound(w, n, r, t, rate)`.

#### #30 `src/unified/lt_engine_clocks.hny` (172 lines, 95 symbols)
- **Linear-light jumps & clock primitives:** `le_plane(w, h)`, `le_source(pl, x, y, v)`, `le_superpose(a, b)`, `le_at_prime(s, p)`, `le_true_size(rs)`, `le_reach(rs)`, `le_age(k, p)`, `le_gpow(g, k, p)`, `le_day(p)`, `le_gday(g, p)`, `le_lucas_trinomial_odd(t)`, `le_tri_coeff(t, dx, dy, p)`.
- **$O(\log N)$ clock text diff & affine scan:** `le_text_hash(t, p)`, `le_joined_hash(ha, b, p)`, `le_joined(a, b, p)`, `le_first_diff(t1, t2, p)`, `le_first_diff_steps(t1, t2, p)`, `le_mem_day(ps)`, `le_affine_compose(a1, b1, a2, b2, p)`, `le_affine_apply(f, x, p)`, `le_ctx_hash_from_prefixes(h_end, h_start, k, p)`, `le_dispatch(w, a, b, c)`.

#### #31 `src/unified/pc_light_circuits.hny` (214 lines, 102 symbols)
- **Multi-clock (3, 4, 5, 7) phase calculator mod 420 (`HE-TIM-01`, `HE-BEA-02`):** `ph_clk(r, x)`, `ph_read_clk(h, r)`, `ph_add_clk(a, b)`, `ph_add420(x, y)`, `ph_mul_clk(r, x, y)`, `ph_mul420(x, y)`, `ph_at_rest(h)`, `ph_beat_ticks(r, q)`.
- **Tropical light logic & optical circuits (`HE-LFR-01`/`02`, `HE-WAL-01`):** `ph_trop_add(a, b)`, `ph_trop_min(a, b)`, `ph_trop_meet(p1, a, p2, b)`, `ph_trop_sub(p1, a, p2, b)`, `ph_trop_wave_min(p1, a, p2, b, probe, steps)`, `ph_trop_wave_sub(p1, a, p2, b, steps)`, `ph_nor(a, b)`, `ph_nor_wave(a, b)`, `ph_not(a)`, `ph_or(a, b)`, `ph_and(a, b)`, `ph_xor(a, b)`, `ph_ha(a, b)`, `ph_fa(a, b, cin)`, `ph_add4(x, y)`, `ph_add4_sum(x, y)`, `ph_circuit_run(p, q, k)`, `ph_circuit_and(p, q)`, `ph_list_lcm(cs)`, `ph_query(w, x, y, clocks, d)`, `ph_query_pair(w, x, y, clocks, d)`.

#### #32 `src/unified/bp_save_audit.hny` (232 lines, 117 symbols)
- **Stage-2 64-case bit-packed GF(2) boolean algebra (`HE-EPO-03`, `HE-SIL-29`):** `bp_yes(h)`, `bp_both(a, b)`, `bp_either(a, b)`, `bp_differ(a, b)`, `bp_not(a)`, `bp_unless(a, b)`, `bp_choose(c, a, b)`, `bp_all3(a, b, c)`, `bp_any3(a, b, c)`, `bp_one3(a, b, c)`, `bp_none3(a, b, c)`, `bp_equiv(a, b)`, `bp_how_many(h)`, `bp_bit_at(h, i)`, `bp_lane(vs)`, `bp_lane_to_list(h, n)`, `bp_mod_sols_mask(n, p, target)`, `bp_count_mod_sols(n, p, target)`.
- **Parallel CSP & 3-closure CSV/TSV cross-auditor:** `bp_csp_alive(c0, c1, c2)`, `bp_csp_contradiction(c0, c1, c2)`, `bp_csp_decided(c0, c1, c2)`, `bp_csp_open(c0, c1, c2)`, `bp_csp_propagate_pair(a0, a1, a2, b0, b1, b2)`, `bp_csp_stand(c0, c1, c2)`, `bp_tsv_uniform(txt)`, `bp_audit3(f, b, c, m)`, `bp_audit_label(code)`, `bp_audit_deva(code)`, `bp_audit_iast(code)`, `bp_csv_audit3(txt, m)`, `bp_query(w, h, pr, f, b, c, m)`, `bp_query_csv(w, h, pr, txt, m)`.

---

### Layer 11: HoneyMind Intelligence Model Primitives (Libs #33–#38)

#### #33 `src/unified/im_plane_search.hny` (215 lines, 109 symbols)
- **HPLANE zero-walk search & prefix sums:** `ip_text_bytes_hld(txt)`, `ip_plane_hits(txt, nd)`, `ip_plane_count(txt, nd)`, `ip_prefix_sums(h, n)`, `ip_prefix_at(rs, p)`, `ip_bisect_hit(rs, n, tgt)`, `ip_plane_find_first(txt, nd)`, `ip_plane_find_all(txt, nd)`, `ip_sanskrit_count(txt, nd)`, `ip_sanskrit_find(txt, nd)`, `ip_sanskrit_find_all(txt, nd)`.
- **Scatter-add histogram, argmin & 64-bit halving tree reduction:** `ip_hist_scatter(vals, n, r)`, `ip_argmin(vals, n)`, `ip_min_val(vals, n)`, `ip_pack64(cnt, sum)`, `ip_unpack_cnt(v)`, `ip_unpack_sum(v)`, `ip_unpack_pair(v)`, `ip_tree_reduce(vals, n)`, `ip_tree_sum_cnt(vals, n)`, `ip_dispatch(w, a, b)`, `ip_dispatch_pair(w, a, b)`.

#### #34 `src/unified/im_context_tower.hny` (152 lines, 72 symbols)
- **256-adic context tower (`HE-NLM-02`, `HE-SAR-04`):** `ic_tower_build(txt, max_k)`, `ic_tower_pack(tw, q_txt, k)`, `ic_tower_count(tw, q_txt, k, b)`, `ic_tower_total(tw, q_txt, k)`, `ic_pack_get(packed, byte_val)`, `ic_pack_total(packed)`, `ic_follower_count(txt, q_txt, k, b)`, `ic_follower_total(txt, q_txt, k)`, `ic_best_follower(packed)`.
- **Sanskrit varṇa tower & salience past rest (`HE-HLD-03`, `HE-RPL-01`):** `ic_skt_tower_build(corpus_txt, max_k)`, `ic_skt_tower_pack(corpus_txt, prompt_txt, k)`, `ic_skt_follower_count(corpus_txt, prompt_txt, k, sound_idx)`, `ic_skt_follower_total(corpus_txt, prompt_txt, k)`, `ic_skt_next_sound(corpus_txt, prompt_txt, k)`, `ic_salience_ratio(c_word, len_all, c_total, len_focus)`, `ic_salience_past_k(c_word, len_all, c_total, len_focus, factor)`, `ic_salience_past(c_word, len_all, c_total, len_focus)`, `ic_word_salience_past(w, focus_txt, all_txt)`, `ic_dispatch(w, a, b, c, d)`.

#### #35 `src/unified/im_flow_epistemic.hny` (227 lines, 95 symbols)
- **Law L1 gate, ask-back & mutual-wall rejection:** `ie_back_line(lhs, rhs, mod_p)`, `ie_back_expr(lhs, rhs, mod_p)`, `ie_gate_verdict(n_asks, n_decided, n_walls, n_choices, n_probs)`, `ie_gate_standing(n_asks, n_decided, n_walls, n_choices, n_probs)`, `ie_gate_kept_standing(admitted)`, `ie_mutual_wall(has_wall, keep_a, keep_b)`, `ie_mutual_wall_pair(wall_joint, wall_alone, keep_a, keep_b)`.
- **Order-independent witness holdings & rest:** `ie_wit_key(wtx)`, `ie_wit_keys(ws)`, `ie_sort_keys(ks)`, `ie_sort_witnesses(ws)`, `ie_holding_join(h1, h2)`, `ie_holding_join_counts(c1, c2)`, `ie_holding_count(counts)`, `ie_holding_max(counts)`, `ie_holding_ties(counts)`, `ie_holding_rest(counts)`, `ie_holding_lean(counts)`, `ie_holding_standing(counts)`.
- **Sealed lean scoring, rotation & LOO:** `ie_score_lean(pred_val, has_pred, truth_val, has_wall)`, `ie_score_label(code)`, `ie_witness_after_score(code)`, `ie_rot_shift(xs, shift)`, `ie_rot_matches(preds, truths, shift)`, `ie_loo_needed(base_decided, loo_decided_flags)`, `ie_loo_count(base_decided, loo_decided_flags)`, `ie_query(w, n_asks, n_decided, n_walls, n_choices, n_probs, counts, pred_val, has_pred, truth_val, has_wall)`, `ie_dispatch(w, gate_args, counts, score_args)`.

#### #36 `src/unified/im_rule_induce.hny` (195 lines, 105 symbols)
- **Centered-residue modular arithmetic (`mod 1,000,003`):** `ir_modp(x)`, `ir_center(x)`, `ir_is_small(x)`, `ir_addp(a, b)`, `ir_subp(a, b)`, `ir_mulp(a, b)`, `ir_powp(base, exp)`, `ir_invp(a)`, `ir_divp(a, b)`.
- **4-form rule induction, adjudication & `.hny` emitter:** `ir_fit_f1(seq)` ($a + d(n-1)$), `ir_fit_f2(seq)` (quadratic), `ir_fit_f3(seq)` ($p s_{n-1} + q$), `ir_fit_f4(seq)` ($p s_{n-1} + r s_{n-2}$), `ir_induce_all(seq)`, `ir_adjudicate(seq)`, `ir_standing(seq)` (`"lean"`/`"even"`/`"none"`), `ir_next_val(seq)`, `ir_emit_form_hny(form_id, seq)`, `ir_standing_deva(st)`, `ir_standing_iast(st)`, `ir_query(w, seq)`.

#### #37 `src/unified/im_plant_measure.hny` (220 lines, 96 symbols)
- **6-axis semantic fidelity holding (`HE-HLD-01`, `HE-JON-02`, `HE-RJW-01`):** `im_fidelity_vec(said, kept, lost, brought, open, turned, reworded)`, `im_fidelity_holding(said, kept, lost, brought, open, turned, reworded)`, `im_fidelity_dist(h)`, `im_fidelity_amount(h)`, `im_fidelity_exact(said, kept, lost, brought, open, turned, reworded)`, `im_fidelity_verdict(said, kept, lost, brought, open, turned, reworded)`, `im_kept_said_clock(kept, said)`, `im_kept_said_agree(kept, said)`.
- **Order-invariant set distance & `HE-OLN-01` alignment:** `im_set_apart(a, b)`, `im_reverse_list(xs)`, `im_turn_clauses(cs, sep)`, `im_lines_apart(t1, t2)`, `im_skt_set_apart(words_a, words_b)`, `im_bag_hash(words)`, `im_commute_shadow(words, neg_parity)`, `im_order_sig(left_words, right_words)`, `im_order_shadow_same(l1, r1, l2, r2)`, `im_order_strict(l1, r1, l2, r2)`, `im_order_audit(l1, r1, l2, r2)`, `im_seq_same(a, b)`, `im_query(w, h, wa, wb, l1, r1, l2, r2)`.

#### #38 `src/unified/im_memory_near.hny` (227 lines, 111 symbols)
- **MEM3 firewall crystal & MEM2 tick coordinates (`HE-TIM-02`):** `in_firewall_width(n_blocks)`, `in_firewall_is_wall_col(idx)`, `in_firewall_col_at(idx, clk_block)`, `in_firewall_block_of(idx)`, `in_firewall_cols(n_blocks, clk_block)`, `in_firewall_isolated(col_a, col_b)`, `in_tick_encode(v, t, mod_p)`, `in_tick_read(f, t, mod_p)`, `in_tick_diff(v1, v2, t, mod_p)`, `in_tick_invariant(v1, v2, t, mod_p)`.
- **Circular modular proximity (`samīpe` / `समीपे`):** `in_mod_dist(a, b, p)`, `in_samipe_mask(vals, target, radius, p)`, `in_samipe_count(vals, target, radius, p)`, `in_samipe_ring_mask(vals, target, exact_d, p)`, `in_samipe_ring(vals, target, radius, p)`, `in_nearest_idx(vals, target, p)`.
- **7-bit Pāṇinian phonetic kinship & Sanskrit stemmer:** `in_phon_class(s)`, `in_phon_sig(t)`, `in_phon_counts(t)`, `in_phon_kin(t)`, `in_phon_kin_shared(m1, m2)`, `in_phon_near(t1, t2)`, `in_skt_stem(w)`, `in_dispatch(w, a, b, p, t1, t2, name)`, `in_dispatch_count(w, vals, target, radius, p, t1, t2, name)`, `in_query_num(w, a, b, p, t1, t2, name)`.

---

## 6. 12 Verified Sanskrit Examples (`examples/01..12`)

All 12 examples pass `./honeyspeak_gate.sh <file> --assert-pass` (`ADMITTED`, `--orders 12` invariant):

| Example | Layers | Demonstrates |
|---|---|---|
| `examples/01_grammar_vkvak.hny` | 1–3 | `vkvak`, `jn`, `paricaya_any` (Deva == IAST) |
| `examples/02_panini_sutras.hny` | 3 | `vkr`, `vstep`, `vklw` (6.1.77 *iko yaṇ aci*, 6.1.87 *ād guṇaḥ*) |
| `examples/03_scene_film_2d.hny` | 4–5b | `scene_seq`, `scene_seq_check`, `film_state` (2-shot *ktvā* gerund) |
| `examples/04_tour_world_3d.hny` | 4–5c | `tu_all`, `tour3d_world`, `tour3d_state` (3D existential camera tour) |
| `examples/05_native_quasicrystal.hny` | 6a/6d | `nf_blk_rank`, `nf_blk_rotations`, `nc_scene_standing` |
| `examples/06_honeyapi_ganita.hny` | 7a–7b | `ag_ganita_holds_all`, `ao_family`, `ao_law1_perm_decided` |
| `examples/07_hx_pratyasa_csg.hny` | 8a/8d | `ht_dispatch_scalar`, `ht_expect_deva`, `hs_shape_id` (`गोलः`/`तरङ्गः`) |
| `examples/08_honeymem_ntt_curve_topk.hny` | 9a–9c | `mg_lay`, `mg_dispatch`, `mc_dispatch`, `mr_sthana_topk` |
| `examples/09_honeysound_meter_circuits.hny` | 10a–10d | `sd_anustubh_ok`, `ph_add420`, `bp_csv_audit3` |
| `examples/10_honeymind_search_tower.hny` | 11a–11b | `ip_sanskrit_find`, `ic_skt_next_sound`, `ic_dispatch` |
| `examples/11_honeymind_epistemic_induce.hny` | 11c–11e | `ie_dispatch`, `ir_query`, `im_order_audit` |
| `examples/12_honeymind_samipe_stem.hny` | 11f | `in_query_num`, `in_skt_stem`, `in_phon_near` (`समीपे`/`बन्धुत्वम्`) |
