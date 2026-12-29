---
name: honeyspeakc
description: Sovereign Self-Hosted 100% Pure-HoneySpeak Compiler (मधुवाक्संकलकः / madhuvāksaṃkalakaḥ) v1.5.0 in ~/AGDEV/honeyspeakc — 20 pure .hny layers (C1–C20), true single-source self-host (unmodified C1+C5+C14+C18+C20+C15 + progs/hsc_compile_cli.hny -> out/hsc_compile.elf S0->S1->S2==S3 in ~1.1s), 11 self-hosted bare-metal x86-64 ELFs covering ALL 20 layers with ZERO ~/bin/hny compilation dependency (out/hsc_compile.elf, out/hsc_talk_compile.elf, out/hsc_silicon.elf, out/hsc_witness.elf, out/hsc_graphify.elf, out/hsc_treeshake.elf, out/hsc_audit_stepping.elf, out/hsc_desugar.elf, out/hsc_unified_silicon.elf, out/hsc_talk_builder.elf, out/hsc_check.elf), 95-routine HNY64 v1.5.0 Arena+Epistemic Runtime (#82..#85 turn-scoped arena_mark/arena_reset/arena_used/talk_frame + SYS_munmap reclamation, #86..#95 C20 native 12-base Miller-Rabin is_prime/primes/factors/mod_order, all 6 quasicrystal blocks square..twelve + general block(n,c)/rank/index/rotations with HE-TWO-01 walls, know_solve CRT, crystal_check & declarative number/know/crystal auto-lowering, C14 AST optimizer hsr_opt_prog, self-tail-call TCO, pow2 div/mod, 7-worker multi-arity 2D holding pool), C16 bilingual Sanskrit desugarer + recursive उपयोगः/use module linker (diamond dedup, E010 cycle, E011 missing, E012 dup, file:line:col carets), C17 unified general-AST silicon backend (SPIR-V 1.3 + live AVX2 ELF + Verilog RTL), C18 general compiled --talk flat-RAM daemon compiler (50,000 qps Sanskrit Sandhi at flat 140 kB VmRSS), C19 bare-metal --orders N epistemic verifier, unmodified Layers 1–12 compilation, and 17-tool zero-Python MCP server.
---

# HoneySpeakC (`मधुवाक्संकलकः` / `madhuvāksaṃkalakaḥ`) — Sovereign Self-Hosted Pure-HoneySpeak Compiler

**Location:** `/home/kingchipo/AGDEV/honeyspeakc/`  
**Version:** `v1.5.0` (true single-source self-hosted pure-HoneySpeak compiler: unmodified `C1 + C5 + C14 + C18 + C20 + C15 + progs/hsc_compile_cli.hny` compiles itself through `S0 -> S1 -> S2 == S3` SHA-256 fixed point in `~1.15 s` (`813,432 B`, SHA-256 `b683a52b716629e4b68a15ecc228b735b5475de5af29feb4778d0c9b1565433f`) with ZERO duplicate compiler files; **11 sovereign bare-metal x86-64 executables covering ALL 20 layers `C1`–`C20`** with ZERO `~/bin/hny` compilation dependency: `out/hsc_compile.elf` 95-routine single-source compiler + `out/hsc_talk_compile.elf` general persistent `--talk` server compiler (`50,000` qps Sanskrit Sandhi at dead-flat `140 kB` `VmRSS`) + `out/hsc_silicon.elf` + `out/hsc_treeshake.elf` + `out/hsc_audit_stepping.elf` + `out/hsc_witness.elf` + `out/hsc_graphify.elf` (`128 MiB` buffer, `263` files / `26,446` nodes / `93,147` edges) + `out/hsc_desugar.elf` (C16 desugarer + recursive `उपयोगः`/`use` module linker with `E010`/`E011`/`E012`) + `out/hsc_unified_silicon.elf` + `out/hsc_talk_builder.elf` + `out/hsc_check.elf`; **95-routine `HNY64 v1.5.0` Arena + Epistemic Runtime** adding C20 `#86..#95` bare-metal 12-base Miller-Rabin `is_prime`/`primes`/`factors`/`mod_order`, ALL 6 quasicrystal blocks `square..twelve` + general `block(n,c)`/`rank`/`index`/`rotations` with `HE-TWO-01` walls, `know_solve` CRT, `crystal_check`, and declarative `number`/`know`/`crystal` auto-lowering alongside `#82..#85` turn-scoped arena + `SYS_munmap` reclamation, `hsr_opt_prog`, TCO, pow-2 `div`/`mod`, 7-worker multi-arity 2D holding pool, bilingual `यदि...तर्हि...अन्यथा`, BigInt `ratio` & `whole()` CRT, and $O((N+1)^3 \log T)$ jumps to $T=10^{30}$; powering `HoneySpeak v2.3.0` 18/18 native CLI + `talk-daemon`; 17-tool zero-Python MCP server; **20 pure `.hny` layers `C1`–`C20`, `7,551` HSC / `20,747` 3-layer / `30,601` ecosystem symbols with `0` collisions, `0` unlabelled `until()`**)  
**Language:** 100% Pure HoneySpeak / Honey V1 (`.hny`, `Deva == IAST` verified `17/17` via `nsa_sounds`, Law L1 `--orders 12`).  
**Hard Law:** **ZERO Rust, ZERO C, ZERO C++, ZERO LLVM/Cranelift, ZERO Python, ZERO JavaScript, ZERO slow stepping (`Nothing stepped.`).**

Read `ARCHITECTURE.md` and `COMPILER_SPEC.md` inside `/home/kingchipo/AGDEV/honeyspeakc/` for the full jump-first design and frozen `C1` binary byte-stream algebra.

---

## 1. Twenty Pure-HoneySpeak Compiler Layers (`libs.list`)

| Layer | File | Prefix | Responsibility |
|---|---|---|---|
| **C1** | `src/hsc_ir.hny` | `hsi_` / `HSI_` | Canonical Jump/Holding IR `[kind, w, h, m, ticks, c0, cr, cl, bias, seed]`, closed-form 44-bit $O(\log T)$ affine/power jumps (`10^12` ticks in `~554 µs`), parallel stage-$2^8$ byte scan (`at once (in the slots)`), and NUL-safe binary byte-stream algebra (`[bigint_val, nbytes]` → `bytes(val, nbytes)`). |
| **C2** | `src/hsc_treeshake.hny` | `hst_` / `HST_` | Bilingual Sanskrit (`Deva == IAST`) compiler front-end + 4-round Boolean matrix-squaring dependency closure (`वृक्षशोधनम्`, `0` `until`). |
| **C3** | `src/hsc_jump_lower.hny` | `hsj_` / `HSJ_` | Algebraic jump & holding lowering (`लङ्घनम्`): emits standalone jump-only `.hny` (`kind=1` stencil `after T`, `kind=2` affine 44-bit jump, `kind=3` 1-turn parallel `zero` gate, `kind=4` choice-between-jumps). |
| **C4** | `src/hsc_spirv.hny` | `hsv_` / `HSV_` | Direct **SPIR-V 1.3 GPU Compute Shader binary** emitter (`कणकूटः`, `844 B` stencil / `896 B` choice-gate `.spv`, `0` stepping) + 128-instruction pure-HoneySpeak SPIR-V §2.4 verifier. |
| **C5** | `src/hsc_silicon.hny` | `hss_` / `HSS_` | Direct **Native Silicon ELF-64 Machine-Code** emitter (`शिलायन्त्रम्`, `0` assembler/C/Rust): executable Linux x86-64 $10^{12}$-tick jump ELF (`297 B`), executable 256-bit AVX2 SIMD 8-lane holding ELF (`303 B`), and RISC-V 64GC+RVV 1.0 ELF (`160 B`). |
| **C6** | `src/hsc_netlist.hny` | `hsn_` / `HSN_` | Direct **Synthesizable Verilog-2001 1-Cycle Systolic RTL** emitter (`परिपथजालम्`, `HE-MOV-06` local `along` wires) + `v0.1.0` 7-term Sanskrit dispatch. |
| **C7** | `src/hsc_parser.hny` | `hsp_` / `HSP_` | Pure-HoneySpeak parallel stage-$2^8$ byte-plane lexer (`along` `--` comment detector), direct Source → IR parser (`पदविभागः`), automatic Linearity/Zero-Slow-Stepping classifier (rejects unlabelled `until()`), and 12-term `Deva == IAST` registry. |
| **C8** | `src/hsc_crt_clocks.hny` | `hsc_` / `HSC_` | 3-Prime NTT Clock Tower & Exact Garner CRT (`घटिकाचक्रम्`, `HE-OPN-02`, `reach = 51,449,972,667,863,334,913 > 2^{64}`), standalone CRT `.hny`, `391 B` 3-clock x86-64 ELF, and `964 B` 2-clock SPIR-V 1.3 binary. |
| **C9** | `src/hsc_geometry.hny` | `hsg_` / `HSG_` | 2D `hexagonal(2)` 6-neighbor compilers (`षट्कोणम्`: `.hny`, `1,608 B` SPIR-V `8x8x1`, `1,788 B` Verilog mesh), `346 B` 31-plane `HE-PCA-04` AVX2 ELF, `HE-GSB-02` Steel-Bar Fold `.hny`, and `394 B` `M_5`/`M_6`/`M_7` wheel AVX2 ELFs. |
| **C10** | `src/hsc_epistemic_abi.hny` | `hse_` / `HSE_` | 6-Standing Epistemic Silicon ABI (`प्रमाणपत्रम्`, `299 B` native x86-64 Judge ELF exiting `1/2/3/6`), cycle-accurate Verilog RTL equivalence prover, and Three-Layer Nativity Unifier (`एकीकरणम्`, `12/12` `Deva == IAST` `hse_dispatch_v2`). |
| **C11** | `src/hsc_model_physics.hny` | `hsm_` / `HSM_` | Honey Model `v0.90` Physics & Cyclotomic Compiler (`क्षेत्रगणितम्`, `0` `until()`): `HE-AMA-05`/`HE-GFC-01`/`HE-CPE-01` period-`13,860` (`844 B` SPIR-V 1.3 + `259 B` live AVX2 ELF), `HE-U2E-06`/`HE-RMC-04`/`HE-CCT-01`/`HE-AIC-04`/`HE-MSB-02` (`243 B` live x86-64 ELF), standalone `.hny` witnesses, and `13/13` `hsm_dispatch_v3`. |
| **C12** | `src/hsc_scout_silicon.hny` | `hsk_` / `HSK_` | Native Silicon Batch & Topological Scout Compiler (`v0.5.0`, `शिलावेगः`, `0` `until()`): `301 B` x86-64 Batch Fermat ELF, `341 B` AVX2 coprime-30 sieve ELF, `960 B` SPIR-V 1.3 scout, PLUS topological x86-64 ELFs (`264 B` `holo-x86`, `321 B` `snf-x86`, `317 B` `ico-x86`) & `1,332 B` Khronos SPIR-V 1.3 `ico-spv`, and `14/14` `hsk_dispatch_v4`. |
| **C13** | `src/hsc_witness_compiler.hny` | `hsx_` / `HSX_` | Native HoneySpeak Witness Compiler (`v0.4.2`, `साक्ष्यसंकलकः`, depends ONLY on `C1+C7`, `0` unlabelled `until()`): parses Natural HoneySpeak witnesses (`HSX-1.0`, `Deva == IAST` bit-exact across `32` bilingual theorem families / `36` HoneySwarm kinds), checks `C7` stepping cleanliness, lowers to standalone `--orders 12` executables, and provides `15/15` `hsx_dispatch_v5`. |
| **C14** | `src/hsc_ast_parser.hny` | `hsa_` / `HSA_` | General Pure-HoneySpeak Tokenizer & Shunting-Yard AST Parser (`v1.3.0`, `वाक्यविन्यासः`, depends ONLY on `C1`, `0` unlabelled `until()`): 64-bucket hash tables, line-by-line `O(line)` tokenizer, `[a..b]` range literals (`..`), arbitrary-size BigInt literals, UTF-8 Devanagari/IAST/ASCII identifiers & strings, bilingual `यदि...तर्हि...अन्यथा`/`yadi...tarhi...anyathā` nested conditionals + 11 Sanskrit builtin aliases + `कार्यम्`/`पृच्छ`/`विभज्य`/`शेषः`/`अनन्तरम्`/`anantaram`/`after`, first-class Lists, full `at`, `supply`, and `-- choice` stepping enforcement for `until(...)`. |
| **C15** | `src/hsc_native_x86.hny` | `hsb_` / `HSB_` | Sovereign Single-Source Native Linux x86-64 `HNY64` ELF-64 Compiler (`v1.4.0`, `यन्त्रसंकलकः`, depends ONLY on `C1+C5+C14+C18`, `0` unlabelled `until()`): 85-routine zero-libc `HNY64` Arena runtime (`#82..#85` `arena_mark`/`arena_reset`/`arena_used`/`talk_frame` + `SYS_munmap` slab reclamation, `hsr_opt_prog` AST optimizer, self-tail-call optimization TCO, exact pow-2 `div`/`mod` strength reduction, persistent 7-worker `SYS_clone`+`SYS_futex` multi-arity parallel 2D holding pool, `#79..#81` `sign`/`divisors`/`digital_root`, inline x86-64 Tag-0/`MKLIST`/`AT` fast paths & fused comparison branches, arbitrary-precision BigInt `ratio`/`quotients`/`convergents`/`ratio^k`, native `whole()` CRT `#78`, `square(2)`/`hexagonal(2)`, `holding(B, [w,h], init)`, `file(path, [w,h], off)`, `along`/`here`/`zero`/`lift`/`total`/`[a..b]`, compile-time linear analyzer + exact $O((N+1)^3 \log T)$ modular affine matrix jumps to $T = 10^{30}$, `Tag-3 kind=5` Tuples, `HE-NLM-02` Text-as-number promotion, `O(N)` pow-2 BigInt shift, arbitrary-precision `Tag-3 kind=4` BigInt + 2-arg NUL-safe `bytes(val, n)`, `r13` memoization + place context, dynamic growable `SYS_mmap` heap, `gcd`/`lcm`, FIPS 180-4 SHA-256 `digest`, 2/3-arg `read`, Linux I/O/`buf_*`/`bcat_*`/`str_*`), 64-bucket tables, chunked `O(N log N)` linker, 8 KiB chunked emission, and `17/17` `hsb_dispatch_v6`. |
| **C16** | `src/hsc_desugar.hny` | `hsd_` / `HSD_` | Bilingual Sanskrit Language Frontend, Canonical Lowerer & Source Diagnostics (`v1.4.0`, depends ONLY on `C1+C14`, `0` unlabelled `until()`): multi-line folding, `स्थापय`/`let` local bindings with capture-avoiding substitution, nested `यदि...तर्हि...अन्यथा`, 13 Sanskrit builtin aliases, `उपयोगः`/`use` imports, `Deva == IAST` byte-exact canonical Honey V1 emission, and bilingual `file:line:col` caret diagnostics (`E001–E007`, `W008–W009`). |
| **C17** | `src/hsc_unified_silicon.hny` | `hsu_` / `HSU_` | Unified General-AST Silicon Backend (`v1.4.0`, depends ONLY on `C1+C4+C5+C6+C14`, `0` unlabelled `until()`): lowers arbitrary `C14` AST holding/rule expressions directly to Khronos SPIR-V 1.3 GPU shaders (`hsv_verify_spv=1`), live runnable 256-bit AVX2 8-lane SIMD x86-64 ELF-64 binaries (verified bit-exact vs `~/bin/hny`), and synthesizable Verilog-2001 RTL. |
| **C18** | `src/hsc_runtime_talk.hny` | `hsr_` / `HSR_` | Persistent Native Runtime, Turn-Scoped Arena & `C14` AST Optimizer (`v1.4.0`, depends ONLY on `C1+C5+C14`, `0` unlabelled `until()`): turn-scoped arena allocator with `SYS_munmap` overflow slab reclamation (`#82..#85`), bare-metal `--talk` (`LENGTH KIND\n<payload>0 end\n`) persistent daemon server ELF (`1.22 GiB` / `2,000` turns at flat `544 kB` `VmRSS`, `1.93 µs/turn`), and sound `C14` AST constant/algebraic/dead-branch/leaf-inline optimizer (`hsr_opt_prog`, wired into `C15`). |
| **C19** | `src/hsc_epistemic_engine.hny` | `hsq_` / `HSQ_` | Full Honey V1 Semantic & Epistemic Sovereignty Engine (`v1.4.0`, depends ONLY on `C1+C14`, `0` unlabelled `until()`): exact `~/bin/hny` parity on quasicrystal blocks/rotations (`square`..`twelve`, `block(n,c)`, ramified indices, `HE-TWO-01` walls), 12-base deterministic Miller-Rabin primes, `turn`/`order`/`whole_trace`, `know` CRT + choices + conflict witness, 23/23 ring orders, 16/16 `crystal`/`walls(w)`, and bare-metal `--orders N` order-independence verifier (`out/hsc_check.elf`). |
| **C20** | `src/hsc_epistemic_native.hny` | `hsqn_` / `HSQN_` | Native Epistemic, Quasicrystal & Number-Theory x86-64 Codegen (`v1.5.0`, depends ONLY on `C1+C5+C14`, `0` unlabelled `until()`): emits the `6,693 B` PIC x86-64 runtime block (`#86..#95`) wired into `C15` (`is_prime`, `primes`, `factors`, `mod_order`, `five`/`eight`/`ten`/`twelve`/`block(n,c)`/`rank`/`index`/`rotations` with `HE-TWO-01` walls, `know_solve` CRT, `crystal_check`) plus order-independent declarative `number`/`know`/`crystal`/`plant` auto-lowering (`101/101` live CPU parity vs `~/bin/hny`, `10/10` planted wall ELFs exit `3`). |

---

## 2. Canonical Bilingual Sanskrit Commands (`17/17` `Deva == IAST`)

| Devanagari | IAST | Target |
|---|---|---|
| `मधुवाक्संकलकः` | `madhuvāksaṃkalakaḥ` | HoneySpeakC 15-layer self-hosted compiler |
| `संकलकः` | `saṃkalakaḥ` | Master compiler pipeline |
| `वृक्षशोधनम्` | `vṛkṣaśodhanam` | Tree-shaking (minimal dependency closure) |
| `लङ्घनम्` | `laṅghanam` | Algebraic jump & holding lowering (`after T`) |
| `कणकूटः` | `kaṇakūṭaḥ` | Direct SPIR-V 1.3 GPU compute shader binary |
| `शिलायन्त्रम्` | `śilāyantram` | Direct silicon ELF-64 (x86-64 AVX2 + RISC-V RVV) |
| `परिपथजालम्` | `paripathajālam` | Direct synthesizable Verilog-2001 systolic netlist |
| `पदविभागः` | `padavibhāgaḥ` | C7 Source → IR parser & zero-slow-stepping linearity classifier |
| `घटिकाचक्रम्` | `ghaṭikācakram` | C8 Multi-prime NTT clock tower & exact Garner CRT (`HE-OPN-02`) |
| `षट्कोणम्` | `ṣaṭkoṇam` | C9 2D `hexagonal(2)`, 31-plane `HE-PCA-04`, Steel-Bar & `M_7` wheels |
| `प्रमाणपत्रम्` | `pramāṇapatram` | C10 6-standing Epistemic Judge ELF & Verilog RTL equivalence prover |
| `एकीकरणम्` | `ekīkaraṇam` | C10 Three-Layer HoneySpeak Nativity Unifier (live counts via `unify-summary --live`) |
| `क्षेत्रगणितम्` | `kṣetragaṇitam` | C11 Honey Model `v0.90` Electroweak, Alpha & Cyclotomic Silicon Compiler |
| `शिलावेगः` | `śilāvegaḥ` | C12 Native Silicon Batch & Topological Scouts (Fermat, AVX2 Sieve, Holo, SNF, Ico + SPIR-V) |
| `साक्ष्यसंकलकः` | `sākṣyasaṃkalakaḥ` | C13 Native HoneySpeak Witness Compiler (32 families / 36 kinds, Deva == IAST -> standalone `--orders 12`) |
| `वाक्यविन्यासः` | `vākyavinyāsaḥ` | C14 General Pure-HoneySpeak Tokenizer & Shunting-Yard AST Parser |
| `यन्त्रसंकलकः` | `yantrasaṃkalakaḥ` | C15 General-Purpose Native Linux x86-64 ELF-64 Compiler (`stdout` + recursion + CLI args) |

---

## 3. CLI & Native 17-Tool `honeyspeakc` MCP Usage

Prefer the native **`honeyspeakc` MCP v1.4.0 tools** (`hsc_compile`, `hsc_dispatch`, `hsc_compile_witness`, `hsc_parse`, `hsc_treeshake`, `hsc_jump`, `hsc_spirv`, `hsc_silicon`, `hsc_netlist`, `hsc_gate`, `hsc_self_host`, `hsc_audit_stepping`, `hsc_graphify`, `hsc_desugar`, `hsc_silicon_ast`, `hsc_talk_build`, `hsc_check`) or CLI:

```bash
cd /home/kingchipo/AGDEV/honeyspeakc

# Rebuild & verify ALL 11 sovereign bare-metal ELFs in one command (ZERO ~/bin/hny compilation dependency!)
./honeyspeakc.sh build-all --verify
./honeyspeakc.sh compile prog.hny [--resolve] [--lib-dir <dir>] [--talk] [--prim-kb 1024] -o /tmp/prog.elf [--allow-until] --verify --run -- 17 -25
./honeyspeakc.sh resolve prog.hny [--lib-dir <dir>] -o /tmp/linked.hny           # C16 recursive उपयोगः/use module linker (diamond dedup, E010/E011/E012)
./honeyspeakc.sh desugar prog.hny [--resolve] -o /tmp/canonical.hny              # C16 bilingual desugaring (स्थापय/let, उपयोगः/use, multi-line)
./honeyspeakc.sh build-talk-compiler --verify                                    # Self-hosted general --talk server compiler -> out/hsc_talk_compile.elf
./honeyspeakc.sh diag prog.hny                                                   # C16 bilingual file:line:col caret diagnostics (E001-E007, W008-W009)
./honeyspeakc.sh silicon-ast prog.hny --target avx2|spirv|verilog -o /tmp/out    # C17 general-AST -> SPIR-V 1.3 / live AVX2 ELF / Verilog RTL
./honeyspeakc.sh talk-build --demo -o /tmp/talk.elf                              # C18 bare-metal persistent --talk server ELF (flat 544 kB VmRSS)
./honeyspeakc.sh check prog.hny --orders 12                                      # C19 bare-metal Honey V1 epistemic & --orders N verifier
./honeyspeakc.sh build-compiler --verify                                         # True single-source v1.4.0 bootstrap: C1+C5+C14+C18+C15+progs/hsc_compile_cli.hny -> S0 -> S1 -> S2 == S3 (~0.72s!)
./honeyspeakc.sh build-silicon --verify                                          # Unified native C1..C12 GPU/SIMD/RTL/Jump/Dispatch compiler -> out/hsc_silicon.elf
./honeyspeakc.sh build-treeshaker --verify                                       # Self-hosted native tree-shaker -> out/hsc_treeshake.elf
./honeyspeakc.sh build-auditor --verify                                          # Self-hosted native stepping auditor -> out/hsc_audit_stepping.elf (~150x faster than AWK!)
./honeyspeakc.sh build-witness --verify                                          # Self-hosted native 32-family C13 witness compiler -> out/hsc_witness.elf
./honeyspeakc.sh build-graphify --verify                                         # Self-hosted native Graphify builder -> out/hsc_graphify.elf (~31x faster than AWK+jq!)
./honeyspeakc.sh build-desugar --verify                                          # Self-hosted C16 bilingual desugarer & diagnostics -> out/hsc_desugar.elf
./honeyspeakc.sh build-unified-silicon --verify                                  # Self-hosted C17 general-AST silicon backend -> out/hsc_unified_silicon.elf
./honeyspeakc.sh build-talk --verify                                             # Self-hosted C18 persistent --talk builder -> out/hsc_talk_builder.elf
./honeyspeakc.sh build-checker --verify                                          # Self-hosted C19 bare-metal epistemic verifier -> out/hsc_check.elf
./honeyspeakc.sh compile-sanskrit --target sandhi -o /tmp/sandhi.elf --verify   # Unmodified Layer 1 core.hny sandhi (10ms!)
./honeyspeakc.sh compile-sanskrit --target meter  -o /tmp/meter.elf  --verify   # Unmodified Layer 2 Anustubh meter (7ms!)
./honeyspeakc.sh compile-sanskrit --target rupa   -o /tmp/rupa.elf   --verify   # Unmodified Layer 3 Panini rupa_engine.hny (12ms!)
./honeyspeakc.sh compile-sanskrit --target word   -o /tmp/word.elf   --verify   # Unmodified Layer 4 paricaya_any 743 defs (57ms, runs 33ms!)
./honeyspeakc.sh compile-sanskrit --target digest -o /tmp/digest.elf --verify   # Unmodified Layer 10 script-invariant SHA-256 (7ms!)
./honeyspeakc.sh compile-sanskrit --target wav    -o /tmp/wav.elf    --verify   # Unmodified Layer 10 sd_wheel RIFF/WAVE 16-bit PCM WAV synth!
./honeyspeakc.sh compile-sanskrit --target export -o /tmp/export.elf --verify   # Unmodified Layer 11 world_export WGSL/GLSL/USDA 400 defs (26ms!)
./honeyspeakc.sh compile-sanskrit --target esfr   -o /tmp/esfr.elf   --verify   # Unmodified Layer 12 world_esfr 4D-ESFR WGSL 332 defs (21ms, runs 6ms!)

# Tree-shake any multi-MiB .hny bundle or the unified 3-layer ecosystem (>99% stripped, bit-exact)
./honeyspeakc.sh treeshake /path/to/bundle.hny '<entry_expr>' -o /tmp/min.hny --verify
./honeyspeakc.sh unify-shake '[todeva(jn(fromany("इति"), fromany("अपि"), 1)), hsx_cmd_id_v5("साक्ष्यसंकलकः"), hcr_term_id("वाहकः")]' -o /tmp/unified.hny --verify
./honeyspeakc.sh unify-summary --live

# Compile Natural-Language HoneySpeak Witnesses (C13 v0.4.2, 32 families, Deva == IAST)
./honeyspeakc.sh compile-witness "प्रमेयम् द्विमूलयोगः 100000 11 99989 सिद्धम् ।" -o /tmp/gb100k.hny --verify

# Parse raw HoneySpeak/Sanskrit -> IR / classify slow stepping / compile directly
./honeyspeakc.sh parse "beam(u) = 3 * u + 5 * along(u, 0) -- w=64 m=65537 after 1000000000000 seed=7" --emit ir
./honeyspeakc.sh parse "कणकूटः w=256 m=997 c0=3 cr=5 bias=7" --emit spirv -o /tmp/parsed.spv

# Direct Bare-Metal Silicon & SPIR-V 1.3 Emission (20 live ELFs + 6 SPIR-V 1.3 shaders)
./honeyspeakc.sh crt --target x86 --a 3 --seed 7 --ticks 1000000000000 -o /tmp/crt3.elf && /tmp/crt3.elf; echo $?
./honeyspeakc.sh hex --target spv --w 8 --h 8 --m 997 --c0 3 --cn 2 -o /tmp/hex2d.spv
./honeyspeakc.sh pca31 --sq 4 --hex 6 --ten 10 -o /tmp/pca31.elf && /tmp/pca31.elf; echo $?
./honeyspeakc.sh wheel --k 7 -o /tmp/wheel_m7.elf && /tmp/wheel_m7.elf; echo $?
./honeyspeakc.sh judge-elf --m1 4 --r1 1 --m2 6 --r2 3 --q 12 -o /tmp/judge.elf && /tmp/judge.elf; echo $?
./honeyspeakc.sh model-physics --target cpe-avx2 --p1 17 --p2 5 -o /tmp/cpe.elf && /tmp/cpe.elf; echo $?
./honeyspeakc.sh scout-silicon --target fermat-x86 --base 998244347 --count 8 -o /tmp/fermat.elf && /tmp/fermat.elf
./honeyspeakc.sh scout-silicon --target holo-x86 --base 1 --count 16 -o /tmp/holo.elf && /tmp/holo.elf
./honeyspeakc.sh scout-silicon --target ico-spv --r-sq 4 -o /tmp/ico.spv
./honeyspeakc.sh rtl-equiv --m 997 --c0 3 --cr 5 --cl 2 --seed 11

# Self-hosting Stage 0 -> Stage 1 == Stage 2 SHA-256 fixed point (15 layers), stepping audit, Graphify rebuild & full --orders 12 verification
./honeyspeakc.sh self-host
./honeyspeakc.sh audit-stepping --strict --c7-check
./honeyspeakc.sh graphify     # rebuild unified HoneySpeak+HoneySpeakC+HoneySwarm graphify-out/graph.json (0 Python)
./verify_all.sh 12
```

**Graphify-First Navigation:** Query **`graphify-local` MCP** (`query_graph`, `get_node`, `get_neighbors`, `affected`, `god_nodes`) before grepping `.hny` symbols across `honeyspeak`, `honeyspeakc`, or `HoneySwarm`, and run `./honeyspeakc.sh graphify` (or `hsc_graphify` MCP tool) after adding/editing libraries.

---

## 4. Mandatory Compiler Development Discipline

1. **Binary Emission Rule:** Always pack raw binaries as `[bigint_val, nbytes]` via `hsi_b1`/`hsi_u16le`/`hsi_u32le`/`hsi_u64le`/`hsi_cat*` and emit at the top-level `ask` with **`ask bytes(bin at [0], bin at [1])`** (never `text([0])`, which strips NUL bytes, and never wrap `bytes(...)` inside a helper function under `hny run --bytes`).
2. **Zero Slow Stepping:** Verify new compiler passes with `HONEY_TRACE=1` (`at once (in the slots)` / `0` `until` stepping) and `hny measure` (`100 of 100 orders` invariance).
3. **Law L1 + Pre-Run Prediction Sheets:** Write and SHA-256 hash `tests/NN_*.pred.md` → `.sha256` *before* running `tests/tNN_*.hny`; include planted-fault checks; run `./verify_all.sh 12` (0 failures, 0 collisions internally across 19 layers and across all 46 HoneySpeak v2.2.0 libs + HoneySwarm).
4. **Checklist & Local Commit:** Close every session via `agent-checklist` (`CHECKLIST_honeyspeakc/records/`) judged by `check.sh`, commit locally by explicit filenames, never push without founder leave.
