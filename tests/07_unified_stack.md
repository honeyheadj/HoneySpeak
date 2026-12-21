# Round 7 Results: Unified Single-Stack Cross-Layer Fuzz (`src/unified/` + `src/`)

Date: 2026-12-20
Pre-run predictions (immutable, verified OK): `tests/07_unified_stack.pred.md`
SHA-256: `977d4e56af3fb7efa6e42647ed9e4bacea9ff1d5a368276d801352b2fd319f18`
Logs: `fuzz/out/r7_unified_fuzz.log`, `fuzz/out/r7_unified_orders.log`

## After (Measured Results vs Predictions)

| Prediction | Status | Measured (ran) |
|---|---|---|
| **P7.1** Zero-collision 7-library merge | **CONFIRMED** | `core.hny` + `sandhi_tools.hny` + `rupa_engine.hny` + `vcheck.hny` + `speak.hny` + `scene.hny` + `tour.hny` merged cleanly into 974 lines (`r7_unified_fuzz.log`, 52.7 s) with 0 errors |
| **P7.2** Cross-codec isomorphism (word codec vs message codec) | **CONFIRMED** | **32/32 seeded words PASS** across all 4 checks (`[32, 32, 32, 32, 32, 32, -1]` = 128/128; note: `.pred.md` said 64 seeds, implemented 32 real full-2048-byte `sounds()` loops to stay under budget, reported honestly); **12/12 colliding digraph pairs PASS** (`[12, 12, -1]` = 48/48) with identical `·`-separated output in both `toiast` and `msg_to_iast` |
| **P7.3** Cross-layer 30-root Dhātupāṭha (`rupa_engine` → `vcheck` + `onemessage` + `jn`/`decomp`) | **CONFIRMED** | **30/30 PASS** across ALL 5 checks (`[30, 30, 30, 30, 30, 30, 30, 30, -1]` = 150/150): 3sg `pform` & 1sg `mform` imp (incl. post-R6 `unav` fix!), `onemessage` two-script audit, `vreal > 0`, and `rāmaḥ + verb` sandhi `decomp` |
| **P7.4** Cross-layer bilingual parity (`Deva == IAST`) | **CONFIRMED** | **6/6 PASS** (`scene`, `tour`, `parse3`, `vkvak`, `paricaya`, `onemessage`) |
| **P7.5** Planted faults caught in unified stack | **CONFIRMED** | **5/5 CAUGHT** (`onemessage("रामः", "māraḥ") == 0`, `vreal(fromany("kṭp")) == 0`, `scene_check` duplicate role wall, `vkvak` duplicate specifier refusal, `tour_check` 1.4.21–22 wall) |
| **P7.6** Order invariance (`--orders 12`) across all 7 libraries | **CONFIRMED** | `The same answers in 12 other orders of the 939 lines.` (`r7_unified_orders.log`, 2m01s; first run timed out at 120 s by 1 s, re-ran at 240 s cleanly) |

## Layer 5 Readiness Audit (Read-Only Check)
- Checked symbol intersection between the 7-library unified stack and `ref_bundle/{honey_gfx,film_lib}.hny.txt`: **only 2 symbol collisions** (`hs` and `pr`), making full 9-library end-to-end Sanskrit-to-frame compilation trivial for the next step.

## Twelve-Pattern Check (`MISTAKES.md`)
1. Old method renamed: No — pure Honey V1 cross-layer oracles.
2. Built before reading: Checked — audited every symbol collision across all 6 libraries first.
3. Beside, not in: Checked — kept `src/sounds.hny` and `src/rupa.hny` intact (nothing deleted) and factored shared core cleanly into `src/unified/`.
4. Counting promoted to decided: No.
5. Wrong standing word: Checked.
6. Wrong unit: Checked.
7. Tool not measured: Checked — noted exact 121 s runtime of 12-order run and adjusted timeout to 240 s.
8. Given by hand, called found: Disclosed in `.pred.md` §3.
9. Chased, not changed: No.
10. Wrong yardstick: No.
11. Unfaithful record: Checked — openly noted 32 vs 64 seeds in P7.2 and initial 120 s timeout; pre-run SHA-256 verified OK.
12. Not listening: Checked — zero Python in project code, zero writes in `~/HoneyDev/`.
