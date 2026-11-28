# Both files are back as they were, and no rollback copy is left behind.
cmp "$TMPDIR/page.before" "$G/pages/Projects___R.md"
cmp "$TMPDIR/arch.before" "$G/pages/Projects___R___SessionArchive.md"
[ -z "$(find "$TMPDIR" -name 'rollback.*' 2>/dev/null)" ]
