set -e
{ sed -n '1,7p' "$TMPDIR/arch.before"; sessionlog_page 13 2048 | sed -n '6,$p'; sed -n '8,$p' "$TMPDIR/arch.before"; } > "$RUN/arch.want"
cmp "$RUN/arch.want" "$G/pages/Projects___R___SessionArchive.md"
