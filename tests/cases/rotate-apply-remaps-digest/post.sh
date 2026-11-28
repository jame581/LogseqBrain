set -e
# The Map is recomputed for the smaller page and names the archive; digest-updated:: stays; nothing
# else on the page changed beyond the move.
grep -q '^digest-updated:: 2026-09-01$' "$G/pages/Projects___R.md"
grep '^  - Map: ' "$G/pages/Projects___R.md" > "$RUN/map.after"
grep '^  - Map: ' "$TMPDIR/page.before" > "$RUN/map.before"
if cmp -s "$RUN/map.before" "$RUN/map.after"; then exit 1; fi
grep -q 'Session Log | 14 KB (7 entries)' "$RUN/map.after"
grep -q 'Archive | \[\[Projects/R/SessionArchive\]\]' "$RUN/map.after"
sh "$BRAIN" --graph "$G" digest Projects/R | grep -q '^map: ok'
