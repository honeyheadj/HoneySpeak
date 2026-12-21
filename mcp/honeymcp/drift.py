"""Drift: where Honey's notes have fallen behind its code and record.

Every check compares two places that state the same fact and reports
`agree` or `LAG` with both readings. It reads only; it changes nothing.
Run by hand:  python3 drift.py [HONEY_ROOT]
"""
import glob
import hashlib
import json
import os
import re
import subprocess
import sys

CURRENT_DOCS = ["README.md", "honey/README.md", "docs/README.md", "docs/LANGUAGE.md", "docs/STATUS.md",
                "docs/SPECIFICATION.md", "docs/ROADMAP.md", "docs/AGENT_PROMPT.md", "docs/CAPABILITIES.md"]


def read(path):
    with open(path, encoding="utf-8", errors="replace") as f:
        return f.read()


def sh(cmd, timeout=120):
    try:
        p = subprocess.run(cmd, capture_output=True, text=True, timeout=timeout)
        return (p.stdout + p.stderr).strip()
    except (OSError, subprocess.TimeoutExpired) as e:
        return f"could not run: {e}"


def drift(root, hny):
    lang = os.path.join(root, "Honey Lang2")
    model = os.path.join(root, "Honey-Model")
    out, lags = [], 0

    def row(fact, ok, detail):
        nonlocal lags
        lags += 0 if ok else 1
        out.append(f"{'agree' if ok else 'LAG  '}  {fact}: {detail}")

    def guarded(name, fn):
        out.append(f"\n{name}")
        try:
            fn()
        except Exception as e:  # one unreadable file must not hide the other checks
            out.append(f"not checked  {type(e).__name__}: {e}")

    # ---- versions
    def versions():
        cargo = re.search(r'^version\s*=\s*"([^"]+)"', read(f"{lang}/honey/Cargo.toml"), re.M).group(1)
        binv = sh([hny, "version"])
        row("binary and crate", cargo in binv, f"Cargo.toml {cargo}; `hny version`: {binv}")
        major = cargo.split(".")[0]
        for d in CURRENT_DOCS:
            p = f"{lang}/{d}"
            if not os.path.exists(p):
                continue
            head = " ".join(read(p).split("\n", 6)[:6])
            said = re.findall(r"(?:Honey Lang |honey` |hny )(\d)\.\d", head)
            if said:
                wrong = sorted({s for s in said if s != major})
                row(f"{d} heading", not wrong, f"names version {', '.join(sorted(set(said)))}.x; the crate is {cargo}")
        mv = re.search(r"\*\*Version ([0-9.]+)", read(f"{model}/HONEY_MODEL.md"))
        mv = mv.group(1) if mv else "?"
        pin = re.search(r"^# model\t(\S+)\t(\S+)", read(f"{lang}/honey/MODEL_PIN.tsv"), re.M)
        pinv = pin.group(1) if pin else "none"
        check = sh([hny, "model", "check", model, f"{lang}/honey"], 180)
        since = len(re.findall(r"cited since the pin", check))
        row("model pin", pinv == mv, f"pinned to {pinv}{' on ' + pin.group(2) if pin else ''}; the model is {mv}"
            + (f"; {since} results cited since the pin (`hny model check`, then `hny model pin`)" if since else ""))
        grounds = re.search(r"Grounds: .*", check)
        if grounds:
            row("grounds", "stand as stated" in grounds.group(0), grounds.group(0))

    guarded("VERSIONS", versions)

    # ---- counts STATUS.md states
    def counts():
        status = read(f"{lang}/docs/STATUS.md")

        def said(pattern, fact, actual, where):
            m = re.search(pattern, status)
            if m:
                row(fact, int(m.group(1)) == actual, f"STATUS says {m.group(1)}; {where} {actual}")
            else:  # a count no longer stated is a count no longer checked: say so, never pass over it
                row(fact, False, f"STATUS no longer states it as this check reads it ({pattern}); {where} {actual}")

        spec = len(glob.glob(f"{lang}/honey/programs/spec/*.hny"))
        ans = len(glob.glob(f"{lang}/honey/programs/spec/*.answers"))
        said(r"(\d+) programs in `programs/spec`", "spec programs", spec, "the folder holds")
        row("spec answers", spec == ans, f"{spec} programs, {ans} recorded answers")
        said(r"(\d+) test groups", "test groups", len(glob.glob(f"{lang}/honey/tests/*.rs")), "honey/tests holds files:")
        rest = [p for p in glob.glob(f"{lang}/honey/programs/**/*.hny", recursive=True) if not re.search(r"/programs/(?:spec|inbox)/", p)]
        said(r"(\d+) kept programs in the rest", "kept programs", len(rest), "honey/programs beside spec and inbox holds")
        said(r"(\d+) in `programs/inbox`", "inbox programs", len(glob.glob(f"{lang}/honey/programs/inbox/*.hny")), "the folder holds")
        ids = set(re.findall(r"\*\*(\d+\.\d+[a-z]?)\*\*", read(f"{lang}/docs/SPECIFICATION.md")))
        progs = {os.path.basename(f)[:-4] for f in glob.glob(f"{lang}/honey/programs/spec/*.hny")}
        missing = sorted(ids - progs)
        row("a program for every requirement", not missing,
            f"{len(ids)} numbered requirements" + (f"; none for {', '.join(missing)}" if missing else ", each with its program"))

    guarded("COUNTS", counts)

    # ---- words
    def words():
        # Honey prints its own table of words, so where the source keeps it is no concern of this check (until 16 December
        # 2026 the table was cut out of program.rs, and the check went blind when it moved)
        kinds = set(re.findall(r"^\| `([^`]+)` \|", sh([hny, "model", "words", f"{lang}/honey"]), re.M))
        if not kinds:
            raise ValueError("`hny model words` printed no word")
        canon = set(re.findall(r"^\| `([^`]+)` \|", read(f"{model}/CANON/CANON_WORDS.md"), re.M))
        row("words: code and canon", kinds == canon, f"hny {len(kinds)}, CANON_WORDS {len(canon)}"
            + (f"; only in code: {sorted(kinds - canon)}; only in canon: {sorted(canon - kinds)}" if kinds != canon else ""))
        with open(f"{root}/honeygraph/graph.json", encoding="utf-8") as f:
            g = json.load(f)
        nodes = g["nodes"] if isinstance(g["nodes"], list) else list(g["nodes"].values())
        gw = {n["id"][5:] for n in nodes if n.get("type") == "word"}
        row("words: code and graph", kinds == gw, f"hny {len(kinds)}, graph {len(gw)}"
            + (f"; only in code: {sorted(kinds - gw)}; only in graph: {sorted(gw - kinds)}" if kinds != gw else ""))
        doc = read(f"{lang}/docs/LANGUAGE.md")
        unseen = sorted(w for w in kinds if not re.search(rf"\b{re.escape(w)}\b", doc))
        row("words: code and LANGUAGE.md", not unseen, "every word appears" if not unseen else f"never named: {unseen}")
        usage = set()
        for line in sh([hny]).splitlines():
            m = re.match(r"\s+hny (model [a-z]+|[a-z]+)", line)
            if m:
                usage.add(m.group(1))
        sec = re.search(r"## 7\. Commands.*?(?=\n## )", doc, re.S)
        sec = sec.group(0) if sec else ""
        absent = sorted(u for u in usage if f"hny {u}" not in sec)
        row("commands: hny and LANGUAGE.md §7", not absent,
            "every command listed" if not absent else f"§7 does not list: {', '.join('hny ' + a for a in absent)}")
        env = set()
        for f in glob.glob(f"{lang}/honey/src/**/*.rs", recursive=True):
            env |= set(re.findall(r'"(HONEY_[A-Z_0-9]+)"', read(f)))
        undoc = sorted(e for e in env if e not in doc)
        row("switches: code and LANGUAGE.md", not undoc,
            f"{len(env)} HONEY_* switches" + (f"; not in the document: {undoc}" if undoc else ", all named"))

    guarded("WORDS, COMMANDS AND SWITCHES", words)

    # ---- the record
    def record():
        regp = f"{model}/02_THEOREM_REGISTRY/registry.json"
        with open(regp, "rb") as f:
            raw = f.read()
        ids = {r["id"] for r in json.loads(raw)["results"]}
        with open(f"{model}/CANON/canon.json", encoding="utf-8") as f:
            same = json.load(f).get("registry_sha256") == hashlib.sha256(raw).hexdigest()
        row("canon built on this registry", same,
            "same checksum" if same else "the registry has changed since the canon was built: rebuild the canon, then audit it")
        stats = sh([sys.executable, f"{root}/honeygraph/hg.py", "stats"]).splitlines()[0]
        gm = os.path.getmtime(f"{root}/honeygraph/graph.json")
        source = max(glob.glob(f"{lang}/honey/src/**/*.rs", recursive=True), key=os.path.getmtime)  # any room, not one
        newer = [n for n, p in (("the registry", regp), ("the language's source", source),
                                ("LANGUAGE.md", f"{lang}/docs/LANGUAGE.md")) if os.path.getmtime(p) > gm + 120]
        row("graph newer than its sources", not newer, stats + (f"; changed since: {', '.join(newer)}" if newer else ""))
        cited = set()
        for f in glob.glob(f"{lang}/honey/src/**/*.rs", recursive=True):
            # not a made-up id inside a test string (xHE-...), nor a template (HE-GFC-0{})
            cited |= set(re.findall(r"(?<![A-Za-z])HE-[A-Z0-9]+-\d+(?![\d{])|(?<![A-Za-z])HE-1\b", read(f)))
        unknown = sorted(c for c in cited if c not in ids)
        row("results the code cites", not unknown,
            f"{len(cited)} ids cited" + (f"; not in the registry: {', '.join(unknown[:20])}" if unknown else ", all in the registry"))

        def series(xs):
            return {m.group(1) for x in xs if (m := re.match(r"HE-([A-Z0-9]+)-", x))}

        now = series(ids)
        tsv = {l.split("\t")[0] for l in read(f"{lang}/docs/series.tsv").split("\n") if l and not l.startswith("code")}
        left_out = sorted((series(cited) & now) - tsv)
        row("capability map", now <= tsv,
            f"series.tsv holds {len(tsv)} series; the registry has {len(now)}"
            + (f"; {len(now - tsv)} are new" if now - tsv else "")
            + (f"; cited by the code but off the map: {', '.join(left_out)}" if left_out else ""))
        gate = re.search(r"hny: `([^`]+)`", read(f"{model}/CANON/GATE.md"))
        if gate:
            here = sh([hny, "version"])
            row("canon's gate", gate.group(1) == here, f"last run on `{gate.group(1)}`; this machine has `{here}`")

    guarded("THE RECORD", record)

    # ---- files the current documents name
    def references():
        have = set()
        for d, _, fs in os.walk(lang):
            if ".git" not in d:
                have |= set(fs)
        docs = sorted(set(CURRENT_DOCS + [os.path.relpath(p, lang) for p in glob.glob(f"{lang}/docs/*.md") + glob.glob(f"{lang}/docs/next/*.md")]))
        elsewhere = {}  # basename -> a folder outside the repo, under the Honey root, that holds it
        lang_abs = os.path.abspath(lang)
        for d, subs, fs in os.walk(root):
            subs[:] = [s for s in subs if s not in (".git", "node_modules", "target", "__pycache__")
                       and os.path.abspath(os.path.join(d, s)) != lang_abs]
            for f in fs:
                elsewhere.setdefault(f, os.path.relpath(d, root))
        clean, outside = 0, []
        for d in docs:
            p = f"{lang}/{d}"
            if not os.path.exists(p):
                continue
            named = set(re.findall(r"`([A-Za-z0-9_./\-]+\.(?:md|rs|hny|py|tsv|json|answers|toml|sh))`", read(p)))
            gone = sorted(n for n in named if os.path.basename(n) not in have
                          and os.path.basename(n) not in ("HONEY_MODEL.md", "NAME.answers")
                          and not os.path.exists(os.path.join(root, n)))
            found = [n for n in gone if os.path.basename(n) in elsewhere]
            gone = [n for n in gone if n not in found]
            if found:
                outside.append(f"{d}: " + ", ".join(f"{n} ({elsewhere[os.path.basename(n)]})" for n in found))
            if gone:
                row(f"{d} names files", False, f"not in the repo or under the Honey root: {', '.join(gone)}")
            else:
                clean += 1
        out.append(f"agree  {clean} other documents name only files that exist")
        for o in outside:
            out.append(f"agree  named files found outside the repo, under the Honey root: {o}")
        tied = sorted(os.path.relpath(f, lang) for f in glob.glob(f"{lang}/docs/*.py") + glob.glob(f"{lang}/honey/tests/*.rs")
                      if re.search(r"/home/claude/|C:\\\\Users", read(f)))
        row("paths in scripts", not tied, "none tied to another machine" if not tied else f"hard-coded to another machine: {', '.join(tied)}")

    guarded("FILES THE DOCUMENTS NAME", references)

    skipped = sum(l.startswith("not checked") for l in out)
    head = (f"{lags} lag(s) found." if lags else "No lag found in what was checked." if skipped else "No lag found.")
    head += (f" {skipped} of 5 sections could NOT be checked; see below." if skipped else "") + " Each line compares two places that state one fact; a LAG names both readings."
    tail = "\n\nThis reads only. Mend a lag at its source: the document, the pin, or a rebuild." if lags else ""
    return head + "\n" + "\n".join(out) + tail


if __name__ == "__main__":
    import shutil
    r = sys.argv[1] if len(sys.argv) > 1 else os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    print(drift(r, shutil.which("hny") or os.path.expanduser("~/bin/hny")))
