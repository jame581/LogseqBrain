{
  printf '%s\n' 'type:: project' 'status:: active' '- ## Session Log'
  n=1
  while [ "$n" -le 20 ]; do
    d=$(printf '2026-07-%02d' "$n")
    case $((n % 3)) in
      0) pad_line "  - [[$d]] entry" 2048 ;;
      1) pad_line "  - ### $d entry" 2048 ;;
      *) pad_line "  - $d: entry" 2048 ;;
    esac
    n=$((n + 1))
  done
} > pages/Projects___R.md
