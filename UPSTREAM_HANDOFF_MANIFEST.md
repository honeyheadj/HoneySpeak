# HoneySpeak v1.6.0 — Upstream Handoff Manifest

- **Date:** 2026-12-21
- **Source Staging Root:** `/home/kingchipo/AGDEV/honeyspeak/`
- **Read-Only Status:** Zero files inside `/home/kingchipo/HoneyDev/` have been created, edited, or deleted. This manifest lists every deliverable ready for founder-authorized review and upstream adoption (e.g., into `~/HoneyDev/honeymcp/post/` or `~/HoneyDev/honeyapi/runs/sanskrit/`).

---

## 1. Canonical 45-Library Collision-Free Unified Stack (`libs.list`, 12 Layers)
Single source of truth: [libs.list](file:///home/kingchipo/AGDEV/honeyspeak/libs.list) (`9,922` source lines, `5,870` top-level definitions, `0` collisions, `0` forbidden top-level statements in `#11–#45`, `--orders 12` verified across `5,963` active lines):
- **Layers 1–5 (`#1–#10`):** `core`, `sandhi_tools`, `rupa_engine`, `vcheck`, `speak`, `scene`, `tour`, `gfx`, `film`, `tour3d`.
- **Layer 6 (`#11–#15`):** `native_crystal`, `native_media`, `native_sound_agent`, `native_frontier`, `native_physics`.
- **Layer 7 (`#16–#21`):** `api_object_closure`, `api_ganita_proofs`, `api_algebra_dynamics`, `api_primes_spectral`, `api_panini_discover`, `api_panini_compile`.
- **Layer 8 (`#22–#25`):** `hx_trust_laws`, `hx_movers_exact`, `hx_crystal_memory`, `hx_solids_waves`.
- **Layer 9 (`#26–#28`):** `mem_geom_ntt`, `mem_curve_interval`, `mem_rank_plan`.
- **Layer 10 (`#29–#32`):** `snd_pcm_dict`, `lt_engine_clocks`, `pc_light_circuits`, `bp_save_audit`.
- **Layer 11 (`#33–#38`):** `im_plane_search`, `im_context_tower`, `im_flow_epistemic`, `im_rule_induce`, `im_plant_measure`, `im_memory_near`.
- **Layer 12 (`#39–#45`):** `world_physics` (+ coupled stream/vessel & rigid/oscillator/buoyancy mechanics), `world_pbr`, `world_scene_graph`, `world_camera` (+ ergonomic 3-arg `cm_look`/`cm_studio_cam`), `world_export` (+ typed builders, Sanskrit sentence-to-world compiler, unified N-node WGSL/GLSL/OpenUSD backends), `world_esfr` (4D-ESFR 1-call-site indirect WebGPU WGSL), `world_audio` (8-mode physics-coupled 16-bit PCM RIFF/WAVE).

## 2. Hardened CLI, Gate, Installer, Verification & Documentation
- `libs.list` — single canonical 45-library manifest sourced by `honeyspeak.sh`, `honeyspeak_gate.sh`, and `verify_all.sh`.
- `honeyspeak.sh` — interactive CLI & REPL (`ask`, `run`, `word`, `parse`, `sandhi`, `meter`, `next`, `stem`, `mat`, `wav`, `pour-wav`, `world-wav`, `film`, `shape`, `world`, `cam`, `export`, `esfr`, `render`, `video`, `play`, `validate-esfr`, `studio`, `libs`), prioritizing portable `~/bin/hny_gpu`.
- `honeyspeak_gate.sh` — hardened Law-L1 gate with `--orders 12`, `--pure-lib`, `--assert-pass`, strict `--assert-all`, and `--measure` (verified by `fuzz/test_gate.sh`: 7/7 PASS).
- `verify_all.sh` — consolidated verification runner (`--quick` and `--full`) covering all 45 libraries, skills linter, hardened gate suite, pre-run `.pred.sha256` coverage (`>= R42`), Examples `18..22`, native `hny_gpu validate`, and `world-wav` Deva == IAST parity.
- `install.sh` — non-destructive v1.6.0 installer (6 unified skills, `~/bin/honeyspeak`, `~/bin/honeyspeak-gate`, portable `~/bin/hny_gpu`, `.mcp.generated.json`, and `--verify`).
- `spec/HONEYSPEAK_SPEC.md` (`v1.6.0`), `spec/HONEYSPEAK_API_REFERENCE.md` (`v1.6.0`), `examples/01..22`, `tests/01..44` + immutable `.pred.md`/`.sha256` sheets, `mcp/graphify/` refreshed for all 45 libraries.

## 3. Standalone Patched Legacy Compatibility Files & Upstream `honeymcp/post/` Unification Plan
- `src/sounds.hny` & `src/rupa.hny` are preserved for drop-in compatibility with existing two-stack `honeymcp/post/` callers.
- **Proposed Upstream Unification Plan (awaiting founder's word before modifying `~/HoneyDev/`):**
  1. Promote patched `src/sounds.hny` and `src/rupa.hny` into `~/HoneyDev/honeymcp/post/` (keeping the 54-char post bridge contract intact while aligning `·` IAST separator, `fromany`, and wall guards).
  2. Move `src/{vcheck,speak,scene,tour}.hny` into `src/unified/` (updating `libs.list` in one place) and archive legacy standalone `src/{sounds,rupa}.hny` into `_to_delete/` once `honeymcp/post/` parity is confirmed by the `mcp` agent.
