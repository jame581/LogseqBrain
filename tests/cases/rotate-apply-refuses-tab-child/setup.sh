# 2-space entries with tab-indented children: a tab counts 2 columns, so each child measures as top level.
{
  printf '%s\n' 'type:: project' 'status:: active' '- ## Session Log'
  n=1
  while [ "$n" -le 20 ]; do
    pad_line "$(printf '  - 2026-07-%02d: entry' "$n")" 2048; pad_line "$(printf '\t- child')" 10
    n=$((n + 1))
  done
} > pages/Projects___R.md
