---
name: honeyswarm
description: Operate, verify, teach, draw 8K/3D worlds, compact, and federate HoneySwarm (मधुसमूहः / madhusamūhaḥ) in ~/AGDEV/HoneySwarm — pure-HoneySpeak v0.30.0 Zero-Trust Twelve-Order GPU+CPU+C12–C20-Silicon proof/refutation swarm (143 unified libs over HoneySpeak v2.3.0 46 libs + HoneyMind v6.0.0 67 libs + 30 HoneySwarm libs / 90 slim / 163 ecosystem libs with HoneySpeakC v1.5.0 C1–C20, 7/7 bare-metal x86-64 ELFs incl. C18 flat-RAM out/hsw_talk_bee.elf & out/hsw_talk_witness.elf, C16–C19 sovereign CLI & --hsc-check dual-engine gate, 12 Complete Orders across 31 planes, 36 theorem kinds, 32 bilingual C13 witness families, 12 Honey-Model inbox audits, 1.07B Fermat + 10M Goldbach runway, 93+ sealed prediction sheets, hny carry federation, flat-RAM Command Center & Studio UI).
---

# HoneySwarm (`मधुसमूहः` / `madhusamūhaḥ`) — Pure-HoneySpeak Swarm Intelligence

**Location:** `/home/kingchipo/AGDEV/HoneySwarm/` (live Command Center at `http://127.0.0.1:8788`, Studio at `/studio`).  
**Stack:** **143 unified pure-HoneySpeak libraries** (`46` HoneySpeak `v2.3.0` + `67` HoneyMind `v6.0.0` + `30` HoneySwarm `v0.30.0` libs via single source-of-truth `lib_manifest.sh`; `90` slim `swarm_fast.hny`, `31,982+` unique symbols, **`0` collisions across all `163` ecosystem libs** incl. HoneySpeakC `v1.5.0` `C1–C20`, **`0` unlabelled `until()`**, **7/7 pre-compiled bare-metal x86-64 ELFs** (`5` CLI + `2` Layer `C18` persistent flat-RAM `--talk` servers `out/hsw_talk_bee.elf` & `out/hsw_talk_witness.elf` with `0 kB` RSS drift and `100%` SHA-256 parity), **Twelve Complete Orders of Bees** `whole(4,3)=12` across `31` `HE-PCA-04` planes, **36 anchored theorem kinds** (`Kinds 1–36`, incl. `S16` Honey-Model v0.90, `S19` `univ_finite`/`snf_obstruction`/`korselt_carmichael`/`tower_lift_nogo`, and `S22` `holonomy_gap`/`harper_hall`/`gluing_obstruction`/`icosahedral_shell`), **32 bilingual HoneySpeakC `C13` witness families**, **Layer `S17` Model Atophogee** (`5/5` immunity), **Layer `S18` Power Prompt v3**, **Layer `S21` Domain-Blind Law Synthesis**, **Layer `S23` 434-Open-Problem Readiness Planner** (`/api/open-problems`), **Layer `S24` Sovereign Bee Foundry** & **Layer `S26` Theorem Meta-Compiler**, **Layer `S30` Mereology**, **Layer `C12 v0.5` bare-metal topological Silicon Scout**, `1.07B` (`2^{30}`) Fermat + `10M` Goldbach RTX wide-grid runway, **F4/F9/F10/F11/S36 True-3D Crystal, Compartment & Multi-View 3DGS Scene Synthesizer** (`0%` photo pasting), **93+ pre-run SHA-256 prediction sheets**, **ZERO Python**).  
**Primary Language & Compiler Alignment:** All swarm math, proofs, frontier generation, Q&A humanization, and WordNet disambiguation live in pure HoneySpeak (`.hny`), aligned with **HoneySpeak `v2.3.0`** (`honeyspeak`) and **HoneySpeakC `v1.5.0`** (`honeyspeakc` tree-shaking, C18 persistent `--talk` servers, C16–C19 tooling, and jump-first discipline).

---

## 1. Zero-Trust Epistemic Invariants (Laws ZT-1..ZT-4 & Law L1)

1. **ZT-1 (Quarantine Only):** GPU Scout, peer `hny carry`, and training math claims enter `state/claims_active.tsv` strictly as `UNPROVED`.
2. **ZT-2 (Strict Anchored Firewall & Peer Distrust):** Neither GPU leads nor native ELF candidates nor peer broadcasts enter `proven_core.tsv`; every proof is independently re-gated on CPU via `swarm_gate.sh --standalone --orders 12 --assert-pass` (stock `~/bin/hny` referee, with optional additive `--hsc-check` Layer `C19` bare-metal cross-check).
3. **ZT-3 (Refute-First):** Counterexample search runs before proof synthesis; refuted claims store executable counterexample witnesses in `state/flow_refused/` and `state/refuted_claims.tsv`.
4. **ZT-4 (Cryptographic Seal):** Every row in `state/proven_core.tsv` matches its on-disk sharded witness (`state/flow_kept/<hh>/...`) via 1-shot `sha256sum -c`.
5. **Learned ≠ Decided:** Curriculum and Role-3 WordNet triples live strictly in `state/regions/reg_6.tsv` (`standing=4`, **`0` `proven_core.tsv` writes**).

---

## 2. Core Operations (`honeyswarm.sh` & `swarm_improve.sh`)

```bash
cd /home/kingchipo/AGDEV/HoneySwarm

# Status, doctor, 7/7 native acceleration (5 CLI ELFs + 2 C18 flat-RAM --talk servers), Twelve-Order controls, snapshot-safe daemon & flat-RAM Web UI (:8788 + /studio)
./honeyswarm.sh build-native [--verify]    # Pre-compile 7 bare-metal x86-64 ELFs (out/hsw_{open_planner,law_synth,orders,frontier,topo_provers,talk_bee,talk_witness}.elf, HSW_NATIVE=auto|1|0, up to 153x speedup, 100% SHA-256 parity, flat_ram=1)
./honeyswarm.sh doctor [--json]
./honeyswarm.sh status
./honeyswarm.sh orders [status|plan] [--json]
./honeyswarm.sh hunt-conjectures --queue
./honeyswarm.sh audit-hive [--json]
./honeyswarm.sh reflect
./honeyswarm.sh inbox-audit all --jobs 4   # All 12 submissions (PNI..GBR + TBO)
./swarm_improve.sh start --bees 24 --batch 16 --gpu 1 --vram 2048 --interval 2 --max-waves 0 --vision-every 25 --reflect-every 20 --audit-every 50 --atophogee-every 60
./ui.sh start 8788

# HoneySpeakC v1.5.0 Sovereign Compiler & Dual-Engine Epistemic Bridges (C16–C19)
./honeyswarm.sh check-epistemic <file.hny> --orders 12 [--assert-pass]   # Layer C19 bare-metal out/hsc_check.elf
./honeyswarm.sh resolve <file.hny> -o <out.hny>                          # Layer C16 recursive उपयोगः/use linker + स्थापय/let desugaring
./honeyswarm.sh diag <file.hny>                                          # Layer C16 E001–E012 file:line:col diagnostics
./honeyswarm.sh silicon-ast <in.hny> --target <ir|spirv|avx2|verilog> -o <out>  # Layer C17 general-AST silicon
./honeyswarm.sh compile-talk <in.hny> -o <out.elf> [--allow-until]       # Layer C18 persistent flat-RAM --talk server
./swarm_gate.sh <witness.hny> --standalone --orders 12 --assert-pass [--hsc-check]

# Humanized Closed-Loop Q&A + S12 NL Math Synthesis (DECIDED > REFUTED > LEARNED > GAP_OPEN)
./honeyswarm.sh ask-swarm "Is 998244353 prime?"
./honeyswarm.sh ask-swarm "Compose primes 5 and 7"
./honeyswarm.sh open-plan [--json] [--limit 24] [--queue]
./honeyswarm.sh silicon-scout --base 998244347 --count 16 --queue
./honeyswarm.sh silicon-scout-topo --target holo-x86 --base 1 --count 16 --queue

# Zero-Trust Learning Curriculum (Tracks 1-8 incl. Full 4,013-theorem Honey-Model Canon + 144-concept STEM pool, 0 proven_core writes)
./honeyswarm.sh curriculum-status
./honeyswarm.sh curriculum-ingest track4   # Full Honey-Model Canon (8,886 triples)
./honeyswarm.sh curriculum-ingest all

# Native HoneySpeak Witness Compilation (HoneySpeakC C13), Migration & 8K HoneySpeak World Drawing
./honeyswarm.sh witness-compile "प्रमेयम् फर्मा 998244353 सिद्धम् ।" --verify
./honeyswarm.sh witness-status
./honeyswarm.sh witness-migrate --limit 25
./honeyswarm.sh draw-world /path/to/out_8k.png --8k --aa 4

# Directives, HoneySpeakC tree-shaking/silicon bridge, stepping audit, compaction & witness packing
./honeyswarm.sh direct "fermat mod 998244353" --kind prove_or_refute --priority 1 --budget 5
./honeyswarm.sh direct "goldbach check 100000" --kind prove_or_refute --priority 1 --budget 4
./honeyswarm.sh direct "comp_cyclo_crt 5 7" --kind prove_or_refute --priority 1 --budget 4
./honeyswarm.sh direct "twelve_disc 7" --kind prove_or_refute --priority 1 --budget 4
./honeyswarm.sh ask 'bytes(todeva(jn(fromany("इति"), fromany("अपि"), 1)))' --shake --bytes
./honeyswarm.sh compile-silicon scout-silicon --target fermat-x86 --base 998244347 --count 16 -o /tmp/scout.elf
./honeyswarm.sh audit-stepping
./honeyswarm.sh direct-manage <DIR_ID> <activate|pause|queue|boost|reset|priority|archive>
./honeyswarm.sh compact-ledgers
./honeyswarm.sh pack-witnesses --keep-recent 2000

# Live Zero-Trust peer federation over `hny carry`
./honeyswarm.sh carry-peer add <IP:PORT>
./honeyswarm.sh carry-peer start <BIND_IP:PORT>
./honeyswarm.sh carry-test

# Master Law L1 --orders 12 verification (93+ pre-run SHA-256 prediction sheets, 0 Python)
./verify_all.sh --full
```

---

## 3. Rules & Boundaries

- Never touch read-only upstream repos (`HoneyDev/`, `AGDEV/honeyspeak/`, `AGDEV/honeymind/`).
- Never mutate `state/` ledgers without kernel `flock` (`lib_lock.sh` / `state/.swarm_state.lock`).
- Never delete files — archive superseded files/backups to `_to_delete/`.
- Prefer `honeyspeakc.sh treeshake` when extracting minimal standalone HoneySpeak slices from `swarm143.hny` (`~4.9 MiB → ~11 KiB`, `> 99%` stripped).
- **Graphify-First Navigation:** Query **`graphify-local` MCP** (`query_graph`, `get_neighbors`, `affected`, `god_nodes`) before grepping symbols across `HoneySwarm/src/hsw_*.hny`, and refresh `/home/kingchipo/AGDEV/honeyspeakc/graphify-out/graph.json` via `/home/kingchipo/AGDEV/honeyspeakc/build_graphify.sh` after editing `.hny` swarm libraries.
- Close every session with `CHECKLIST_honeyswarm/` judged by Honey V1 (`check.sh`), commit locally by explicit filenames, never `git push` without founder leave.
