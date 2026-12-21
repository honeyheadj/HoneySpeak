#!/bin/sh
# test_post.sh [keep] : plumbing only. The post and the book tried in a folder of their own, by a kept conversation
# (test/post.said): each line is said through post.sh, and all that is answered must be test/post.out, byte for byte. Then
# the list of words is held (each word holds the same letters in both scripts, counted by Honey), and two agents write at once.
# `keep` writes what is answered as test/post.out: only after a change that was meant, and read.
HERE=$(cd "$(dirname "$0")" && pwd); HNY=${HNY:-hny}; command -v "$HNY" > /dev/null 2>&1 || HNY=$HOME/bin/hny; export HNY
W=$(mktemp -d); trap 'rm -rf "$W"' EXIT; export HONEY_POST="$W/post" LC_ALL=C; mkdir -p "$HONEY_POST"
cp "$HERE/post/AGENTS.tsv" "$HERE/post/WORDS.tsv" "$HERE/post/RULE.md" "$HONEY_POST/"
bad=0; now=1797400000
# a line of the conversation: DO, then NAME=what is given, parted by ^. `\n` in it is a new line.
while IFS= read -r line; do case $line in ''|'#'*) continue ;; esac
  now=$((now + 60)); do=${line%% *}; rest=${line#* }; [ "$rest" != "$line" ] || rest=
  ( export POST_NOW=$now; IFS='^'; for kv in $rest; do k=${kv%%=*}; v=$(printf '%b' "${kv#*=}"); export "P_$k=$v"; done
    echo "== $line"; sh "$HERE/post.sh" "$do" ) >> "$W/out" 2>&1
done < "$HERE/test/post.said"
sed "s|$W|TMP|g" "$W/out" | grep -v '^Written out ' > "$W/out2"
if [ "${1:-}" = keep ]; then cat "$W/out2" > "$HERE/test/post.out"; echo "the post: kept as it answers now ($(grep -c '^== ' "$W/out2") said)"
elif cmp -s "$W/out2" "$HERE/test/post.out"; then echo "the post: answers as it answered ($(grep -c '^== ' "$W/out2") said)"
else diff "$HERE/test/post.out" "$W/out2" | head -30; echo "the post: ANSWERS OTHERWISE"; bad=1; fi
# the list of words: Honey reads each Devanagari word into IAST, and it must be the IAST the list gives
D=$W/words; mkdir "$D"; cat "$HERE/post.hny" > "$D/p.hny"; n=0
grep -v '^#' "$HERE/post/WORDS.tsv" > "$D/list"
while IFS="$(printf '\t')" read -r d i m; do n=$((n + 1)); printf '%s' "$d" > "$D/d$n"; printf '%s' "$i" > "$D/i$n"; echo "ask same_letters(file(\"d$n\"), file(\"i$n\"))" >> "$D/p.hny"; done < "$D/list"
(cd "$D" && "$HNY" run p.hny --values > out 2> err); ok=$(grep -c '^1$' "$D/out")
if [ "$ok" = "$n" ]; then echo "the words: all $n the same in both scripts (read by Honey)"; else paste "$D/out" "$D/list" | grep -v '^1' | head; echo "the words: $ok of $n THE SAME"; bad=1; fi
# two agents at once, 20 lines each from two doors: none lost, none numbered twice
for a in lead engine; do ( i=0; while [ $i -lt 20 ]; do i=$((i + 1)); P_AS=$a P_TO=all P_SAYS="पङ्क्तिः ।" P_IAST="paṅktiḥ |" P_PLAIN="line $i" sh "$HERE/post.sh" say > /dev/null; done ) & done
( i=0; while [ $i -lt 20 ]; do i=$((i + 1)); P_AS=lead P_TO=all P_SAYS="पङ्क्तिः ।" P_IAST="paṅktiḥ |" P_PLAIN="again $i" sh "$HERE/post.sh" say > /dev/null; done ) & wait
a=$(sed 1d "$HONEY_POST/said/lead/index" | cut -f1 | sort -n | uniq | grep -c .); b=$(sed 1d "$HONEY_POST/said/lead/index" | grep -c .)
if [ "$a" = "$b" ] && [ "$(ls "$HONEY_POST/said/lead" | grep -c '^[0-9]')" = "$b" ]; then echo "at once: $b lines of lead, each with its own number"; else echo "at once: $a numbers for $b lines: LOST OR TWICE"; bad=1; fi
exit $bad
