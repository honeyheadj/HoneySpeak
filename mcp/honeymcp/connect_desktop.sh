#!/bin/bash
# Connects the honey server to the Claude desktop app: adds one entry to the app's own list of local servers, keeping
# every other setting, with a copy of the old file beside it. The result (server names only) goes to connect.log here.
HERE=$(cd "$(dirname "$0")" && pwd); C="$HOME/.config/Claude/claude_desktop_config.json"
mkdir -p "$(dirname "$C")"; [ -s "$C" ] || echo '{}' > "$C"
python3 -B - "$C" "$HERE/server.py" <<'P' 2>&1 | tee "$HERE/connect.log"
import json, os, shutil, sys, time
path, server = sys.argv[1:]
try:
    with open(path, encoding="utf-8") as f:
        conf = json.load(f)
    servers = conf.setdefault("mcpServers", {})
    entry = {"command": "python3", "args": ["-B", server]}
    was = servers.get("honey")
    if was == entry:
        print("honey was already there, with the right path.")
    else:
        shutil.copy2(path, f"{path}.before_honey_{int(time.time())}")
        servers["honey"] = entry
        with open(path + ".new", "w", encoding="utf-8") as f:
            json.dump(conf, f, indent=2, ensure_ascii=False)
        shutil.copymode(path, path + ".new")
        os.replace(path + ".new", path)
        print("honey updated." if was else "honey added.")
    print("servers now:", ", ".join(servers))
    print("Done. Quit the Claude app fully and open it again.")
except ValueError as e:
    print(f"NOT changed: the settings file is not valid JSON ({e}).")
P
