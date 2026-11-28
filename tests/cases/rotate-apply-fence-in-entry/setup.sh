printf '%s\n' '  - 2026-06-30: first' '    - child' '    - ```' '  - 2026-06-29: not an entry' '    - ```' > "$G/ins.tmp"
sessionlog_page 20 2048 | awk -v f="$G/ins.tmp" '{ print } /^- ## Session Log/ { while ((getline l < f) > 0) print l }' > pages/Projects___R.md
rm "$G/ins.tmp"
cp pages/Projects___R.md "$TMPDIR/page.before"
