# Odd entries are tab-indented, even ones 2-space; all are top-level (a tab counts 2 columns).
{
  printf '%s\n' 'type:: project' 'status:: active' '- ## Session Log'
  n=1
  while [ "$n" -le 20 ]; do
    if [ $((n % 2)) = 1 ]; then pad_line "$(printf '\t- 2026-07-%02d: entry' "$n")" 2048; pad_line "$(printf '\t\t- child')" 10
    else pad_line "$(printf '  - 2026-07-%02d: entry' "$n")" 2048; pad_line '    - child' 10; fi
    n=$((n + 1))
  done
} > pages/Projects___R.md
cp pages/Projects___R.md "$TMPDIR/page.before"
