"""The doorway of the method (server.py's honey_run, honey_compare, honey_plant and honey_shape, 15 December 2026).

It reads HONEY_TRACE's lines into rows and a task's shape into one line; Honey decides. steps.hny says which road each
rule took and which step has no choice named; shape.hny says which roads a task takes. Python lays text and runs hny.
"""
import os
import re
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
TRACE_LINE = re.compile(r"(?:DEF|PLACES|OWN\w*|TRACE|KEPT|FUSE|SLOTS|UNTIL|JUMP|SETS|GPU)\s")
# a step is named as a choice beside its line:  r = until(step(0, 0), done)   -- choice step: each letter waits on the last
# a linear step that this stage cannot jump is named for what it is, not as a choice:   -- no jump r: no turns of order 1024 at the stage 2
CHOICE = re.compile(r"--\s*(choice|no jump)\s+([A-Za-z_]\w*(?:\s*,\s*[A-Za-z_]\w*)*)\s*:\s*(\S.*)")
ONE_RULE = "Only a choice is stepped; what is linear is read at its tick (HE-FLR-03)."


def apart(text):
    """(the answers, the trace's own lines) of a run whose two outputs were written together."""
    keep, trace = [], []
    for line in text.splitlines():
        (trace if TRACE_LINE.match(line) else keep).append(line)
    return "\n".join(keep), trace


def choices(*texts):
    """The steps a program names: {rule: (choice or no jump, why)}."""
    out = {}
    for t in texts:
        for kind, names, why in CHOICE.findall(t):
            for n in names.split(","):
                out[n.strip()] = (kind, why.strip())
    return out


def rows(trace, named=(), program=""):
    """One row a rule and way of reading: [program, rule, walk, most ticks, ticks taken one after another, together, named].
    A rule of places is told by the definition it was read in (the next DEF line), an `until` by its step's name."""
    got, waiting = {}, []

    def add(name, walk, ticks, taken, together):
        r = got.setdefault((name, walk, together), [program, name, walk, 0, 0, together, int(name in named)])
        r[3], r[4] = max(r[3], ticks), r[4] + taken

    for line in trace:
        m = re.match(r"PLACES\s+\d+ us\s+(\d+) ticks\s+(\S+)", line)
        if m:
            waiting.append((int(m.group(1)), int(m.group(2) != "NOT")))
            continue
        m = re.match(r"DEF\s+\d+ us\s+(\S+)", line)
        if m:
            for ticks, together in waiting:
                add(m.group(1), 0, ticks, 0, together)
            waiting = []
            continue
        m = re.match(r"UNTIL\s+\d+ us\s+(\d+) ticks\s+(.*)", line)
        if m:
            ticks, how = int(m.group(1)), m.group(2)
            hits = re.match(r"stepped at (\d+) hits", how)
            taken = int(hits.group(1)) if hits else ticks if how.startswith("stepped") else 0
            add(how.split()[-1] if taken else "a sum", 1, ticks, taken, 1)
    for ticks, together in waiting:
        add("ask", 0, ticks, 0, together)
    return list(got.values())


def judge(program_file, line, execute, hny):
    """A Honey program of this folder, with one line laid before it: its answers, one list each, or None and why."""
    with open(os.path.join(HERE, program_file), encoding="utf-8") as f:
        text = line + "\n" + f.read()
    fd, tmp = tempfile.mkstemp(suffix=".hny", prefix="honeymcp_")
    try:
        with os.fdopen(fd, "w", encoding="utf-8") as f:
            f.write(text)
        out, err, code, _ = execute([hny, "run", tmp, "--values"], timeout=30)
    finally:
        os.unlink(tmp)
    got = [[int(x) for x in re.findall(r"-?\d+", l)] for l in out.splitlines() if re.match(r"\[|-?\d+$", l.strip())]
    if code or not got or err.strip():
        return None, (err.strip() or out.strip() or f"exit {code}")[:300]
    return got, ""


def roads(rs, execute, hny):
    """Each row with the road Honey says it took and whether it wants its choice named: ([(row, road, open)], fault)."""
    if not rs:
        return [], ""
    cols = [[r[2], r[3], r[4], r[5], r[6], 0] for r in rs]
    line = (f"n = {len(rs)}\nrows = [" + ", ".join("[" + ", ".join(str(c[j]) for c in cols) + "]" for j in range(6)) + "]")
    got, why = judge("steps.hny", line, execute, hny)
    if got is None or len(got) != 2 or any(len(g) != len(rs) for g in got):
        return None, why or "steps.hny gave another number of rows"
    return list(zip(rs, got[0], got[1])), ""


def said(row, road):
    _, name, _, ticks, taken, _, _ = row
    if road == 3:
        return f"`{name}` walked {taken:,} ticks"
    if road == 2:
        return f"`{name}` stepped {ticks:,} ticks over its places"
    return f"`{name}` read one place at a time"


def verdict(trace, sources, execute, hny):
    """The last word on a run: nothing stepped, stepped by choice (named), or STEPPED with what to do."""
    named = choices(*sources)
    got, why = roads(rows(trace, named), execute, hny)
    if got is None:
        return f"Steps NOT judged: {why}"
    bare = [(r, w) for r, w, o in got if o]
    chosen = [(r, w) for r, w, o in got if w >= 2 and not o]
    out = []
    if bare:
        shown = "; ".join(said(r, w) for r, w in bare[:6]) + (f"; and {len(bare) - 6} more" if len(bare) > 6 else "")
        out.append(f"STEPPED, no choice named: {shown}.\n  {ONE_RULE} Write the linear part with `after`, or lay the cases as places "
                   f"(honey_shape). If the step is a real choice, name it beside its line: `-- choice {bare[0][0][1]}: why`; if it is linear and walls as a jump, `-- no jump {bare[0][0][1]}: why`.")
    if chosen:
        for kind, head in (("choice", "Stepped by choice"), ("no jump", "Stepped, linear, no jump at this stage")):
            these = [(r, w) for r, w in chosen if named[r[1]][0] == kind]
            if these:
                out.append(f"{head}: " + "; ".join(f"{said(r, w)} ({named[r[1]][1][:80]})" for r, w in these[:6]) + ".")
    return "\n".join(out) or "Nothing stepped."


def stepped(text):
    """Does a honey_run reply say that something was stepped with no choice named (or that it could not be judged)?"""
    return bool(re.search(r"^(STEPPED, no choice named|Steps NOT judged)", text or "", re.M))


# ---------------------------------------------------------------- the shape of a task

L, E = "skills-revised/honey-lang-2/light_engine/", "skills-revised/honey-lang-2/examples/"
LE, CK, R64 = L + "library/light_engine.hny", L + "library/clocks.hny", L + "library/read64.hny"
# the answers of shape.hny, in its order: the road, the example that shows it, the files joined, its cost, its results
ROADS = [
    ("PREMISES. Say what is known with `number` and `know`; the judge closes it. Nothing is searched.",
     E + "05_what_is_known.hny", [], "", ["HE-OPN-02"]),
    ("JUMP. Write one step as a rule of ONE holding, sums and fixed products only, and read it `after` the tick. A constant "
     "added each tick is carried inside: 3 a + 1 is 3 y on y = 2 a + 1.",
     E + "06_read_at_any_tick.hny", [], "F23", ["HE-FLR-03"]),
    ("FAR AND WIDE. Past 4,096 places a far tick is read only at a prime p = w k + 1 (clocks64, clocks1024).",
     L + "examples/far_tick.hny", [LE], "", ["HE-FLR-03"]),
    ("CHOICE BETWEEN JUMPS. Jump the linear ticks, work the choice once at every place, jump on.",
     L + "examples/choice_between_jumps.hny", [LE, CK, R64], "", ["HE-FLR-03", "HE-OPN-02"]),
    ("EVERY PLACE AT ONCE. Write the rule for one place; a branch is a product with a comparison; yes and no at the stage 2.",
     E + "07_every_place_at_once.hny", [], "F04", ["HE-EPO-01"]),
    ("CASES AS PLACES. Lay every case as a place, test them in one rule, count with one `total`.",
     L + "examples/search_lanes.hny", [LE], "", ["HE-EPO-01"]),
    ("FAR ALONG A LINE. Double the reach: K places cost log2 K rules, never K ticks.",
     E + "08_far_along_a_line.hny", [], "F13", ["HE-SIL-36"]),
    ("A TEXT IS ONE NUMBER. Read it on a clock (t mod p), or at its places at once; never letter by letter.",
     L + "examples/text_as_light.hny", [], "", ["HE-NLM-02"]),
    ("TRUE SIZE LAST. Work on the clocks; join them only at the end, below the product of their primes.",
     L + "examples/true_size.hny", [LE, CK, R64], "", ["HE-OPN-02"]),
    ("A WALK, ONLY IF IT IS ONE. Each choice waits on the one before it. First look for the sum or the light inside it. If none, "
     "use `until` and name it: `-- choice STEP: why`.",
     E + "01_sum_a_csv_line.hny", [], "X01", ["HE-SIL-22"]),
    ("LAID ONCE. Nothing travels and nothing is chosen: define it and ask.",
     E + "10_answers_are_values.hny", [], "", ["HE-HLD-01"]),
]
PROCEDURE = re.compile(r"\b(loop\w*|iterat\w*|recurs\w*|arrays?|for each|foreach|while|brute.?force|traverse|one by one|step by step)\b", re.I)
NONE = re.compile(r"\s*(none|nothing|no|n/a|-)?\W*\s*$", re.I)


def shape(a, execute, hny, load, at_root, result_line, cost_line):
    """The roads a task takes, from its object, what is linear in it and where its choices stand."""
    missing = [k for k in ("object", "linear", "choice") if not str(a.get(k) or "").strip()]
    if missing:
        return ("Say all three before writing: object (a holding, a place, a clock, a region, a border), linear (what only adds and "
                f"multiplies by fixed numbers, or \"none\"), choice (each comparison, or \"none\"). Missing: {', '.join(missing)}.")
    yes = [int(not NONE.match(str(a[k]))) for k in ("linear", "choice")]
    many = [max(0, int(a.get(k) or 0)) for k in ("ticks", "places", "cases")]
    flags = [int(bool(a.get(k))) for k in ("unknown", "text", "true_size")]
    got, why = judge("shape.hny", f"s = {yes + many + flags + [max(0, int(a.get('reach') or 0))]}", execute, hny)
    if got is None or len(got[0]) != len(ROADS):
        return f"The shape was NOT judged: {why}"
    picked = [r for r, on in zip(ROADS, got[0]) if on]
    out = ["ROADS for this shape (shape.hny, judged by Honey from what you said):"]
    for k, (road, ex, joins, cost, ids) in enumerate(picked, 1):
        out.append(f"\n{k}. {road}\n   example: {ex}" + (f"\n   joins: {', '.join(joins)}" if joins else "")
                   + (f"\n   cost: {cost_line(cost)}" if cost else "") + "\n   rests on: " + "; ".join(map(result_line, ids)))
    try:
        out.append(f"\nTHE FIRST EXAMPLE ({picked[0][1]})\n" + load(at_root(picked[0][1])).strip()[:1800])
    except OSError:
        pass
    words = sorted({m.lower() for k in ("object", "linear", "choice") for m in PROCEDURE.findall(str(a[k]))})
    if words:
        out.append(f"\nYou said: {', '.join(words)}. That names a procedure, not an object. Ask what the holding leaves no "
                   "alternative to, and say the shape again.")
    out.append("\nStart from the example, write the expected answer first, then honey_run: it must say `Nothing stepped.` or name its choice.")
    return "\n".join(out)


# ---------------------------------------------------------------- the method's own words

def words():
    """METHOD.md's table: {word: (meaning, line)}; several words in one cell are parted by commas."""
    out = {}
    try:
        with open(os.path.join(HERE, "METHOD.md"), encoding="utf-8") as f:
            for n, line in enumerate(f, 1):
                cells = [c.strip() for c in line.strip().strip("|").split("|")]
                if line.startswith("| ") and len(cells) == 2 and cells[0] != "Word":
                    for w in cells[0].split(","):
                        out[w.strip().lower()] = (cells[1], n)
    except OSError:
        pass
    return out


# ---------------------------------------------------------------- a folder of programs, judged together

def folder_verdict(rs, execute, hny, most=12):
    """Every program's steps in one judgement: how many stepped with no choice named, and which."""
    got, why = roads(rs, execute, hny)
    if got is None:
        return f"Steps NOT judged: {why}"
    bare = {}
    for r, w, o in got:
        if o:
            bare.setdefault(r[0], []).append(said(r, w))
    if not bare:
        chosen = len({r[0] for r, w, _ in got if w >= 2})
        return "Nothing stepped." if not chosen else f"Every step is named with its reason ({chosen} programs)."
    shown = [f"  {p}: " + "; ".join(s[:3]) + (f"; and {len(s) - 3} more" if len(s) > 3 else "") for p, s in list(bare.items())[:most]]
    more = f"\n  … {len(bare) - most} more programs" if len(bare) > most else ""
    return f"STEPPED, no choice named, in {len(bare)} programs. {ONE_RULE}\n" + "\n".join(shown) + more
