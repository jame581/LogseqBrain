{
  printf '%s\n' 'type:: project' 'status:: active' '- ## Session Log'
  n=1
  while [ "$n" -le 20 ]; do
    pad_line "$(printf '\t- 2026-07-%02d: entry' "$n")" 2048
    pad_line "$(printf '\t\t- child')" 10
    n=$((n + 1))
  done
} > pages/Projects___R.md
