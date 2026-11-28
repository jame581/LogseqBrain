{
  printf '%s\n' 'type:: project' 'status:: active' '- ## Session Log'
  n=1
  while [ "$n" -le 20 ]; do
    if [ "$n" = 2 ]; then pad_line "  - 2026-07-02: see [[Projects/R/SessionArchive]]" 2045
    else pad_line "$(printf '  - 2026-07-%02d: entry' "$n")" 2045; fi
    n=$((n + 1))
  done
} > pages/Projects___R.md
