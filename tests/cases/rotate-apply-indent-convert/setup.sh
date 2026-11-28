{
  printf '%s\n' 'type:: project' 'status:: active' '- ## Session Log'
  n=1
  while [ "$n" -le 20 ]; do
    pad_line "$(printf '\t- 2026-07-%02d: entry' "$n")" 2048; pad_line "$(printf '\t\t- child')" 10
    n=$((n + 1))
  done
} > pages/Projects___R.md
cp pages/Projects___R.md "$TMPDIR/page.before"
printf '%s\n' 'type:: session-archive' 'project:: [[Projects/R]]' 'created:: 2026-09-01' '- ## Archived Session Log' \
  '  - _Entries rotated from [[Projects/R]] by brain-save._' '  - 2026-01-01: old' '    - child' > pages/Projects___R___SessionArchive.md
cp pages/Projects___R___SessionArchive.md "$TMPDIR/arch.before"
