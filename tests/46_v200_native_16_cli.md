# Round 46 Verification Report — HoneySpeak v2.0.0 Full 16/16 Bare-Metal Native CLI Execution

- **Date:** 2026-12-28
- **Pre-Run Prediction Sheet:** `tests/46_v200_native_16_cli.pred.md` (`SHA-256: 0e799d8433557bb22474670e7691a6c4e1ffbb4bc004eb2097717dead2cdcf58`, sealed BEFORE modifying `honeyspeak.sh`, `VERSION`, `fuzz/test_cli.sh`, or compiling the 6 new native CLI ELFs; `sha256sum -c` = `OK`).
- **Compiler Stack:** Sovereign self-hosted **HoneySpeakC `v1.1.0`** (`out/hsc_compile.elf` 77-routine single-source compiler + `out/hsc_treeshake.elf`), **ZERO edits to the 46 unified `.hny` libraries** (`libs.list` unchanged, `0` collisions), **ZERO Rust/C/C++/LLVM/Python/JS**.

---

## Empirical Verification Summary (`ran`)

| # | Prediction | Observed Result | Status |
|---|---|---|---|
| P1 | All 16/16 ELFs build cleanly in one command | `./honeyspeak.sh build-native` -> `HS_BUILD_NATIVE_OK: elfs=16/16 total_bytes=2296824 total_ms=1277`; all 16 executables in `out/hs_*.elf`, `.src_stamp` stamped `v2.0.0:<sha256>`. | **PASS** |
| P2 | 100% byte-for-byte SHA-256 parity (`HS_NATIVE=1 == HS_NATIVE=0`) on all 16/16 targets | `./honeyspeak.sh build-native --verify` printed `[EXACT]` on all 16 targets (`sandhi`, `meter`, `word`, `parse`, `export`, `esfr`, `stem`, `mat`, `next`, `pour_wav`, `wav`, `world_wav`, `shape`, `world`, `cam`, `film`) -> `HS_BUILD_NATIVE_VERIFY_OK: elfs=16/16 bit_exact=1`. | **PASS** |
| P3 | `wav` (`out/hs_wav.elf`) `Deva == IAST == HS_NATIVE=0` | BG 1.1 (`2000` samples @ `8000 Hz`) = `4,044 B`, exact SHA-256 `e95141361ae5b314a29ae399efbfd120c58c76eb5990e8238fb4bb6598c7138e`, plus empty/non-Sanskrit fallback (`444 B`) bit-exact vs `HS_NATIVE=0`. | **PASS** |
| P4 | `world-wav` (`out/hs_world_wav.elf`) all 8 modes + unknown silence bit-exact | All 8 modes (`जलनादः`, `पूरणस्वरः`, `प्रवाहध्वनिः`, `स्थिरमौनम्`, `आघातः`, `पवननादः`, `दोलननादः`, `समवायः`) in both Deva & IAST plus unknown silence (`अज्ञातम्`) verified `cmp -s` bit-exact vs `HS_NATIVE=0`. | **PASS** |
| P5 | `shape` (`out/hs_shape.elf`) all 4 shapes + `t=10^9` wave + unknown `0 B` bit-exact | All 4 shapes (`गोलः`/`golaḥ`, `घनाकृतिः`/`ghanākṛtiḥ`, `स्तम्भः`/`stambhaḥ`, `तरङ्गः`/`taraṅgaḥ`) at `t=0`, `t=3`, and `t=1000000000` = `129,615 B` bit-exact vs `HS_NATIVE=0`; unknown shape = `0 B` bit-exact. | **PASS** |
| P6 | `world` (`out/hs_world.elf`) & `cam` (`out/hs_cam.elf`, normal + `--dof`) bit-exact | `world` verified across all 6 shapes (`गोलः`, `पेटी`, `वलयः`, `घनाकृतिः`, `रन्ध्रघनः`, `स्तम्भः`), unknown shape, opaque (`सुवर्णेन`), transparent (`काचेन`, `जलेन`, `स्फटिकेन`), unknown mat, and non-zero ticks (`t=0, 7, 45, 1000000`); `cam` verified across all 6 lens presets (`विस्तारः`, `मध्यमः`, `दूरदर्शी`, `चित्रपटः`, `गोलनेत्रम्`, `विश्वचक्षुः`), unknown preset, `t=5`, and `--dof` (incl. `विश्वचक्षुः` auto-skip) — all `129,615 B` bit-exact vs `HS_NATIVE=0` and `Deva == IAST`. | **PASS** |
| P7 | `film` (`out/hs_film.elf`) all 3 resolutions + >8-word refusal | `--480p` (`388,815 B`), `--hd` (`691,215 B`), `--1080p` (`6,220,817 B`), plus foreground/multi-element scenes (Rama/Forest/Village, Swan/Lake/Moon/Cloud, Tree/Sea/Night) verified `cmp -s` bit-exact vs `HS_NATIVE=0` with `Deva == IAST`; 9-word sentence refused with non-zero exit. | **PASS** |
| P8 | Aggregate native speedup `>= 10.0×` & `film --1080p < 1 s` | `build-native --verify`: `total_native_ms=996..1056` vs `total_hny_ms=15214..15644` (**`14.8×–15.3×` aggregate speedup**, `parse` `94×`, `word` `50×`, `film` `9.4×–10.5×`, `world` `3.2×`, `cam` `3.0×–3.3×`, `shape` `1.6×–1.7×`, every single command faster than `HS_NATIVE=0`); `film --1080p` native runtime **`100–105 ms`** (`< 1 s`). | **PASS** |
| P9 | Doctor, skills, gate, CLI & verification parity | `./honeyspeak.sh doctor`: `version=v2.0.0 libs=46 collisions=0 hs_fast=1 hs_native=1 native_elfs=16/16 skills_ok=1`; `skills/verify_skills.sh`: `PASS=19 FAIL=0` (3-way identical across repo, Antigravity, Claude); `fuzz/test_gate.sh`: `PASS=9 FAIL=0`; `fuzz/test_cli.sh`: `PASS=34 FAIL=0`; `verify_all.sh --quick`: `ALL CHECKS PASSED`. | **PASS** |

---

## Faults Caught & Resolved During Verification

1. **Eager dead-branch `g_pick` bottleneck on image renderers (initially failed P8 at `0.5×`):**
   - Initial wrappers called library `pm_wpix_u` / `cm_wpix_u` / `hs_csg_px_s` / `film_pixel_s` directly, where `g_pick(c, a, b) = c*a + (1-c)*b` evaluates all dead branches (`t3_h` terrain + wave heightfields on flat studio floor, unused CSG shapes, sky shading, secondary shadow rays when `do_shad=0`, transmission rays when `trans=0`, unused film sprites/layers) and unpacked `P at [i]` per pixel (`world` `15,356 ms`, `cam` `14,088 ms`, `shape` `292 ms`, `film` `701 ms`).
   - Rewrote the 4 CLI wrapper kernels inside `honeyspeak.sh` (zero changes to the 46 `.hny` libraries) using `HNY64` hardware short-circuit `[false, true] at [cond]` branching and once-per-row scalar unpacking, cutting `world` `63×` (`15,356 ms -> 243 ms`), `cam` `55×` (`14,088 ms -> 254 ms`), `shape` `5.2×` (`292 ms -> 56 ms`), and `film` `7.9×` (`701 ms -> 89 ms`), bringing aggregate speedup to **`14.8×–15.3×`**.
2. **Non-zero-tick `hm_over(BigInt)` wall (`exit 3`) in `world`/`cam` at `t > 0`:**
   - Edge-case testing at `t=5` and `t=7` exposed `wp_body_eval` invoking `hm_over(w * HM_HALF_PI, 90)` which passes a 96-bit BigInt into `HNY64`'s `ratio()`.
   - Replaced the wrapper's studio `b1`/`b2` tick evaluation with exact BigInt-safe Euclidean division directly over `hm_cs((w * HM_HALF_PI) div 90)` around orbit center `[0, 0]`, verified bit-exact vs `HS_NATIVE=0` at `t=0, 5, 7, 45, 1000000`.
