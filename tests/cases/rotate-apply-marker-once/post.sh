set -e
{ sed -n '1,6p' "$TMPDIR/page.before"; sed -n '20,$p' "$TMPDIR/page.before"; } > "$RUN/page.want"
cmp "$RUN/page.want" "$G/pages/Projects___R.md"
[ "$(grep -c 'Older entries' "$G/pages/Projects___R.md")" = 1 ]
