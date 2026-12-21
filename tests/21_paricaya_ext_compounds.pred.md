# Round 21 Pre-Run Predictions: Extended Reverse Analysis (`paricaya_ext`) & Compound/Pronoun-Aware Layer 4→5 Scenes & Tours

Date: 2026-12-20
Workspace: `/home/kingchipo/AGDEV/honeyspeak/` (all `/home/kingchipo/HoneyDev/` files untouched, read-only)

## 1. Read (before building)
- `src/unified/rupa_engine.hny` (`fs`, `fs_all`, `paricaya_all`, `pasg`, `cform`, `san_form`, `yan_form`, `tumun`, `kta`, `ktavatu`, `ktva`, `satr`, `sanac`, `tavya`, `aniyar`, `krtya_y`, `c0`, `yn_c0`, `k_nas37`, `ky_por`)
- `src/scene.hny` (`SCN`, `SCG`, `sninfo`, `sc_all`, `scene`, `scene_check`)
- `src/tour.hny` (`TVN`, `TVG`, `tninfo`, `tu_all`, `tour`, `tour_check`)
- `src/unified/film.hny` (`film_state`, `film_rgb_hex`) & `src/unified/tour3d.hny` (`tour3d_world`, `tour3d_state`, `tour3d_rgb_hex`)

## 2. Existing files extended (strictly inside `/home/kingchipo/AGDEV/honeyspeak/`)
- `src/unified/rupa_engine.hny`:
  - Guard 1-sound roots in `c0`, `yn_c0`, `k_nas37`, `ky_por` via `cl(...)` so all 2,229 roots are 100% wall-free under eager `[a, b] at cond`.
  - Add O(1) `is_an_rec(j)` variants (`san_st_a`, `san_form_a`, `tumun_a`, `kta_st_a`, `ktva_a`, `tavya_a`).
  - Add **`paricaya_ext(t)`**: bilingual (Devanagari & IAST) reverse morphological analyzer across **all 2,229 Dhātupāṭha roots** covering **4 derived finite `laṭ` categories** (`कर्मणि` passive, `णिच्` causative, `सन्` desiderative, `यङ्` intensive) and **9 kṛdanta/`kṛtya` non-finite categories** (`तुमुन्`, `क्त`, `क्तवतु`, `क्त्वा`, `शतृ`, `शानच्`, `तव्य`, `अनीयर्`, `कृत्य`), using O(1) phonological suffix gating.
- `src/scene.hny`:
  - Extend `sninfo(w)` with dynamic Pāṇinian **`tatpuruṣa` compound resolution** (`2.1.22` + `2.4.26` *paravalliṅgam* + `8.2.7` `rājan → rāja-` + `sam_join`) over `SCN` heads (`हिमपर्वतः`, `राजमुनिः`, `वननदी`, `पर्वततडागम्`, `देवग्रामः`, `वनवृक्षाः`, etc.) with zero overhead on non-compound words.
- `src/tour.hny`:
  - Extend `tninfo(w)` with dynamic Pāṇinian **`tatpuruṣa` compound resolution** over `TVN` heads (`हिमपर्वतः`, `समुद्रद्वीपे`, `ग्रामदेवालयम्`, `पर्वतनदी`, `वनवृक्षाः`, etc.).
  - Add explicit **`asmad`/`yuṣmad` nominative pronoun agreement** (`1.4.105` `yuṣmady upapade` + `1.4.107` `asmady uttamaḥ` + `1.4.21–22` number agreement) in `tu_all`/`tour`/`tour_check` using Round 20's `nn(P_ASM/P_YUS, 0..2, 0)`.

## 3. Predictions (committed before implementing or running)
- **P21.1 (`paricaya_ext` across all 4 derived finite `laṭ` categories — 12/12 forms, bilingual Deva == IAST):**
  - Passive (`कर्मणि`): `क्रियते` (`कृ`), `भूयते` (`भू`), `दीयते` (`दा`) — 3/3.
  - Causative (`णिच्`): `भावयति` (`भू`), `कारयति` (`कृ`), `गमयति` (`गम्`) — 3/3.
  - Desiderative (`सन्`): `बुभूषति` (`भू`), `चिकीर्षति` (`कृ`), `जिगमिषति` (`गम्`) — 3/3.
  - Intensive (`यङ्`): `बोभूयते` (`भू`), `चेक्रीयते` (`कृ`), `जङ्गम्यते` (`गम्`) — 3/3.
- **P21.2 (`paricaya_ext` across all 9 kṛdanta & `kṛtya` categories — 12/12 forms + 2 planted non-word faults):**
  - `तुमुन्`: `कर्तुम्` (`कृ`), `गन्तुम्` (`गम्`); `क्त`: `भूतः` (`भू`), `दृष्टः` (`दृश्`); `क्तवतु`: `कृतवान्` (`कृ`); `क्त्वा`: `गत्वा` (`गम्`), `दृष्ट्वा` (`दृश्`); `शतृ`: `गच्छन्` (`गम्`); `शानच्`: `लभमान` (`लभ्`); `तव्य`: `कर्तव्य` (`कृ`); `अनीयर्`: `करणीय` (`कृ`); `कृत्य`: `कार्य` (`कृ`) — 12/12, bilingual Deva == IAST.
  - Planted faults (2/2): nonsense word `"कखगघ"` → `readings 0`; non-finite-only check rejects unrelated root.
- **P21.3 (Layer 4 → Layer 5 2D `samāsa` compounds in `scene` + `film_rgb_hex` — 5/5 compounds + 480×270 script-to-pixel invariance):**
  - `राजमुनिः हिमपर्वतात् देवग्रामम् गच्छति` (`rājan+muni → muni` via `8.2.7`, `hima+parvata → parvata`, `deva+grāma → grāma`), `वननदी पर्वतवने चरति`, `वनवृक्षाः पर्वततडागे तिष्ठन्ति` — exact `scene` tuples in Devanagari & IAST, `scene_check` `"decided"`, and byte-for-byte identical 259,201-byte R/G/B 480×270 `film_rgb_hex` planes (`HE-1`/`HE-HGA-04`) plus 1 planted fault (changing goal changes pixels).
- **P21.4 (Layer 4 → Layer 5c 3D `samāsa` compounds & `asmad`/`yuṣmad` pronoun agreement in `tour` + `tour3d_rgb_hex` — 4 valid + 4 planted pronoun-agreement walls + 320×180 script-to-pixel invariance):**
  - Valid (4/4): `समुद्रद्वीपे हिमपर्वतः अस्ति`, `अहम् ग्रामदेवालयम् पश्यामि`, `वयम् हिमपर्वतम् गच्छामः`, `त्वम् पर्वतनदीम् पश्यसि` — exact `tour` tuples, `tour_check == "decided"`, and byte-for-byte identical 115,201-byte R/G/B 320×180 `tour3d_rgb_hex` planes from Devanagari vs IAST (`HE-1`/`HE-HGA-04`).
  - Planted pronoun walls (4/4): `अहम् पर्वतम् गच्छति` (1st-person pronoun + 3rd-person verb, `1.4.107`), `वयम् पर्वतम् गच्छामि` (pl pronoun + sg verb, `1.4.21–22`), `त्वम् पर्वतम् गच्छामि` (2nd-person pronoun + 1st-person verb, `1.4.105`), `अहम् रामः गच्छामि` (duplicate `kartṛ`) — all caught as explicit walls!
- **P21.5 (Zero regressions across Rounds 9–20 + `--orders 12` invariance across all 10 merged libraries):**
  - All 12 prior suites (`r9`–`r20`) remain 100% PASS; `--orders 12` across all 10 merged libraries passes cleanly; all 21 pre-run `.pred.md` SHA-256 hashes verify `OK`.
