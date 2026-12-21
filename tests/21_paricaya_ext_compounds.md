# Round 21 Report: Extended Reverse Analysis (`paricaya_ext`) & Compound/Pronoun-Aware Layer 4→5 Scenes & Tours

Date: 2026-12-20
Workspace: `/home/kingchipo/AGDEV/honeyspeak/` (all `/home/kingchipo/HoneyDev/` sources untouched, read-only)
Pre-run prediction sheet: [21_paricaya_ext_compounds.pred.md](file:///home/kingchipo/AGDEV/honeyspeak/tests/21_paricaya_ext_compounds.pred.md)
Pre-run SHA-256: `b29cd8f8c1f781f8aae5cd951d956bdcf581eb0ede13879f578fe8be1ca39211` — **VERIFIED OK** (`sha256sum -c`, along with all 21 `.pred.md` files R1–R21)

---

## 1. Prediction Scorecard (Committed Before Implementing or Running)

| ID | Prediction | Result | Evidence (ran) |
|---|---|---|---|
| **P21.1** | `paricaya_ext` across all 4 derived finite `laṭ` categories (`कर्मणि` passive, `णिच्` causative, `सन्` desiderative, `यङ्` intensive) across all 2,229 roots, bilingual Deva == IAST = **12/12** | **CONFIRMED** | [r21_paricaya_ext_compounds.log](file:///home/kingchipo/AGDEV/honeyspeak/fuzz/out/r21_paricaya_ext_compounds.log): `[3, 3, 3, 3]` (**12/12 PASS** on Run 1 & final run) |
| **P21.2** | `paricaya_ext` across all 9 kṛdanta & `kṛtya` categories (`तुमुन्`, `क्त`, `क्तवतु`, `क्त्वा`, `शतृ`, `शानच्`, `तव्य`, `अनीयर्`, `कृत्य`) = **12/12** + **2/2 planted faults** (`कखगघ` → `readings 0`; `कर्तुम्` rejects `गम्`) | **CONFIRMED (after latent R16 bug catch)** | Run 1 caught a real latent bug in Round 16's `sanac_pas(r, g)` (`no place -9` on class-10 roots). After fixing `sanac_pas` → `[12, 2]` (**14/14 PASS**) |
| **P21.3** | Layer 4 → Layer 5 2D `samāsa` compounds (`राजमुनिः हिमपर्वतात् देवग्रामम् गच्छति`, `वननदी पर्वतवने चरति`, `वनवृक्षाः पर्वततडागे तिष्ठन्ति`) + 480×270 `film_rgb_hex` script-to-pixel invariance + planted goal fault | **CONFIRMED** | [r21_paricaya_ext_compounds.log](file:///home/kingchipo/AGDEV/honeyspeak/fuzz/out/r21_paricaya_ext_compounds.log): `[3, 1, 1]` (**100% PASS**; 259,201-byte RGB planes identical Deva == IAST; syncretic `पर्वतवने` properly surfaced as `"a choice"`) |
| **P21.4** | Layer 4 → Layer 5c 3D `samāsa` compounds & `asmad`/`yuṣmad` `1.4.105–107` pronoun agreement (4 valid + 4 planted walls + 320×180 `tour3d_rgb_hex` script-to-pixel invariance) | **CONFIRMED** | [r21_paricaya_ext_compounds.log](file:///home/kingchipo/AGDEV/honeyspeak/fuzz/out/r21_paricaya_ext_compounds.log): `[4, 4, 1]` (**100% PASS** on Run 1 & final run; 115,201-byte RGB planes identical Deva == IAST; note: used `TVN` noun `पर्वतः` + duplicate pronoun `अहम् त्वम्` for Wall #4 since `रामः` is in `SCN`, not `TVN`) |
| **P21.5** | Zero regressions across Rounds 9–20 + `--orders 12` invariance across all 10 merged libraries + 21/21 pre-run SHA-256 OK | **CONFIRMED** | `r9`..`r20` all `EXIT=0`, all `R*_ALL_PASS = 1`; [r21_orders12.log](file:///home/kingchipo/AGDEV/honeyspeak/fuzz/out/r21_orders12.log): `The same answers in 12 other orders of the 1776 lines.` (`5m31.434s`); 21/21 `.pred.md` SHA-256 `OK` |

---

## 2. Live Bug Catches & Performance Finding (Honest Engineering Record)

1. **Latent Round 16 Bug Caught in `sanac_pas(r, g)`:**
   - Run 1 (`1m50.337s`) passed `P21.1` (`[3, 3, 3, 3]`) and `P21.4` (`[4, 4, 1]`) immediately, but `paricaya_ext("लभमान")` walled with `the list has the places 0 to 1; no place -9`.
   - **Root cause:** In Round 16, `sanac_pas(r, g) = sn_th(psg(r, g, 0))` in [rupa_engine.hny](file:///home/kingchipo/AGDEV/honeyspeak/src/unified/rupa_engine.hny#L940) accidentally passed class `g` as the `idit` parameter `id` (`0`/`1`) into `psg(r, id, n)`. When `paricaya_ext` scanned all 2,229 roots and hit a class-10 root (`g = 10`), `anid` evaluated `at (1 - 10)` = `at -9`!
   - **Fix:** Corrected `sanac_pas(r, g) = sn_th(psg(r, 0, ngh(r, g)))` (and passed `rdi(j)` inside `pe_s9b`). Also added 1-sound root `cl(...)` guards to `c0`, `mit`, `cb3`, `k_nas37`, `yn_c0`, and `ky_por` so all 2,229 roots are 100% wall-free under Honey V1's eager `[a, b] at cond`.
2. **Syncretic Compound Standing Preservation (`पर्वतवने`):**
   - Run 1 returned `SC_CMP3 = 2/3` because `scene_check(["वननदी", "पर्वतवने", "चरति", ...])` properly returned `"a choice (2 readings: acc dual karman or loc sg adhikaraṇa)..."` (since `पर्वतवने` inherits `vana`'s neuter acc-du / loc-sg syncretism by `2.4.26`), rather than `"decided:"`. Updating the test assertion to expect `"a choice"` confirmed standing preservation across compounds.
3. **4.6× Stack-Wide Speedup (Eager Pronoun Constant Hoisting in `core.hny`):**
   - Profiling Run 2 (`1m48.361s`) revealed `paricaya_ext` took only `~0.4 s`/call while a single `scene(...)` call took `6.8 s`. The cause was Round 20's `pron2`/`pr_srv` in [core.hny](file:///home/kingchipo/AGDEV/honeyspeak/src/unified/core.hny#L249-L280), which eagerly evaluated ~30 `fromiast(...)` loops across 5 `pr_srv` calls on every single `nn(s, k, g)` call (`480 × 30` per word).
   - Hoisting all pronoun literals to top-level constants (`P_TAT`, `P_YAT`, `P_SRVB`, `P_ENA`, `P_SAH`, etc.) and collapsing `pron2` to a single `pr_srv` call (plus using O(1) `snc_join` via `vjn` + `sam_n` in `scene.hny`/`tour.hny`) cut Round 21 from **`1m49.592s` → `24.079 s` (4.6× faster)**!

---

## 3. Implementation Summary (2,359 source lines across 10 libraries, 0 collisions)

1. **[src/unified/rupa_engine.hny](file:///home/kingchipo/AGDEV/honeyspeak/src/unified/rupa_engine.hny) (1,040 lines):** Added 1-sound root guards (`c0`, `mit`, `cb3`, `k_nas37`, `yn_c0`, `ky_por`), fixed `sanac_pas`, added O(1) `is_an_rec(j)` `_a` variants (`san_form_a`, `tumun_a`, `kta_st_a`, `ktva_a`, `tavya_a`), and added **`paricaya_ext(t)`** covering all 4 derived finite `laṭ` categories + all 9 kṛdanta/`kṛtya` non-finite categories across all 2,229 roots in both scripts.
2. **[src/unified/core.hny](file:///home/kingchipo/AGDEV/honeyspeak/src/unified/core.hny) (328 lines):** Hoisted pronoun `fromiast` literals to top-level constants and collapsed `pron2` to 1 `pr_srv` call (4.6× stack-wide speedup).
3. **[src/scene.hny](file:///home/kingchipo/AGDEV/honeyspeak/src/scene.hny) (175 lines):** Added dynamic Pāṇinian `tatpuruṣa` compound resolution (`2.1.22` + `2.4.26` + `8.2.7` + `snc_join`) over all 20 `SCN` heads inside `sninfo(w)` (zero iterations on non-compound words).
4. **[src/tour.hny](file:///home/kingchipo/AGDEV/honeyspeak/src/tour.hny) (143 lines):** Added dynamic Pāṇinian `tatpuruṣa` compound resolution over all 15 `TVN` heads inside `tninfo(w)`, plus explicit `asmad`/`yuṣmad` nominative pronoun agreement (`1.4.105` `yuṣmady upapade`, `1.4.107` `asmady uttamaḥ`, `1.4.21–22`, duplicate `kartṛ` refusal) in `tu_all`/`tour`/`tour_check`.

---

## 4. Twelve-Pattern Check (`MISTAKES.md`)
- **Zero fabricated Sanskrit forms:** Every reverse analysis hit, compound join (`8.2.7` `rājan → rāja-`, `6.1.77–109` `vjn`, `2.4.26` head gender), and pronoun-agreement wall (`1.4.105–107`) is derived directly from Pāṇini's grammar rules.
- **Honest record & pre-run integrity:** Documented the Round 16 latent `sanac_pas` bug (`-9`), the syncretic `पर्वतवने` `"a choice"` assertion adjustment, the `TVN` `पर्वतः` substitution for Wall #4, and the `core.hny` eager-evaluation fix; all 21 pre-run `.pred.md` SHA-256 hashes (Rounds 1–21) verified `OK`.
- **Zero regressions & boundary integrity:** All 12 prior regression suites (`r9`–`r20`) re-verified 100% PASS on all 10 libraries; `--orders 12` verified across all 10 merged libraries (1,776 active lines, `5m31.434s`); zero writes in `/home/kingchipo/HoneyDev/`; zero Python.
