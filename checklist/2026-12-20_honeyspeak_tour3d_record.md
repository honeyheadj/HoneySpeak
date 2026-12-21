# HoneySpeak Layer 5c 3D Ray-Rule `tour` Renderer Checklist Record

Date: 2026-12-20
Workspace: `/home/kingchipo/AGDEV/honeyspeak/`
Read-only boundary: `/home/kingchipo/HoneyDev/` (zero writes performed).

## Verified Deliverables (Round 10)
- [x] Pre-hashed Round 10 prediction sheet (`tests/10_tour3d_ray.pred.md`, SHA-256 `dcd38754455fb42c218bd46cb436eb1033cdf39f059d449b7d6201c645af95e0` verified OK; all 10 `.pred.md` files R1–R10 verified OK).
- [x] New Layer 5c library built: `src/unified/tour3d.hny` (116 lines), joining cleanly as library #10 (`1,676` total source lines / `1,163` active merged lines, **0 collisions**):
  - Pure whole-number integer-packed 3D perspective ray marcher (16 coarse steps + 4 binary halving steps, zero list ops inside `after 1`, ~`0.4 s` per `320 × 180` 3D RGB frame).
  - Existential `अस्ति`/`सन्ति` world builder (`tour3d_world`) extracting nominative `kartṛ` subjects into 9 world flags (caught & fixed locative `adhikaraṇa` leak via planted fault `PF1`).
  - Person-as-camera trajectory (`tour3d_state`): 1st-person verbs move the eye; 3rd-person `सूर्यः अस्तं गच्छति` moves only the sun/light with stationary camera; `g_face` directional sunlight + slope-gated snow + aerial fog.
- [x] Full Round 10 verification (`fuzz/r10_tour3d_verify.hny` → `fuzz/out/r10_tour3d_verify.log`, **`9.801 s`**, **`R10_ALL_PASS = 1`**):
  - All 13 canonical Lesson 14 sentences + expanded R9 river/creepers tour verified identically in Devanagari & IAST.
  - Byte-for-byte identical `115,201`-byte R/G/B `320 × 180` 3D hex planes across 4 shots (`HE-1` / `HE-HGA-04`) + 256/256 seeded pixel channels in `[0, 255]`.
  - **5/5 planted semantic faults caught** (omit mountains, omit snow, omit temple, advance sunset, add R9 river).
- [x] Round 9 zero-regression on all 10 libraries (`R9_ALL_PASS = 1`, `6.177 s`) and `--orders 12` invariance across all 10 merged libraries (`The same answers in 12 other orders of the 1163 lines.`, `1m23.204s`).
- [x] Round 10 report written (`tests/10_tour3d_ray.md`) and spec updated to **v0.6** (`spec/HONEYSPEAK_SPEC.md`).
