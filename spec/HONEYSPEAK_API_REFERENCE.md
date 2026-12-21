# HoneySpeak v1.0 — Complete 38-Library API Reference (Auto-Generated from Source)

- **Generated:** 2026-12-20 (pure bash/awk extraction directly from the 38 verified `.hny` files; zero Python)
- **Unified Stack:** 38 collision-free libraries across 11 layers (`7,704` source lines, `0` duplicate top-level symbols)
- **Runtime:** Stock Honey Lang 2 (`~/bin/hny 1.0.0`)

## Summary Table

| # | Library | Layer | Lines | Top-Level Symbols |
|---:|---|---|---:|---:|
| 1 | `src/unified/core.hny` | 1-2: Varṇamālā, Sandhi, Nouns, Pronouns, Numerals, Samāsa, Taddhita | 335 | 285 |
| 2 | `src/unified/sandhi_tools.hny` | 1-2: Sandhi Decompile, Padapāṭha, Parse3 | 134 | 119 |
| 3 | `src/unified/rupa_engine.hny` | 2: 2,229-Root Dhātupāṭha, 10 Classes, 10 Lakāras, Kṛdanta/Kṛtya, Paricaya | 1044 | 689 |
| 4 | `src/vcheck.hny` | 2-3: Sūtra & Form Verification | 80 | 47 |
| 5 | `src/speak.hny` | 3: Bilingual vkvak Builder & Pāṇinian Sūtra Compiler | 220 | 190 |
| 6 | `src/scene.hny` | 4: 2D Kāraka Scene Discourse & Gerund Chaining | 200 | 144 |
| 7 | `src/tour.hny` | 4: 3D Kāraka Tour Discourse & Paricaya Vakya | 200 | 138 |
| 8 | `src/unified/gfx.hny` | 5: Pure-Arithmetic Graphics Primitives | 53 | 45 |
| 9 | `src/unified/film.hny` | 5: 480×270 2D Film Renderer | 97 | 78 |
| 10 | `src/unified/tour3d.hny` | 5: 320×180 3D Perspective Ray-Marcher | 119 | 75 |
| 11 | `src/unified/native_crystal.hny` | 6: Native Honey V1 Crystals, Standings & SVG | 164 | 98 |
| 12 | `src/unified/native_media.hny` | 6: Binary P6 PPM, HD 640×360 & SHA-256 Digest | 85 | 46 |
| 13 | `src/unified/native_sound_agent.hny` | 6: Acoustic Sthāna/Chandas WAV & Agent Carry/Talk | 163 | 103 |
| 14 | `src/unified/native_frontier.hny` | 6: Flow/Next Learning, Quasicrystals & Full 1080p PPM | 107 | 62 |
| 15 | `src/unified/native_physics.hny` | 6: Icosahedral Waves, Leech Rounding, Fluid Silent & 1080p Clip | 88 | 46 |
| 16 | `src/unified/api_object_closure.hny` | 7: Honey Object & 10 Laws of a Closure (HE-RTR-01) | 136 | 85 |
| 17 | `src/unified/api_ganita_proofs.hny` | 7: Modular Solvers, 8 Universal Proofs & p-adic Gaṇita | 191 | 125 |
| 18 | `src/unified/api_algebra_dynamics.hny` | 7: Cyclotomic Gluing, Holonomy, Harper/Hall & Dynamics | 246 | 149 |
| 19 | `src/unified/api_primes_spectral.hny` | 7: Zero-Loop Primes, Mirror-Meeting & High-Machine Spectral | 148 | 93 |
| 20 | `src/unified/api_panini_discover.hny` | 7: Varṇamālā 6-Axis Metric, Mora Ledger & 8.2.1 Order | 280 | 152 |
| 21 | `src/unified/api_panini_compile.hny` | 7: 294 Śiva Sūtra Classes & Vowel-Fusion Maximality | 241 | 126 |
| 22 | `src/unified/hx_trust_laws.hny` | 8: N-1 Witness Trust, Drift, Seal Laws & Pratyāśā | 216 | 105 |
| 23 | `src/unified/hx_movers_exact.hny` | 8: Exact Rational/Trig, O(1) Jump Movers, Meet & Convergents | 227 | 140 |
| 24 | `src/unified/hx_crystal_memory.hny` | 8: Multi-Region Crystal Memory, Spare, Symmetric Walls & Tower | 153 | 71 |
| 25 | `src/unified/hx_solids_waves.hny` | 8: Exact 3D CSG Solids, O(1) Waves & Reference Printer | 162 | 89 |
| 26 | `src/unified/mem_geom_ntt.hny` | 9: Geometric RAM, Turn-Keys, CRT Isolation, Halving NTT & Fermat | 165 | 95 |
| 27 | `src/unified/mem_curve_interval.hny` | 9: Digit-Product Interval Curves, 2-Stage Escalation & HE-SIL-35 | 212 | 131 |
| 28 | `src/unified/mem_rank_plan.hny` | 9: Sort-Free Ring-Product Top-K & Sanskrit Sthāna Ranker | 139 | 60 |
| 29 | `src/unified/snd_pcm_dict.hny` | 10: Pure-Honey PCM WAV, Sound Dictionary & Anuṣṭubh Meter | 245 | 119 |
| 30 | `src/unified/lt_engine_clocks.hny` | 10: Linear-Light Jumps, day(p), Text-Clock Diff & Affine Scan | 172 | 95 |
| 31 | `src/unified/pc_light_circuits.hny` | 10: Multi-Clock Phase Calculator, Tropical & Optical Circuits | 214 | 102 |
| 32 | `src/unified/bp_save_audit.hny` | 10: Stage-2 64-Bit GF(2)/CSP & 3-Closure CSV/TSV Auditor | 232 | 117 |
| 33 | `src/unified/im_plane_search.hny` | 11: HPLANE Plane Jump Search, 1-Product Prefix Sums & 64-Bit Tree | 215 | 109 |
| 34 | `src/unified/im_context_tower.hny` | 11: 256-Adic Context Tower & Salience Past Rest | 152 | 72 |
| 35 | `src/unified/im_flow_epistemic.hny` | 11: Flow-Half Gate (Law L1), HORDER1 Holdings, Rest & Scoring | 227 | 95 |
| 36 | `src/unified/im_rule_induce.hny` | 11: 4-Form Modular Rule Induction & Consensus Adjudicator | 195 | 105 |
| 37 | `src/unified/im_plant_measure.hny` | 11: 6-Axis Semantic Fidelity & HE-OLN-01 Clause Alignment | 220 | 96 |
| 38 | `src/unified/im_memory_near.hny` | 11: MEM3 Firewall Crystals, samīpe Proximity, Kinship & Stemmer | 227 | 111 |
| **Total** | **38 Unified Libraries** | **11 Layers (0 Collisions)** | **7704** | **4607** |
