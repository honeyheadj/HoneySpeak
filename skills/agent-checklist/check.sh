#!/bin/sh
# check.sh NAME FOLDER [RECORD] : plumbing only. Honey judges (check.hny). NAME is your name in the post; FOLDER your own folder; RECORD your record of this
# session (default: the newest in FOLDER/CHECKLIST_NAME/records/). Exit 0: every step done or skipped with a reason. Exit 1: not; do not say done.
set -e
N=$1; F=$2; D=$(cd "$(dirname "$0")" && pwd); C="$F/CHECKLIST_$N"; HNY=${HNY:-hny}; command -v "$HNY" > /dev/null || HNY=$HOME/bin/hny
S=${SOUNDS:-$HOME/HoneyDev/honeymcp/post/sounds.hny}
[ -n "$N" ] && [ -d "$F" ] || { echo "use: check.sh NAME FOLDER [RECORD]"; exit 2; }
[ -d "$C/records" ] || { echo "no checklist yet: make $C/steps.txt and $C/records/ (the skill says how)"; exit 2; }
R=${3:-$(ls -t "$C"/records/*.txt 2> /dev/null | head -1)}; [ -n "$R" ] && [ -f "$R" ] || { echo "no record in $C/records/"; exit 2; }
W=$(mktemp -d); trap 'rm -rf "$W"' EXIT
{ printf '\n'; cat "$R"; printf '\n'; } > "$W/rec.txt"
touch "$C/steps.txt"
NUMS=$(cat "$D/core.txt" "$C/steps.txt" | grep -o '^[0-9][0-9]*	' | tr -d '\t' | sort -u | sed 's/.*/"&"/' | paste -sd, -)
OWN=$(grep '^[0-9]' "$C/steps.txt" | awk -F'\t' '{ printf "%s[\"%s\", \"%s\", \"%s\"]", (NR > 1 ? ", " : ""), $1, $2, $3 }')
{ cat "$S"; echo "NUMS = [$NUMS]"; echo "OWN = [$OWN]"; echo 'REC = file("rec.txt")'; cat "$D/check.hny"; } > "$W/run.hny"
"$HNY" run "$W/run.hny" --bytes > "$W/out" 2> "$W/err" || { echo "the checklist could not be judged: $(head -c 400 "$W/err")"; exit 2; }
cat "$W/out"
n=$(echo "$NUMS" | tr ',' '\n' | grep -c .); k=$(grep -c '^SKIP' "$W/out" || :)
if grep -q '^FAIL' "$W/out"; then echo "Checklist NOT complete ($(basename "$R")): do not say done."; exit 1; fi
echo "Checklist complete ($(basename "$R")): $n steps, $k skipped with a reason."
