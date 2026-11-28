set -e
# The archive is its old bytes with the 13 oldest entries appended, in order; the page lost exactly them.
{ cat "$TMPDIR/arch.before"; sessionlog_page 13 2048 | sed -n '6,$p'; } > "$RUN/arch.want"
cmp "$RUN/arch.want" "$G/pages/Projects___R___SessionArchive.md"
{ sessionlog_page 20 2048 | sed -n '1,5p'; echo '  - Older entries: [[Projects/R/SessionArchive]]'; sessionlog_page 20 2048 | sed -n '19,$p'; } > "$RUN/page.want"
cmp "$RUN/page.want" "$G/pages/Projects___R.md"
