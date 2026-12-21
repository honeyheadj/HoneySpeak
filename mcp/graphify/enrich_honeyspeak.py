#!/usr/bin/env python3
"""Enrich Graphify's honeyspeak graph.json with all 38 unified HoneySpeak .hny
libraries, 12 verified Sanskrit examples, ~4,600 symbols, and defines/calls/imports edges.

Lives in ~/HoneyDev/graphify/ (never inside ~/AGDEV/honeyspeak/).
Deterministic, offline, stdlib-only.
"""
import json
import os
import re
import sys

UNIFIED_LIBS = [
    ("src/unified/core.hny", "L1-L2 Core & Sandhi", 10),
    ("src/unified/sandhi_tools.hny", "L1-L2 Core & Sandhi", 10),
    ("src/unified/rupa_engine.hny", "L1-L2 Core & Sandhi", 10),
    ("src/vcheck.hny", "L3-L4 Sanskrit Grammar & Scene", 11),
    ("src/speak.hny", "L3-L4 Sanskrit Grammar & Scene", 11),
    ("src/scene.hny", "L3-L4 Sanskrit Grammar & Scene", 11),
    ("src/tour.hny", "L3-L4 Sanskrit Grammar & Scene", 11),
    ("src/unified/gfx.hny", "L5 2D/3D Graphics & Film", 12),
    ("src/unified/film.hny", "L5 2D/3D Graphics & Film", 12),
    ("src/unified/tour3d.hny", "L5 2D/3D Graphics & Film", 12),
    ("src/unified/native_crystal.hny", "L6 Native Honey V1", 13),
    ("src/unified/native_media.hny", "L6 Native Honey V1", 13),
    ("src/unified/native_sound_agent.hny", "L6 Native Honey V1", 13),
    ("src/unified/native_frontier.hny", "L6 Native Honey V1", 13),
    ("src/unified/native_physics.hny", "L6 Native Honey V1", 13),
    ("src/unified/api_object_closure.hny", "L7 Honey API Math", 14),
    ("src/unified/api_ganita_proofs.hny", "L7 Honey API Math", 14),
    ("src/unified/api_algebra_dynamics.hny", "L7 Honey API Math", 14),
    ("src/unified/api_primes_spectral.hny", "L7 Honey API Math", 14),
    ("src/unified/api_panini_discover.hny", "L7 Honey API Math", 14),
    ("src/unified/api_panini_compile.hny", "L7 Honey API Math", 14),
    ("src/unified/hx_trust_laws.hny", "L8 Honey Extract", 15),
    ("src/unified/hx_movers_exact.hny", "L8 Honey Extract", 15),
    ("src/unified/hx_crystal_memory.hny", "L8 Honey Extract", 15),
    ("src/unified/hx_solids_waves.hny", "L8 Honey Extract", 15),
    ("src/unified/mem_geom_ntt.hny", "L9 HoneyMem", 16),
    ("src/unified/mem_curve_interval.hny", "L9 HoneyMem", 16),
    ("src/unified/mem_rank_plan.hny", "L9 HoneyMem", 16),
    ("src/unified/snd_pcm_dict.hny", "L10 HoneySound", 17),
    ("src/unified/lt_engine_clocks.hny", "L10 HoneySound", 17),
    ("src/unified/pc_light_circuits.hny", "L10 HoneySound", 17),
    ("src/unified/bp_save_audit.hny", "L10 HoneySound", 17),
    ("src/unified/im_plane_search.hny", "L11 HoneyMind", 18),
    ("src/unified/im_context_tower.hny", "L11 HoneyMind", 18),
    ("src/unified/im_flow_epistemic.hny", "L11 HoneyMind", 18),
    ("src/unified/im_rule_induce.hny", "L11 HoneyMind", 18),
    ("src/unified/im_plant_measure.hny", "L11 HoneyMind", 18),
    ("src/unified/im_memory_near.hny", "L11 HoneyMind", 18),
    ("src/unified/world_physics.hny", "L12 World Engine", 19),
    ("src/unified/world_pbr.hny", "L12 World Engine", 19),
    ("src/unified/world_scene_graph.hny", "L12 World Engine", 19),
    ("src/unified/world_camera.hny", "L12 World Engine", 19),
    ("src/unified/world_export.hny", "L12 World Engine", 19),
    ("src/unified/world_esfr.hny", "L12 World Engine", 19),
    ("src/unified/world_audio.hny", "L12 World Engine", 19),
]

# Honey V1 keywords / builtins (not HoneySpeak library calls)
HNY_BUILTINS = {
    "ask", "at", "after", "along", "and", "or", "not", "div", "mod", "zero",
    "length", "text", "bytes", "ratio", "total", "until", "now", "when",
    "where", "flow", "on", "of", "in", "by", "from", "to", "with", "over",
    "read", "lift", "place", "places", "tick", "ticks", "sound", "pitch",
    "true", "false", "min", "max", "abs", "pow", "gcd", "lcm", "all", "any",
    "count", "sum", "prod", "map", "filter", "fold", "range", "concat",
}

DEF_RE = re.compile(
    r"^\s*([A-Za-z_][A-Za-z0-9_]*)\s*(?:\(([^)]*)\))?\s*=(?!=)\s*(.*)$"
)
IDENT_RE = re.compile(r"\b([A-Za-z_][A-Za-z0-9_]*)\b")


def strip_strings_and_comments(line: str) -> str:
    """Remove string literals and `--` comments cleanly."""
    out = []
    in_str = False
    i = 0
    n = len(line)
    while i < n:
        ch = line[i]
        if in_str:
            if ch == '"':
                in_str = False
            i += 1
        else:
            if ch == '"':
                in_str = True
                out.append(" ")
                i += 1
            elif ch == "-" and i + 1 < n and line[i + 1] == "-":
                break
            else:
                out.append(ch)
                i += 1
    return "".join(out)


def slug(rel_path: str) -> str:
    return re.sub(r"[^A-Za-z0-9]+", "_", rel_path).strip("_").lower()


def main() -> int:
    if len(sys.argv) != 3:
        print("usage: enrich_honeyspeak.py <honeyspeak_repo> <graph_json>", file=sys.stderr)
        return 2
    repo = os.path.abspath(sys.argv[1])
    graph_path = os.path.abspath(sys.argv[2])

    with open(graph_path, encoding="utf-8") as f:
        graph = json.load(f)

    # Remove any previous enrichment (idempotent re-runs)
    base_nodes = [n for n in graph.get("nodes", []) if not n.get("id", "").startswith("hny_")]
    base_node_ids = {n["id"] for n in base_nodes}
    base_links = [
        e for e in graph.get("links", [])
        if e.get("source") in base_node_ids and e.get("target") in base_node_ids
    ]

    max_comm = max((n.get("community", 0) for n in base_nodes), default=0)
    comm_offset = max_comm + 1

    # Gather all 38 unified libraries + all examples/*.hny
    files = []
    for rel_p, layer, comm_base in UNIFIED_LIBS:
        full_p = os.path.join(repo, rel_p)
        if os.path.isfile(full_p):
            files.append((rel_p, full_p, layer, comm_offset + (comm_base - 10), "library"))

    examples_dir = os.path.join(repo, "examples")
    if os.path.isdir(examples_dir):
        for fname in sorted(os.listdir(examples_dir)):
            if fname.endswith(".hny"):
                rel_p = f"examples/{fname}"
                files.append((rel_p, os.path.join(examples_dir, fname), "Examples", comm_offset + 9, "example"))

    new_nodes = []
    new_links = []
    seen_edges = {(e["source"], e["target"], e.get("relation", "")) for e in base_links}

    def add_edge(src, tgt, rel, ctx, sf, loc):
        key = (src, tgt, rel)
        if key in seen_edges or src == tgt:
            return
        seen_edges.add(key)
        new_links.append({
            "source": src,
            "target": tgt,
            "relation": rel,
            "_origin": "ast",
            "confidence": "EXTRACTED",
            "confidence_score": 1.0,
            "context": ctx,
            "source_file": sf,
            "source_location": loc,
            "weight": 1.0,
        })

    # Pass 1: extract file nodes and all symbol definitions
    sym_to_id = {}      # symbol_name -> node_id (library symbols preferred)
    sym_to_file = {}    # symbol_name -> file_node_id
    parsed_defs = []    # (sym_id, sym_name, params_set, rhs_clean, rel_p, lineno, file_id)
    file_asks = []      # (file_id, rel_p, lineno, expr_clean)
    file_nodes_by_rel = {}

    for rel_p, full_p, layer, comm, role in files:
        fid = f"hny_file_{slug(rel_p)}"
        file_nodes_by_rel[rel_p] = fid
        new_nodes.append({
            "id": fid,
            "label": rel_p,
            "_origin": "ast",
            "community": comm,
            "file_type": "code",
            "metadata": {"language": "honey", "kind": "file", "role": role, "layer": layer},
            "norm_label": rel_p,
            "source_file": rel_p,
            "source_location": "L1",
        })

        with open(full_p, encoding="utf-8") as fh:
            for lineno, raw_line in enumerate(fh, start=1):
                clean = strip_strings_and_comments(raw_line).strip()
                if not clean:
                    continue
                if clean.startswith("ask "):
                    file_asks.append((fid, rel_p, lineno, clean[4:]))
                    continue
                m = DEF_RE.match(clean)
                if not m:
                    continue
                sym = m.group(1)
                params_str = m.group(2)
                rhs = m.group(3)
                is_fn = params_str is not None
                params = {p.strip() for p in (params_str or "").split(",") if p.strip()}
                sid = f"hny_sym_{slug(rel_p)}_{sym}" if role == "example" else f"hny_sym_{sym}"
                # Keep first definition if duplicate in examples
                if sid in {n["id"] for n in new_nodes}:
                    continue
                node = {
                    "id": sid,
                    "label": f"{sym}()" if is_fn else sym,
                    "_callable": is_fn,
                    "_origin": "ast",
                    "community": comm,
                    "file_type": "code",
                    "metadata": {
                        "language": "honey",
                        "kind": "honey_function" if is_fn else "honey_binding",
                        "layer": layer,
                    },
                    "norm_label": f"{sym}()" if is_fn else sym,
                    "source_file": rel_p,
                    "source_location": f"L{lineno}",
                }
                new_nodes.append(node)
                add_edge(fid, sid, "defines", "definition", rel_p, f"L{lineno}")
                if role == "library" or sym not in sym_to_id:
                    sym_to_id[sym] = sid
                    sym_to_file[sym] = fid
                parsed_defs.append((sid, sym, params, rhs, rel_p, lineno, fid))

    # Pass 2: call edges between symbols + cross-file import edges
    for sid, sym, params, rhs, rel_p, lineno, fid in parsed_defs:
        for ident in set(IDENT_RE.findall(rhs)):
            if ident == sym or ident in params or ident in HNY_BUILTINS:
                continue
            target_id = sym_to_id.get(ident)
            if target_id:
                add_edge(sid, target_id, "calls", "call", rel_p, f"L{lineno}")
                target_fid = sym_to_file.get(ident)
                if target_fid and target_fid != fid:
                    add_edge(fid, target_fid, "imports_from", "import", rel_p, f"L{lineno}")

    for fid, rel_p, lineno, expr in file_asks:
        for ident in set(IDENT_RE.findall(expr)):
            if ident in HNY_BUILTINS:
                continue
            target_id = sym_to_id.get(ident)
            if target_id:
                add_edge(fid, target_id, "calls", "ask", rel_p, f"L{lineno}")
                target_fid = sym_to_file.get(ident)
                if target_fid and target_fid != fid:
                    add_edge(fid, target_fid, "imports_from", "import", rel_p, f"L{lineno}")

    # Pass 3: bridge tree-sitter bash nodes (honeyspeak.sh / honeyspeak_gate.sh) -> HoneySpeak libs & functions
    if "honeyspeak" in base_node_ids:
        for rel_p, _, _, _, role in files:
            if role == "library":
                add_edge("honeyspeak", file_nodes_by_rel[rel_p], "imports_from", "library_stack", "honeyspeak.sh", "L12")
    if "honeyspeak_gate" in base_node_ids and "honeyspeak" in base_node_ids:
        add_edge("honeyspeak_gate", "honeyspeak", "imports_from", "gate_stack", "honeyspeak_gate.sh", "L1")

    # Scan honeyspeak.sh bash functions for calls into HoneySpeak library symbols
    cli_path = os.path.join(repo, "honeyspeak.sh")
    if os.path.isfile(cli_path):
        bash_fn_by_name = {
            n["label"].rstrip("()"): n["id"]
            for n in base_nodes
            if n.get("source_file") == "honeyspeak.sh" and n.get("metadata", {}).get("kind") == "bash_function"
        }
        cur_fn = None
        with open(cli_path, encoding="utf-8") as fh:
            for lineno, line in enumerate(fh, start=1):
                fm = re.match(r"^\s*([A-Za-z_][A-Za-z0-9_]*)\s*\(\)\s*\{", line)
                if fm:
                    cur_fn = fm.group(1)
                    continue
                if line.startswith("}"):
                    cur_fn = None
                    continue
                if cur_fn and cur_fn in bash_fn_by_name:
                    for ident in set(IDENT_RE.findall(line)):
                        if len(ident) >= 4 and ident in sym_to_id:
                            add_edge(bash_fn_by_name[cur_fn], sym_to_id[ident], "calls", "cli_dispatch", "honeyspeak.sh", f"L{lineno}")

    graph["nodes"] = base_nodes + new_nodes
    graph["links"] = base_links + new_links

    with open(graph_path, "w", encoding="utf-8") as f:
        json.dump(graph, f, ensure_ascii=False, indent=2)

    lib_count = sum(1 for _, _, _, _, r in files if r == "library")
    ex_count = sum(1 for _, _, _, _, r in files if r == "example")
    sym_count = sum(1 for n in new_nodes if n["id"].startswith("hny_sym_"))
    print(
        f"[honeyspeak-hny] enriched {graph_path}: "
        f"{len(graph['nodes'])} total nodes ({lib_count} libs, {ex_count} examples, {sym_count} HoneySpeak symbols, {len(base_nodes)} bash), "
        f"{len(graph['links'])} total edges"
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
