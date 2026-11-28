set -e
# New archive: the page's own style, every moved line byte-identical (no conversion).
{ printf '%s\n' 'type:: session-archive' 'project:: [[Projects/R]]' 'created:: 2026-09-11' '- ## Archived Session Log'
  printf '\t- _Entries rotated from [[Projects/R]] by brain-save._\n'; sed -n '4,29p' "$TMPDIR/page.before"; } > "$RUN/arch.want"
cmp "$RUN/arch.want" "$G/pages/Projects___R___SessionArchive.md"
{ sed -n '1,3p' "$TMPDIR/page.before"; printf '\t- Older entries: [[Projects/R/SessionArchive]]\n'; sed -n '30,$p' "$TMPDIR/page.before"; } > "$RUN/page.want"
cmp "$RUN/page.want" "$G/pages/Projects___R.md"
