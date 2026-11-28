set -e
{ printf '%s\n' 'type:: session-archive' 'project:: [[Projects/R]]' 'created:: 2026-09-11' '- ## Archived Session Log' \
    '  - _Entries rotated from [[Projects/R]] by brain-save._'; sed -n '6,23p' "$TMPDIR/page.before"; } > "$RUN/arch.want"
cmp "$RUN/arch.want" "$G/pages/Projects___R___SessionArchive.md"
{ sed -n '1,5p' "$TMPDIR/page.before"; echo '  - Older entries: [[Projects/R/SessionArchive]]'; sed -n '24,$p' "$TMPDIR/page.before"; } > "$RUN/page.want"
cmp "$RUN/page.want" "$G/pages/Projects___R.md"
