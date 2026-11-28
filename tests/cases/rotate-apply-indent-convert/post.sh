set -e
# Each leading tab becomes the archive's 2-space unit; nothing after the indentation changes.
{ cat "$TMPDIR/arch.before"
  sed -n '4,29p' "$TMPDIR/page.before" | awk '{ s = $0; p = ""; while (substr(s, 1, 1) == "\t") { p = p "  "; s = substr(s, 2) } print p s }'; } > "$RUN/arch.want"
cmp "$RUN/arch.want" "$G/pages/Projects___R___SessionArchive.md"
grep -c "$(printf '^\t- 2026-07')" "$G/pages/Projects___R___SessionArchive.md" && exit 1
{ sed -n '1,3p' "$TMPDIR/page.before"; printf '\t- Older entries: [[Projects/R/SessionArchive]]\n'; sed -n '30,$p' "$TMPDIR/page.before"; } > "$RUN/page.want"
cmp "$RUN/page.want" "$G/pages/Projects___R.md"
