# Round 22 Pre-Run Predictions: Unified Bilingual Reverse Analyzer (`paricaya_any`) & Numeral-Quantified Layer 4→5 Rendering

Date: 2026-12-20
Workspace: `/home/kingchipo/AGDEV/honeyspeak/` (all `/home/kingchipo/HoneyDev/` files untouched, read-only)

## 1. Read (before building)
- `src/unified/core.hny` (`pron`, `nn`, `numeral`, `NM_*`, `P_*`)
- `src/unified/sandhi_tools.hny` (`whatis`, `analyze`, `LXN`)
- `src/unified/rupa_engine.hny` (`paricaya_all`, `paricaya_ext`, `pa_go`, `pe_go`)
- `src/scene.hny` (`SCN`, `SCG`, `sc_all`, `scene`, `scene_check`)
- `src/tour.hny` (`TVN`, `TVG`, `tu_all`, `tour`, `tour_check`)
- `src/unified/film.hny` (`fl_onrama`, `fl_onhead`, `fl_onswan`, `fl_onbeak`, `film_state`, `film_rgb_hex`)
- `src/unified/tour3d.hny` (`tour3d_world`, `t3_inhouse`, `t3_intree`, `tour3d_state`, `tour3d_rgb_hex`)

## 2. Existing files extended (strictly inside `/home/kingchipo/AGDEV/honeyspeak/`)
- `src/unified/core.hny`: Hoist numeral `fromiast(...)` literals (`NM_DVE`, `NM_TRIN`, `NM_CATN`, `NM_PANC`, `NM_SAPT`, `NM_NAV`, `NM_DAS`) to top-level constants.
- `src/unified/rupa_engine.hny`: Factor `pa_hits(f)` / `pa_fmt_body(h)` and `pe_hits(f)` / `pe_fmt_body(h)` cleanly from `paricaya_all` and `paricaya_ext`.
- `src/scene.hny`: Add O(1) nominative cardinal numeral recognition (`1..10`) with Pāṇinian number & gender agreement (`1.4.21–22`, `1.2.51`) in `sc_all`/`scene`/`scene_check`, setting `S at 1` (`kn`) = `val - 1` (`0..9`) and refusing mismatched/duplicate numerals with an explicit wall.
- `src/tour.hny`:
  - Add nominative cardinal numeral recognition (`1..10`) with Pāṇinian number & gender agreement (`1.4.21–22`, `1.2.51`) in `tu_all`/`tour`/`tour_check`, setting `T at 1` (`actor_num`) = `val - 1`.
  - Add **`paricaya_any(t)`**: single unified bilingual (Devanagari & IAST) reverse analyzer combining finite 10-lakāra verbs (`pa_hits`), derived/kṛdanta/`kṛtya` (`pe_hits`), all 8 `sarvanāman` pronouns, all 10 `saṃkhyā` cardinal numerals, 32+ core vowel & consonant-stem nouns, and dynamic `tatpuruṣa` compounds!
- `src/unified/film.hny`: Extend `fl_onrama`, `fl_onhead`, `fl_onswan`, `fl_onbeak` (pure whole-number arithmetic inside `after 1`) to render **4 actors** (`kn >= 3`) and **5 actors** (`kn >= 4`) while remaining byte-for-byte identical for `kn <= 2`.
- `src/unified/tour3d.hny`: Extend `tour3d_world`, `t3_inhouse`, and `t3_intree` so `kn >= 3` on `gṛha`/`grāma` adds a 4th 3D village house (`wvil = 2`) and `kn >= 3` on `vṛkṣa`/`vana` expands the 3D forest canopy (`wtree = 2`), while remaining byte-for-byte identical for `kn <= 2`.

## 3. Predictions (committed before implementing or running)
- **P22.1 (`paricaya_any(t)` unified bilingual reverse analysis across ALL 7 grammatical strata — 10/10 forms, Deva == IAST + 1 planted non-word):**
  - Finite 10-lakāra: `बभूव` (`भू` + `लिट्`), `अकार्षीत्` (`कृ` + `लुङ्`) — 2/2.
  - Derived finite: `चिकीर्षति` (`कृ` + `सन्`), `बोभूयते` (`भू` + `यङ्`) — 2/2.
  - Non-finite kṛdanta/`kṛtya`: `कर्तुम्` (`कृ` + `तुमुन्`), `करणीय` (`कृ` + `अनीयर्`) — 2/2.
  - Pronoun (`सर्वनाम`): `वयम्` (`अस्मद्` + `प्रथमा` + `बहुवचनम्`), `तस्यै` (`तद्` + `स्त्रीलिङ्गम्` + `चतुर्थी`) — 2/2.
  - Numeral (`संख्या`): `तिस्रः` (`3` + `स्त्रीलिङ्गम्`), `षड्भिः` (`6` + `तृतीया`) — 2/2.
  - Consonant noun & `samāsa` compound: `राज्ञा` (`राजन्` + `तृतीया`), `हिमपर्वतात्` (`हिम+पर्वत` + `समास` + `पञ्चमी`) — 2/2 (total 12/12 + planted `"कखगघ"` → `readings 0`!).
- **P22.2 (Numeral-quantified 2D `scene` + `film_rgb_hex` 480×270 — 5 valid + 4 planted numeral agreement walls + script-to-pixel invariance & count differentiation):**
  - Valid (5/5): `एकः हंसः सरः गच्छति` (`kn = 0`), `द्वौ हंसौ सरः गच्छतः` (`kn = 1`), `तिस्रः नद्यः समुद्रम् गच्छन्ति` (`kn = 2`), `चत्वारः मुनयः ग्रामम् गच्छन्ति` (`kn = 3`), `पञ्च हंसाः आकाशम् पतन्ति` (`kn = 4`) — exact `scene` tuples, Deva == IAST, `scene_check` `"decided:"`.
  - Planted agreement walls (4/4): `एकः हंसाः गच्छन्ति` (sg numeral + pl), `द्वौ हंसाः गच्छन्ति` (du numeral + pl), `त्रयः हंसः गच्छति` (pl numeral + sg), `तिस्रः मुनयः गच्छन्ति` (fem numeral + masc noun) — all caught as explicit walls!
  - Layer 5 2D 480×270 RGB: `चत्वारः मुनयः ग्रामम् गच्छन्ति` Deva == IAST byte-for-byte (259,201 bytes/channel), AND `3 sages != 4 sages` AND `4 swans != 5 swans` in rendered pixels!
- **P22.3 (Numeral-quantified 3D `tour` + `tour3d_rgb_hex` 320×180 — 3 valid + 3 planted walls + script-to-pixel invariance & 3D count differentiation):**
  - Valid (3/3): `द्वौ पर्वतौ स्तः` (`kn = 1`), `चत्वारि गृहाणि सन्ति` (`kn = 3`), `पञ्च वृक्षाः सन्ति` (`kn = 4`) — exact `tour` tuples, Deva == IAST, `tour_check == "decided"`.
  - Planted walls (3/3): `चत्वारः गृहाणि सन्ति` (masc 4 + neut noun), `द्वौ वृक्षाः सन्ति` (du 2 + pl), `त्रयः पर्वतः अस्ति` (pl 3 + sg) — all caught as explicit walls!
  - Layer 5c 3D 320×180 RGB: `चत्वारि गृहाणि सन्ति` + `पञ्च वृक्षाः सन्ति` Deva == IAST byte-for-byte (115,201 bytes/channel), AND differs in 3D pixels from unquantified/3-house `त्रीणि गृहाणि सन्ति` + `त्रयः वृक्षाः सन्ति`!
- **P22.4 (Zero regressions across Rounds 9–21 + `--orders 12` invariance across all 10 merged libraries + 22/22 pre-run SHA-256 OK):**
  - All 13 prior suites (`r9`–`r21`) remain 100% PASS; `--orders 12` across all 10 merged libraries passes cleanly; all 22 pre-run `.pred.md` SHA-256 hashes verify `OK`.
