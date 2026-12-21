#!/usr/bin/env bash
# Re-run every example and compare with its .answers. Usage: check_examples.sh HNY "LANG2_FOLDER"
# Run from this folder. A difference means the language changed: read it, then rerecord or mend the example.
H="$1"; L="$2/honey/lib"; ok=0; bad=0
for f in [0-9]*.hny; do
  want="${f%.hny}.answers"
  case "$f" in
    03_*) got=$("$H" run "$L/lists.hny" "$f" 2>&1) ;;
    11_*) got=$("$H" check "$f" 2>&1) ;;
    *)    got=$("$H" run "$f" 2>&1) ;;
  esac
  if [ "$got" == "$(cat "$want")" ]; then ok=$((ok+1)); else bad=$((bad+1)); echo "DIFFERS: $f"; diff <(echo "$got") "$want" | head -8; fi
done
echo "$ok same, $bad differ"
