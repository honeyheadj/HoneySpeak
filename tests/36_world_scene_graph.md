# Round 36 Verification Report: Open Composable Scene Graph & SDF-CSG DAG (`Lib #41`)

- **Date:** 2026-12-21
- **Prediction Sheet:** [36_world_scene_graph.pred.md](file:///home/kingchipo/AGDEV/honeyspeak/tests/36_world_scene_graph.pred.md) (SHA-256 verified OK)
- **Library Added:** `#41` `src/unified/world_scene_graph.hny` (`432` lines, `262` `sg_`/`SG_` symbols, `0` collisions, `0` forbidden top-level statements, `0` list ops in `sg_*_s`)
- **Suite & Example:** `fuzz/r36_world_scene_graph.hny`, `examples/14_world_scene_graph.hny`

## Verification Results (ran)
- **P36.1 (7 Q4 SDF Primitives, CSG & Smooth Union):** PASS — sphere, box, cylinder, torus, capped cone, plane, capsule, boolean `union`/`inter`/`diff`, and polynomial smooth union (`सन्धिः`) verified exact inside/boundary/outside.
- **P36.2 (Transforms, Infinite Repetition, Instancing & O(1) Animated Nodes):** PASS — translate, Pythagorean `(3,4,5)` Y-rotation, rational scale, periodic XZ repetition (`आवृत्तिः`), X-mirror, shared sub-DAG `INSTANCE` (`प्रतिरूपम्`) with distinct PBR materials, and $O(1)$ animated `SG_OP_MOVER` at `t = 10^9`.
- **P36.3 (Automatic AABBs, Law-L1 Validator & Surgical Editing):** PASS — `sg_bounds`, `sg_check` (`decided` + 4 planted walls), and incremental `sg_set_mat` / `sg_set_pos` / `sg_replace_node`.
- **P36.4 (Sphere Tracing, Fast `after 1` PPM Invariance & Gate):** PASS — `R36_ALL_PASS == 1`, `examples/14_world_scene_graph.hny` **`ADMITTED`** (`--orders 12`, `0` walls, `0` choices); `129,615`-byte P6 PPM SHA-256 bit-identical `Deva == IAST` (`30313747a3985989fc2201589f1131ab7c39ea4bbfbd1cffed81e81c14b90b6c`) with all 3 planted edits (`sg_set_mat`, `sg_set_pos`, `t=20`) producing distinct SHA-256 digests.
