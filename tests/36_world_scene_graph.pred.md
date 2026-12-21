# Round 36 Pre-Run Predictions: Open Composable Scene Graph & SDF-CSG DAG (`Lib #41`)

Date: 2026-12-21
Workspace: `/home/kingchipo/AGDEV/honeyspeak/` (all `/home/kingchipo/HoneyDev/` files strictly read-only, zero writes)
Host Runtime: Stock Honey Lang 2 (`~/bin/hny 1.0.0`) + pure bash + Markdown ONLY — **ZERO Python**, **ZERO edits** to existing Libraries `#1`–`#40`.

## 1. Deliverables
1. **Library #41 — `src/unified/world_scene_graph.hny` (prefix `sg_` / `SG_`, Layer 12c):**
   - Pure Honey library (zero top-level `ask`/`flow`/`state`/`crystal`/`number`/`know`/`plant`/`file`; zero symbol collisions with `#1`–`#40`).
   - Replaces fixed landmark flags with a general, unbounded, composable **Scene Graph / SDF-CSG DAG**:
     - **7 exact integer Q4 SDF primitives:** sphere (`गोलः`), box (`पेटी`), cylinder (`वलयः`), torus (`कङ्कणम्`), cone (`शङ्कुः`), plane (`तलम्`), capsule (`संपुटः`).
     - **4 CSG combinators:** union (`योगः`), intersection (`छेदः`), difference (`अन्तरम्`), and polynomial smooth union (`सन्धिः`).
     - **6 parameterized transforms & instancing ops:** translate (`न्यासः`), exact Pythagorean Y-rotation (`आवर्तनम्`), exact rational uniform scale (`मानम्`), infinite XZ domain repetition (`आवृत्तिः`), X-mirror symmetry (`दर्पणम्`), $O(1)$ time-animated mover (`गमनम्`/`प्रत्यावर्तनम्`/`भ्रमणम्` via Lib #39 `wp_body_pos`), and reusable geometry instancing with independent transform & PBR material override (`प्रतिरूपम्`).
   - **Automatic AABB bounds (`sg_bounds`) & Law-L1 DAG Validator (`sg_check`):** guarantees acyclic topological order, positive primitive dimensions, valid scale divisors, and valid PBR material IDs (`"decided"` vs `"a wall: ..."`).
   - **Functional Incremental Editing API:** `sg_empty`, `sg_add`, `sg_set_mat`, `sg_set_pos`, `sg_replace_node` — enabling live scene mutation without rebuilding from scratch.
   - **General Sphere-Tracing Ray Marcher & PBR Integration:** `sg_eval_sdf(G, root, x, y, z, t)`, `sg_eval_normal`, `sg_sphere_trace`, `sg_shadow`, `sg_pbr_shade_ray` (wired directly to Lib #40 `pm_brdf_light_s` + `pm_mat_by_id` + 1-bounce Fresnel reflections), plus fast scalar-compiled `after 1` `240×180` binary P6 PPM renderer (`sg_render_fast_ppm` / `sg_render_fast_sha256`).
   - **Bilingual Sanskrit Scene-Graph Dispatch (`Deva == IAST` via `nsa_sounds`):** `sg_op_id`, `sg_prim_sanskrit`, `sg_inst_sanskrit`, `sg_op_sanskrit`.
2. **Verification, CLI, Examples & Docs:**
   - Integrated test suite `fuzz/r36_world_scene_graph.hny`, pattern example `examples/14_world_scene_graph.hny`, upgraded 41-library stack (`LIBS41`) in `honeyspeak.sh`, `honeyspeak_gate.sh`, `verify_all.sh`, plus updated `README.md`, `spec/HONEYSPEAK_SPEC.md`, `spec/HONEYSPEAK_API_REFERENCE.md`, `skills/honeyspeak/SKILL.md`, and `VERSION` (`v1.2.0`).

## 2. Falsifiable Predictions (committed BEFORE writing any Round 36 code)
- **P36.1 (Exact SDF Primitives, CSG Combinators & Smooth Union):**
  - All 7 SDF primitives return `<= 0` strictly inside, `0` on boundary, and `> 0` outside (exact integer Q4 scale `16`).
  - CSG union, intersection, and difference match exact boolean set semantics (e.g., sphere minus box creates an interior hollow where `d > 0` while outer shell has `d < 0`).
  - Smooth union (`सन्धिः`, `k > 0`) strictly decreases distance (`d_smooth < min(d0, d1)`) in the blend fillet region between two adjacent primitives while matching `min(d0, d1)` far away.
- **P36.2 (Parameterized Transforms, Infinite Repetition, Instancing & O(1) Animated Nodes):**
  - Translation, exact Pythagorean `(3,4,5)` Y-rotation, exact rational scaling, and X-mirror preserve exact SDF sign and surface distance.
  - Infinite XZ domain repetition (`आवृत्तिः`) repeats a single primitive node periodically across arbitrary far coordinates `(x + 100*cell, z + 100*cell)` with identical SDF value.
  - Multiple `INSTANCE` (`प्रतिरूपम्`) nodes sharing one sub-DAG child report independent positions and distinct PBR material IDs (`सुवर्णेन` vs `काचेन`).
  - An animated `XFORM_MOVER` node evaluates in $O(1)$ at tick `t = 10^9` with exact bounce periodicity.
- **P36.3 (Automatic AABB Bounds, Law-L1 DAG Validation & Incremental Editing):**
  - `sg_bounds(G, root)` computes exact AABB enclosures across translated/scaled/unioned graphs.
  - `sg_check(G)` returns `"decided"` on valid multi-node DAGs and `"a wall: ..."` on 4 planted faults (empty graph, cycle / forward child reference `c0 >= i`, non-positive radius `r <= 0`, zero scale denominator `den <= 0`).
  - Incremental editing (`sg_set_mat`, `sg_set_pos`) mutates a single node's material or position in an existing DAG, measurably changing the sphere-traced hit material / distance while preserving all other nodes.
- **P36.4 (General Sphere-Tracing + PBR Shading + Fast Scalar PPM Invariance & Gate):**
  - `sg_sphere_trace` converges onto torus, CSG-carved hollow cube, and instanced spheres; `sg_pbr_shade_ray` produces distinct shaded RGB for shadowed vs lit points and metallic vs matte materials.
  - Full `240×180` (`129,615`-byte) binary P6 PPM rendered via `sg_render_fast_ppm` from Devanagari vs IAST scene-graph specifications produces **byte-for-byte identical SHA-256 digests** (`Deva == IAST`), while mutating a node's material (`sg_set_mat`) or position (`sg_set_pos`) changes the digest (planted faults caught).
  - `DUPLICATE_SYMBOLS_41=0`, `FORBIDDEN_TOPLEVEL_11_41=0`, `PY_FILES_CORE_AND_SKILLS=0`, `./honeyspeak_gate.sh` returns **`ADMITTED`** (`--orders 12 --assert-pass`) on `fuzz/r36_world_scene_graph.hny` and `examples/14_world_scene_graph.hny`, and `./verify_all.sh --full` passes 100%.
