#!/usr/bin/env python3
"""Smoke test of the honey server over stdio: python3 test_server.py

Each case calls one tool the way a client does and checks a phrase in the reply.
It reads the record only; it changes nothing.
"""
import json
import os
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))

CASES = [
    ("honey_define", {"term": "wall"}, ["STANDING of an answer", "MODEL DICTIONARY"]),
    ("honey_define", {"term": "walls"}, ["WORD of Honey Lang 2", "`walls`"]),
    ("honey_define", {"term": "seeds"}, ["shown under \"seed\""]),
    ("honey_define", {"term": "crystals"}, ["shown under \"crystal\"", "UNDER \"crystals\" ITSELF"]),
    ("honey_define", {"term": "along"}, ["WORD of Honey Lang 2", "where that program uses it"]),
    ("honey_define", {"term": "tick"}, ["DEVELOPER GLOSSARY"]),
    ("honey_define", {"term": "expect"}, ["HX WORD", "HX_REFERENCE.md"]),   # hx 1.0: its words are in the printed reference
    ("honey_define", {"term": "frequency"}, ["is not defined", "used inside the definitions"]),
    ("honey_define", {"term": "berth"}, ["is not defined", "Do not reason"]),
    ("honey_language", {"section": "7"}, ["LANGUAGE.md:", "Commands"]),
    ("honey_language", {"section": "Commands"}, ["Commands"]),
    ("honey_language", {"section": "no such heading zz"}, ["No heading", "Every word"]),
    ("honey_language", {"search": "orders"}, ["LANGUAGE.md:", "§"]),
    ("honey_language", {"search": "along"}, ["`along`"]),
    ("honey_language", {"section": "1.2", "doc": "canon_ground"}, ["CANON_GROUND.md:", "HE-GPU-02"]),
    ("honey_language", {}, ["exactly one of"]),
    ("honey_language", {"search": "x", "doc": "nope"}, ["doc must be one of"]),
    ("honey_result", {"id": "HE-1"}, ["STATUS:"]),
    ("honey_versions", {}, ["registry:"]),
    ("honey_drift", {}, ["checks agree and are not shown"]),
    ("honey_drift", {"all": True}, ["agree  "]),
    # 0.3: reading less, running more
    ("honey_language", {"section": "9"}, ["its opening and its headings follow", "Every word"]),
    ("honey_language", {"section": "9", "whole": True}, ["`zero`"]),
    ("honey_language", {"lines": "1-3"}, ["LANGUAGE.md:1-3"]),
    ("honey_language", {"section": "Guard", "doc": "status"}, []),
    ("honey_language", {"search": "F24_along_sum_30", "doc": "costs"}, ["CANON_COSTS.md:"]),
    ("honey_run", {"program": "ask 10 div 2 + 3"}, ["written in brackets", "exit code 1"]),
    ("honey_run", {"file": "Honey Lang2/honey/programs/spec/2.1.hny", "expect": True}, ["same as", "byte for byte"]),
    ("honey_run", {"file": "Honey Lang2/honey/programs/spec/6.20.hny"}, ["[brief:", "given brief because"]),
    ("honey_run", {"file": "Honey Lang2/honey/programs/spec/6.20.hny", "brief": False}, ["rests on"]),
    ("honey_run", {"file": "skills-revised/honey-lang-2/examples/03_a_list_grown_in_a_base.hny",
                   "joins": ["Honey Lang2/honey/lib/lists.hny"], "expect": True}, ["same as"]),
    ("honey_run", {"program": "sq = square(2)\nz0 = holding(sq, [64, 64], 0)\nd(u) = u + along(u, 0)\nr = d(z0 + 1) after 5\nask total(read(r, 2, 8))",
                   "trace": True}, ["TRACE:", "at once", "peak memory"]),
    ("honey_compare", {"folder": "skills-revised/honey-lang-2/light_engine/examples/crystal"}, ["5 same, 0 differ"]),
    ("honey_compare", {"folder": "Honey Lang2/honey/programs/spec", "pattern": "2.*.hny"}, [" same, 0 differ", "the record names it `program`"]),
    ("honey_compare", {"files": ["skills-revised/honey-lang-2/examples/03_a_list_grown_in_a_base.hny"]}, ["0 same, 1 differ", "library joined"]),
    ("honey_compare", {"folder": "skills-revised/honey-lang-2/graphics/examples", "values": True,
                       "joins": {"chain_check.hny": ["skills-revised/honey-lang-2/graphics/library/honey_gfx.hny"],
                                 "forms_check.hny": ["skills-revised/honey-lang-2/graphics/library/honey_gfx.hny"]}}, ["2 same, 0 differ"]),
    ("honey_run", {"file": "skills-revised/honey-lang-2/graphics/examples/forms_check.hny", "mode": "values", "expect": True,
                   "joins": ["skills-revised/honey-lang-2/graphics/library/honey_gfx.hny"]}, ["14 lines, byte for byte"]),
    ("honey_run", {"file": "skills-revised/honey-lang-2/graphics/examples/chain_check.hny", "orders": 3,
                   "joins": ["skills-revised/honey-lang-2/graphics/library/honey_gfx.hny"]}, ["other orders"]),
    ("honey_versions", {"commits": 1}, ["LAST 1 COMMITS", "Honey Lang2:", "hny built"]),
    ("honey_audit", {"what": "whirlpool"}, ["whirlpool:", "P1 159 confirmed", "walls:"]),
    # 0.6: a step is never silent. The same question four ways: walked, stepped over places, jumped, and the walk named
    ("honey_run", {"program": "s(i, a) = [i + 1, (a * 3 + 1) mod 1000003]\nt(i, a) = zero(i - 20000)\nask until(s(0, 1), t) at 1"},
     ["decided  784670", "STEPPED, no choice named: `s` walked 20,000 ticks"]),
    ("honey_run", {"program": "sq = square(2)\nu0 = read(holding(sq, [8, 8], 0) + 1, 1000003, 1)\ns(u, o) = [3 * u + o, o]\nr = (s(u0, u0) after 20000) at 0\nask r at [0, 0]"},
     ["decided  784670", "STEPPED, no choice named: `r` stepped 20,000 ticks over its places"]),
    ("honey_run", {"program": "sq = square(2)\ny0 = read(holding(sq, [8, 8], 0) + 3, 1000003, 1)\ng(u) = 3 * u\ny = g(y0) after 20000\nx = (y + (-1)) * 500002\nask x at [0, 0]"},
     ["decided  784670", "\nNothing stepped.\n"]),
    ("honey_run", {"program": "s(i, a) = [i + 1, (a * 3 + 1) mod 1000003]\nt(i, a) = zero(i - 20000)\nr = until(s(0, 1), t) at 1   -- choice s: walked to test the name\nask r"},
     ["decided  784670", "Stepped by choice: `s` walked 20,000 ticks (walked to test the name)."]),
    # a masked rule is at once at every place and still stepped 40 ticks: at once says nothing of the ticks
    ("honey_run", {"program": "sq = square(2)\nz0 = holding(sq, [64, 64], 0)\ng(u, m) = [(u * (1 - m) + along(u, 0) + 1) mod 251, m]\nr = (g(z0 + 1, z0) after 40) at 0\nask r at [0, 0]", "trace": True},
     ["1 of them stepped more than one tick", "STEPPED, no choice named: `r` stepped 40 ticks"]),
    ("honey_compare", {"folder": "skills-revised/honey-lang-2/examples", "pattern": "1*.hny"}, ["2 same, 0 differ", "Every step is named with its reason (1 programs)"]),
    ("honey_shape", {"object": "one number on a clock", "linear": "3 a + 1", "choice": "none", "ticks": 2000000}, ["1. JUMP.", "HE-FLR-03 is proved", "06_read_at_any_tick"]),
    ("honey_shape", {"object": "a loop over the cells", "linear": "none", "choice": "a < b", "places": 4096}, ["1. EVERY PLACE AT ONCE.", "names a procedure"]),
    ("honey_shape", {"object": "a clock"}, ["Missing: linear, choice"]),
    ("honey_define", {"term": "stepping"}, ["METHOD WORD", "Right only for a choice"]),
    ("honey_language", {"doc": "agent_prompt", "search": "Composing objects"}, ["AGENT_PROMPT.md:"]),
    # 0.5: HoneyMind writes the program; the judge answers
    ("honey_plant", {"request": "the gcd of 84 and 36"}, ["ask gcd(84, 36)", "decided  12"]),
    ("honey_plant", {"request": "a number is 3 mod 7 and it is 4 mod 9; what is it mod 63?"}, ["know n = 3 mod 7", "n mod 63 = 31"]),
    ("honey_plant", {"request": "a number is 1 mod 4 and it is 2 mod 4; what is it mod 4?"}, ["a wall", "line 2", "line 3"]),
    # 0.7: the classical terms are in the planter's forms, so this request is no longer silent; one that is
    ("honey_plant", {"request": "the greatest common divisor of 12 and 18"}, ["ask gcd(12, 18)", "decided  6"]),
    ("honey_plant", {"request": "what colour is the sky"}, ["silent", "HoneyMind is silent here"]),
    # 0.7: the Honey API's unified object, asked briefly
    ("honey_object", {"do": "tally"}, ["the closure with nothing planted", "decided"]),
    ("honey_object", {"find": "wholes [4, 6]"}, ["ask wholes([4, 6])", "decided  24"]),
    ("honey_object", {"question": "number n\nknow n = 3 mod 7\nknow n = 4 mod 9\nask n mod 63"}, ["decided  n mod 63 = 31"]),
    ("honey_object", {"question": "ask one at 8"}, ["a choice", "8 options"]),
    # 0.8: Honey 1.0 and Honey Extract 1.0: the object held to its word, and an equation asked in words
    ("honey_object", {"do": "held"}, ["all 46 held"]),
    ("honey_object", {"question": "how many whole numbers x have x squared equal to 2 modulo 343?"}, ["zero(x * x - 2)", "decided  2"]),
    ("honey_object", {"question": "is every even number greater than 2 a sum of two primes?"}, ["silent", "nothing is laid on the object"]),
    ("honey_plant", {"request": "what is 7 times 8"}, ["PROGRAM STANDING: silent", "not read whole"]),   # since RULE1 a clause not read whole is silent; before, a choice of forms
    ("honey_plant", {"request": "the lcm of 4 and 6"}, ["PROGRAM STANDING: decided: every clause", "decided  12"]),
    ("honey_ask", {"line": "How old was Noah when Methuselah died?"}, ["600", "Decided", "spoken by the part"]),
]
WRITES_NOTHING = [os.path.join(HERE, "..", "Honey-Model", "03_VERIFICATION", "independent_checks", "data", "version", "__pycache__")]


def changed_cases():
    """honey_changed over a temporary file changed between calls, in a cache of its own: (passed, failed)."""
    import tempfile
    with tempfile.TemporaryDirectory() as tmp:
        f, cache = os.path.join(tmp, "notes.txt"), os.path.join(tmp, "cache")
        body = "".join(f"line {i} of the notes\n" for i in range(1, 401))
        steps = [  # (what is written before the call, arguments, phrases wanted, phrases not wanted)
            (body, {}, ["Read as it stands now", "400 lines"], []),
            (None, {}, ["UNCHANGED"], ["NOW:"]),
            (body + "line 401 added\n", {}, ["ADDED AT THE END", "new lines 401-401", "line 401 added"], ["WAS:"]),
            (body.replace("line 200 of", "line TWO HUNDRED of") + "line 401 added\n", {},
             ["CHANGED", "old lines 200-200", "WAS:\nline 200 of the notes", "NOW:\nline TWO HUNDRED of the notes"], ["line 199", "line 201"]),
            # a fresh stamp, then a one-letter change near the start: found by its line, nothing else returned
            (None, {"reset": True}, ["Read as it stands now"], []),
            ((body.replace("line 200 of", "line TWO HUNDRED of") + "line 401 added\n").replace("line 7 ", "line 8 ", 1), {},
             ["CHANGED", "old lines 7-7", "NOW:\nline 8 of the notes"], []),
        ]
        p = subprocess.Popen([sys.executable, os.path.join(HERE, "server.py")], text=True, stdin=subprocess.PIPE,
                             stdout=subprocess.PIPE, env=dict(os.environ, HONEY_CACHE=cache))
        ok_n = bad_n = 0
        for n, (write, args, want, unwanted) in enumerate(steps, 1):
            if write is not None:
                with open(f, "w") as h:
                    h.write(write)
            msg = {"jsonrpc": "2.0", "id": n, "method": "tools/call",
                   "params": {"name": "honey_changed", "arguments": dict(args, path=f)}}
            p.stdin.write(json.dumps(msg) + "\n")
            p.stdin.flush()
            text = "".join(c.get("text", "") for c in json.loads(p.stdout.readline())["result"]["content"])
            miss = [w for w in want if w not in text] + [u for u in unwanted if u in text]
            ok = not miss
            ok_n += ok
            bad_n += not ok
            print(("ok  " if ok else "FAIL") + f" honey_changed step {n}" + (f"  wrong {miss}: {text[:400]!r}" if not ok else ""))
        p.stdin.close()
        p.wait(timeout=30)
        return ok_n, bad_n


def plant_together():
    """Two agents ask honey_plant at the same moment, from two servers: the planter's lock keeps each its own program."""
    import concurrent.futures as cf
    reqs = [("the gcd of 84 and 36", "decided  12"), ("a number is 3 mod 7 and it is 4 mod 9; what is it mod 63?", "n mod 63 = 31")]

    def one(req):
        msg = {"jsonrpc": "2.0", "id": 1, "method": "tools/call", "params": {"name": "honey_plant", "arguments": {"request": req}}}
        p = subprocess.run([sys.executable, os.path.join(HERE, "server.py")], text=True, capture_output=True,
                           input=json.dumps(msg) + "\n", timeout=400)
        return "".join(c.get("text", "") for c in json.loads(p.stdout.splitlines()[0])["result"]["content"])
    with cf.ThreadPoolExecutor(2) as ex:
        got = list(ex.map(one, [r for r, _ in reqs]))
    ok = all(w in g for (_, w), g in zip(reqs, got))
    print(("ok  " if ok else "FAIL") + " honey_plant: two requests at once, each its own answer" + ("" if ok else f": {[g[:200] for g in got]}"))
    return ok


START = __import__("time").time()


def main():
    msgs = [{"jsonrpc": "2.0", "id": 0, "method": "initialize", "params": {}},
            {"jsonrpc": "2.0", "id": 1, "method": "tools/list"}]
    for n, (name, args, _) in enumerate(CASES, 2):
        msgs.append({"jsonrpc": "2.0", "id": n, "method": "tools/call", "params": {"name": name, "arguments": args}})
    p = subprocess.run([sys.executable, os.path.join(HERE, "server.py")], text=True, capture_output=True,
                       input="\n".join(json.dumps(m) for m in msgs) + "\n", timeout=300)
    replies = {r["id"]: r for r in map(json.loads, p.stdout.splitlines())}
    names = [t["name"] for t in replies[1]["result"]["tools"]]
    bad = 0
    print(("ok  " if "honey_language" in names else "FAIL") + f" tools/list: {', '.join(names)}")
    bad += "honey_language" not in names
    for n, (name, args, want) in enumerate(CASES, 2):
        res = replies.get(n, {}).get("result", {})
        text = "".join(c.get("text", "") for c in res.get("content", []))
        miss = [w for w in want if w not in text]
        ok = not miss and not res.get("isError")
        bad += not ok
        print(("ok  " if ok else "FAIL") + f" {name} {json.dumps(args)}" + (f"  missing {miss}: {text[:300]!r}" if not ok else ""))
    for p in WRITES_NOTHING:
        ok = not os.path.exists(p)
        bad += not ok
        print(("ok  " if ok else "FAIL") + f" nothing written into the record: {os.path.normpath(p)}")
    left = [f for f in os.listdir("/tmp") if f.startswith("r") and f.endswith("_status.hny") and f[1:2].isdigit() and "_" in f[1:]
            and os.path.getmtime(os.path.join("/tmp", f)) > START]
    bad += bool(left)
    print(("ok  " if not left else "FAIL") + f" no whirlpool program left in /tmp{': ' + ', '.join(left) if left else ''}")
    c_ok, c_bad = changed_cases()
    together = plant_together()
    c_ok, c_bad = c_ok + together, c_bad + (not together)
    bad += c_bad
    print(f"{len(CASES) + 3 + c_ok + c_bad - bad} of {len(CASES) + 3 + c_ok + c_bad} passed")
    sys.exit(1 if bad else 0)


if __name__ == "__main__":
    main()
