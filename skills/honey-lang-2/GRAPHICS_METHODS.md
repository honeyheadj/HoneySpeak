# Honey V1 Graphics Methods (`honey_gfx`)

Companion to [`SKILL.md`](SKILL.md) for rendering pictures in **Honey V1 (`hny`)** directly from the **Honey Model**: shapes as growth fronts, ridged hills, quasicrystal seeding, and engine lighting via `skills-revised/honey-graphics/library/honey_gfx.hny`.
- **For Sanskrit 2D/3D/1080p/CSG graphics:** load the `honeyspeak` skill — Libs `#8`–`#10` (`gfx`, `film`, `tour3d`), `#12` (`native_media`: binary P6 PPM up to 1080p `1920×1080`), `#14` (`native_frontier`: multi-block quasicrystals), `#15` (`native_physics`: waves/fluid), and `#25` (`hx_solids_waves`: exact 3D CSG solids & $O(1)$ clock-turn ocean waves).
- **For `hx` graphics:** load `honey-extract`. *(HoneyGEM is not cloned on this machine.)*

## 1. Run & frame format

```bash
hny merge skills-revised/honey-graphics/library/honey_gfx.hny your.hny > all.hny
hny run all.hny --values > frame.txt
```
A frame outputs five answers: width, height, and red, green, blue planes (`bytes(text(text(read(P, 2, 8)) + 1, 16))`). Look up `front` and `seed` with `honey_define` first; the hill law is `HE-HIL-01` (`HE-HIL-01` is numerical).

## 2. Shapes as fronts & `library/honey_gfx.hny`

Every `g_…` word operates on whole numbers with no internal tables, so any all-at-once rule can call it at any resolution (`HE-LFR-02`, `HE-SHL-01`):

| Visual form | Construction from a front / gauge | `honey_gfx` word |
|---|---|---|
| Round region | Inside a square-block norm ($a^2 + b^2$, root-free) | `g_within`, `g_norm` |
| Pointed hull, leaf, rim | Overlap (or near-0 edge) of two fronts | `g_lens` |
| Curved wall, bellied sail | Thick band standing on a front | `g_arcwall` |
| Ridged hill / round hill | Cone by block step gauge or round distance | `g_cone` + `g_sqd`/`g_hexd`/`g_dist` |

Additional library groups:
- **Numbers & waveforms:** `g_abs`, `g_pos`, `g_top`, `g_low`, `g_clamp`, `g_between`, `g_ramp`, `g_mix`, `g_half`, `g_root`, `g_pick`, `g_box`, `g_round`, `g_wedge`, `g_stripe`, `g_wrap`, `g_tri`, `g_arc`.
- **Seeds (`HE-HIL-01`, `HE-QPO-03`/`05`/`07`):** 4-nearest cells (`g_cell`, `g_seed`) and 8-fold quasicrystal cut-and-project (`g_chain8`, `g_image8`, `g_place8`, `g_depth8`).
- **Levels, spans & lighting:** `g_level` (top minus drop), `g_band`, `g_inspan`, packed RGB (`g_rgb`, `g_red`, `g_green`, `g_blue`, `g_mixrgb`, `g_lit`, `g_dim`, `g_beat`), `g_face` (`HE-SEE-04` is proved), `g_lag` (`HE-EYE-02` is proved).

## 3. The 17 Methods (distilled)

- **M1 — Query the model first:** Search the registry before drawing. Build what the model holds (cite HE id), assemble from its parts (declare yours), or name a Design Choice / file a gap — never invent a look and relabel it later.
- **M2 — Shapes from fronts:** Derive every silhouette from distance to a seed under a gauge (table above), never hand-coded boxes or wedges.
- **M3 — Highest of four nearest:** A place takes the **highest** of reaching hills (`HE-HIL-01`), never a sum of cones. Seed each hill in the middle half of its cell (`g_seed`, reach $\le 3/4$ cell) so only 4 cells reach any point; join pairwise holdings by name.
- **M4 — Colour by point met:** Read steep-face detail by height and bands by `g_level` (never raw drop, which draws chevrons).
- **M5 — Spans in the air:** Represent overhanging matter with `g_inspan` on the object's own patch, using doubling tables (`HE-FST-09` is proved) and halving.
- **M6 — Lay an object once, in parts:** Precompute `(height, part_id, air_span)` on the object's patch; the colour rule reads `part_id` without recomputing fronts.
- **M7 — Time is read:** Read pure motion at its tick (`g_arc(q - tick, n)`); evaluate decisions at the tick; never fake a front with a linear sum.
- **M8 — Tables for irregular sequences:** Store non-repeating sequences or motifs in small lookup holdings read by level or coordinates.
- **M9 — Dissonance places breaks:** Place structural breaks where stage hills cross (`HE-HIL-02`/`04`, `HE-BEA-04`), not by hash.
- **M10 — Auditor review:** Inspect full-size crops before/after, isolate one fact and its cause per change, withhold regressions, and separate model content from Design Choices.
- **M12–13 — Face cover & single engine light:** Decide surface cover (snow, scree, grass) from face height, slope, and sun light (`g_face`). Light objects by merging their heights into the single height field the light reads — never hand-shade a second light.
- **M14 — Higher-symmetry quasicrystal seeding:** Cut seeds in the 8-fold block (`g_place8` on each axis, kept when `g_depth8(s) + g_depth8(r) <= 70`, pair-parts same parity) — never independent 1D chains per axis (a 4-fold grid). Size hills by window depth (`HE-QPO-07`). Paint no synthetic grain; draw no wall the crystal does not hold.
- **M15 & M17 — Grown worlds & wide land:** For crystal-grown terrain (`HE-HIL-05`–`07`), plant every seed on a full place with levels falling by 1 per ring ($\le 27$). Make wide scales stand above the sea as plains; keep small scales to 2–3 low levels.
- **M16 — Eye's own lattice:** For diagonal views, lay ground on both whole points and centres $(u, s) = (x - y, x + y)$ (working in $2x, 2y$) so every screen column aligns to one lattice line without sawtooth edges.

## 4. Jump-never-step patterns & traps (M11)

Every frame must execute all rules at once (`Nothing stepped.` in `honey_run {"trace": true}`). Follow `PATTERN n` in `examples/tower_island.hny`: read neighbouring holdings by name (passing a table as a rule value forces place-by-place evaluation), use doubling tables (`HE-FST-09`) for prefix-largest/sum, and halve back per screen column.
- **Bracket `div`/`mod` before sums:** `RH = ((a + b) div 2) + 1`; unbracketed forms break all-at-once evaluation or are refused.
- **No table inside a table index:** `G at [C at [u, 0], 0]` goes place by place — lay the inner lookup as its own row table first.
- **Avoid nested `g_top`/`g_low` products:** `a + (b - a) * (b > a)` triples expression size per level; nest shallowly and join holdings by name. Give mutually exclusive colour cases separate rules.
- **Separate `crystal` generation:** Even an unasked `crystal` line is computed per run; grow large crystals in a dedicated program, and keep `walls(c)` small.
- **Merge hygiene:** `hny merge` deduplicates identical lines (write repeated `ask` differently). Check for silent symbol collisions before long runs: `grep -o '^[A-Za-z_0-9]*' all.hny | sort | uniq -d` must print nothing. Reserved names include `tower`, `same`, `land`, `link`, `beat`, `carry`.

## 5. `examples/` & verification (`skills-revised/honey-graphics/examples/`)

| Example | Purpose & check |
|---|---|
| `tower_island.hny` + `.md5` | Full terrain + object + lighting pipeline (`PATTERN n`); verify MD5 below |
| `forms_check.hny` + `.answers` | Front shapes and gauge checks (`honey_gfx.hny` joined) |
| `chain_check.hny` + `.answers` | 8-fold quasicrystal chain/window checks (`honey_gfx.hny` joined) |

- **Full-frame MD5 check:** `hny merge library/honey_gfx.hny examples/tower_island.hny > all.hny && hny run all.hny --values | md5sum` must equal `examples/tower_island.md5`.
- **Example regression:** `honey_compare {"folder": "skills-revised/honey-graphics/examples", "values": true, "joins": {"forms_check.hny": ["skills-revised/honey-graphics/library/honey_gfx.hny"], "chain_check.hny": ["skills-revised/honey-graphics/library/honey_gfx.hny"]}}` → `2 same, 0 differ`, `Nothing stepped.`.
- **Gate & versions:** Run `honey_audit {"what": "gate"}` and `honey_versions {}` after any change.
