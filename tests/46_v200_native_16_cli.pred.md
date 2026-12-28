# Round 46 Pre-Run Prediction Sheet — HoneySpeak v2.0.0 Full 16/16 Bare-Metal Native CLI Execution

**Sealed BEFORE modifying `honeyspeak.sh`, `VERSION`, `fuzz/test_cli.sh`, or compiling the 6 new native CLI ELFs.**

---

## 1. Objective & Scope

Upgrade **HoneySpeak** from `v1.9.0` (10/16 native CLI ELFs) to **`v2.0.0` (16/16 full bare-metal native CLI coverage)** powered by **HoneySpeakC `v1.1.0`** (`out/hsc_compile.elf` single-source 77-routine compiler + `out/hsc_treeshake.elf`), with **ZERO edits to the 46 unified `.hny` libraries** (`libs.list` unchanged, `0` collisions) and **ZERO Rust/C/Python/JS**:
- Add 6 new pre-compiled bare-metal Linux x86-64 ELFs to `honeyspeak.sh build-native [--verify]` and `HS_NATIVE=auto|1|0` dispatch:
  1. `out/hs_wav.elf` — Sanskrit 5-sthāna harmonic 16-bit PCM RIFF/WAVE synthesis (`sd_sanskrit_tone_wav`, exact 2-pass peak normalization).
  2. `out/hs_world_wav.elf` — All 8 bilingual Sanskrit physics-coupled world audio modes (`wa_world_wav`, modes `1..8` + `0` silence fallback).
  3. `out/hs_shape.elf` — 3D CSG solids & $O(1)$ clock-turn ocean waves (`hs_render_word_ppm`, `240×180` P6 PPM `129,615 B` + unknown shape `0 B`).
  4. `out/hs_world.elf` — Unified physics+PBR+shadow+reflection 3D world (`pm_render_world_ppm`, `240×180` P6 PPM `129,615 B`).
  5. `out/hs_cam.elf` — Cinema lens presets in both normal (`cm_render_world_ppm`) and 4-tap thin-lens `--dof` (`cm_render_dof_ppm`) modes (`129,615 B`).
  6. `out/hs_film.elf` — 2D Sanskrit animated film P6 PPM across all 3 resolutions: `--480p` (`480×270`, `388,815 B`), `--hd` (`640×360`, `691,215 B`), and `--1080p` (`1920×1080`, `6,220,817 B` via exact 4×4 block-row synthesis).

---

## 2. Falsifiable Pre-Run Predictions

| # | Prediction | Expected Outcome |
|---|---|---|
| P1 | **All 16/16 ELFs build cleanly in one command** | `./honeyspeak.sh build-native` outputs `HS_BUILD_NATIVE_OK: elfs=16/16` with all 16 executable ELF-64 binaries present in `out/` and `.src_stamp` stamped `v2.0.0:<sha256>`. |
| P2 | **100% byte-for-byte SHA-256 parity (`HS_NATIVE=1 == HS_NATIVE=0`) on all 16/16 targets** | `./honeyspeak.sh build-native --verify` prints `[EXACT]` for all 16 targets (`sandhi`, `meter`, `word`, `parse`, `export`, `esfr`, `stem`, `mat`, `next`, `pour_wav`, `wav`, `world_wav`, `shape`, `world`, `cam`, `film`) and finishes with `HS_BUILD_NATIVE_VERIFY_OK: elfs=16/16 bit_exact=1`. |
| P3 | **`wav` (`out/hs_wav.elf`) Deva == IAST == `HS_NATIVE=0`** | BG 1.1 (`2000` samples @ `8000 Hz`) yields `4,044 B` with exact SHA-256 `e95141361ae5b314a29ae399efbfd120c58c76eb5990e8238fb4bb6598c7138e`, matching both `Deva == IAST` and `HS_NATIVE=0`. |
| P4 | **`world-wav` (`out/hs_world_wav.elf`) all 8 modes + unknown fallback bit-exact** | All 8 bilingual Sanskrit modes (`जलनादः`, `पूरणस्वरः`, `प्रवाहध्वनिः`, `स्थिरमौनम्`, `आघातः`, `पवननादः`, `दोलननादः`, `समवायः`) in Deva & IAST plus unknown-mode silence match `HS_NATIVE=0` byte-for-byte (`cmp -s`). |
| P5 | **`shape` (`out/hs_shape.elf`) all 4 shapes + `t=10^9` wave + unknown `0 B` bit-exact** | `गोलः`/`golaḥ`, `घनाकृतिः`/`ghanākṛtiḥ`, `स्तम्भः`/`stambhaḥ`, `तरङ्गः`/`taraṅgaḥ` (incl. `t=1000000000`) each produce `129,615 B` bit-exact vs `HS_NATIVE=0`; unknown shape word produces `0 B` identical to `HS_NATIVE=0`. |
| P6 | **`world` (`out/hs_world.elf`) & `cam` (`out/hs_cam.elf`, normal + `--dof`) bit-exact** | `world "गोलः" "सुवर्णेन"` (`129,615 B`), `cam "चित्रपटः"` (`129,615 B`), and `cam "मध्यमः" --dof` (`129,615 B`) all match `HS_NATIVE=0` byte-for-byte (`cmp -s`) and satisfy `Deva == IAST`. |
| P7 | **`film` (`out/hs_film.elf`) all 3 resolutions (`--480p`, `--hd`, `--1080p`) + >8-word refusal** | `--480p` (`388,815 B`), `--hd` (`691,215 B`), and `--1080p` (`6,220,817 B`) all match `HS_NATIVE=0` byte-for-byte (`cmp -s`), with `Deva == IAST`; 9-word sentence refused with non-zero exit. |
| P8 | **Aggregate native speedup > 10× over `HS_NATIVE=0`** | Total `build-native --verify` runtime across all 16 commands achieves `speedup >= 10.0x` vs `HS_NATIVE=0`, and `film --1080p` completes in `< 1 s` natively. |
| P9 | **Doctor, skills, gate, CLI & HoneySpeakC regression parity** | `./honeyspeak.sh doctor` reports `version=v2.0.0 libs=46 collisions=0 hs_native=1 native_elfs=16/16 skills_ok=1`; `skills/verify_skills.sh` (`PASS=19 FAIL=0`), `fuzz/test_gate.sh` (`PASS=9 FAIL=0`), and `fuzz/test_cli.sh` (`0` failures) all pass cleanly. |
