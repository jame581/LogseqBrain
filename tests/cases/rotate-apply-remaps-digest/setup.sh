# A page with a measured Map (written by the helper itself) and a 40 KB Session Log.
{ printf '%s\n' 'type:: project' 'status:: active' 'last-updated:: 2026-09-10' 'focus:: f' 'next:: n' \
    'digest-updated:: 2026-09-01' '- ## Digest' '  - Id'
  sessionlog_page 20 2048 | sed -n '3,$p'; } > pages/Projects___R.md
sh "$BRAIN" --graph "$G" digest Projects/R --apply > /dev/null
grep -q '^  - Map: ' pages/Projects___R.md
cp pages/Projects___R.md "$TMPDIR/page.before"
