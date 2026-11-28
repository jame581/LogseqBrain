set -e
{ cat "$TMPDIR/arch.before"; echo; sessionlog_page 13 2048 | sed -n '6,$p' | awk 'NR > 1 { print p } { p = $0 } END { printf "%s", p }'; } > "$RUN/arch.want"
cmp "$RUN/arch.want" "$G/pages/Projects___R___SessionArchive.md"
