# HoneySpeak Discovery Fuzz — Checklist Record

Date: 2026-12-20
Workspace: `/home/kingchipo/AGDEV/honeyspeak/`
Read-only boundary: `/home/kingchipo/HoneyDev/` (zero writes performed; all library joins read-only).

## 1. Deliverables Verified
- [x] **Honey V1 fuzz generators, oracles & master tally (zero Python in project code):**
  - `fuzz/fuzz.sh` (shell runner only)
  - `fuzz/planted_fault_sounds.hny`, `fuzz/planted_fault_rupa.hny` (Phase 0 baselines)
  - `fuzz/r1_sounds.hny`, `fuzz/r1_rupa_scripts.hny`, `fuzz/r1_rupa_wall.hny`, `fuzz/r1_rupa_pairs.hny` (Round 1)
  - `fuzz/r2_verbs_targeted.hny`, `fuzz/r2_verbs_vcheck.hny`, `fuzz/r2_sounds_morph.hny`, `fuzz/r2_unbuilt.hny` (Round 2)
  - `fuzz/r3_sandhi_undo.hny`, `fuzz/r3_trunc_probe.hny`, `fuzz/r3_wl64.hny` (Round 3)
  - `fuzz/r4_speak.hny`, `fuzz/r4_speak_walls.hny` (Round 4)
  - `fuzz/r5_parse3.hny`, `fuzz/r5_parse3_walls.hny`, `fuzz/r5_scene_tour.hny`, `fuzz/r5_scene_walls.hny` (Round 5)
  - `fuzz/tally.hny` (Honey V1 master tally → `fuzz/out/master_tally.log`)
- [x] **All logs kept in `fuzz/out/*.log`**
- [x] **Five round sheets with immutable SHA-256 pre-run predictions, honest After (including 2 failed predictions reported openly: P1.2, P2.3), and 12-pattern checks:**
  - `tests/01_sounds_roundtrip.pred.md` (`.sha256` verified OK) + `tests/01_sounds_roundtrip.md`
  - `tests/02_forms_cross_oracle.pred.md` (`.sha256` verified OK) + `tests/02_forms_cross_oracle.md`
  - `tests/03_sandhi_undo.pred.md` (`.sha256` verified OK) + `tests/03_sandhi_undo.md`
  - `tests/04_programs_speak.pred.md` (`.sha256` verified OK) + `tests/04_programs_speak.md`
  - `tests/05_scenes_tours.pred.md` (`.sha256` verified OK) + `tests/05_scenes_tours.md`
- [x] **Consolidated Findings Register:** `spec/FINDINGS.md` (26 findings: 22 faults, 2 Choices, 2 undefined/Choice)
- [x] **HoneySpeak Language Definition + Plain-English Next List:** `spec/HONEYSPEAK_SPEC.md`
- [x] **Order invariance verified (`--orders 12`)** across Rounds 1, 3, 4, and 5.

## 2. Constraints & Boundaries Check
- Zero writes to `/home/kingchipo/HoneyDev/` (read-only joins only; no write-side `honey_say`/`honey_keep`/`memory` calls).
- Zero Python in any HoneySpeak fuzz generator, oracle, or tally.
- Every Devanagari/IAST form tested was either generated directly from the varṇamālā / Dhātupāṭha / grammar rules or copied from `honeymcp/post/RULE.md` / `HONEYSPEAK_REVIEW.md`.
- Failed predictions (P1.2 random-64 IAST hit rate; P2.3 `vreal("dāyate")`) reported honestly without altering pre-run prediction files.
