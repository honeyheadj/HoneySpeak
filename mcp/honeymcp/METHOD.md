# The words of the method

`honey_define` gives these. They say how a program is read, not what the model holds, and are not words of the registry's dictionary or of Honey Lang 2. Wording of 15 December 2026, from the sources named, open to the founder's correction.

| Word | Meaning |
|---|---|
| jump, jumped, jumping | To read a linear world at a tick without passing the ticks between: tick k of the field is s^k f, read machine by machine (HE-FLR-01, HE-FLR-03). Written `rule(h) after T`, the rule of one holding, sums and fixed products only. Costs the bits of T. |
| step, stepped, stepping | Of a program: to work one tick after another (`until`, or a rule that does not jump, `after T`). Right only for a choice. The model's own Step, a move by a unit of the block, is another sense. |
| walk, walked | An `until` whose ticks are taken one after another. `HONEY_TRACE` writes it as `UNTIL … stepped`. An `until` that only adds is summed at once and is not a walk. |
| at once | Of a rule of places: every place read together in each tick. It says nothing about the ticks: a rule can be at once and still be stepped 3,000 ticks. |
| lane, lanes | One case laid at one place, so that every case is tested by one rule at once (the light engine's `search_lanes`). |
| light engine | Computing with light that is linear: jumped to any tick, kept on clocks (primes), joined to its true size last, with choices worked only between jumps. The skill honey-light-engine; `honey_language` doc `light_engine`. |
| laid once | A rule of places read for one tick, at every place together. Nothing is stepped. |
