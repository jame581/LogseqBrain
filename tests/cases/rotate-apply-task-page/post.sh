set -e
A="$G/pages/Tasks___ABC-1___SessionArchive.md"
printf '%s\n' 'type:: session-archive' 'task:: [[Tasks/ABC-1]]' 'created:: 2026-09-11' '- ## Archived Session Log' \
  '  - _Entries rotated from [[Tasks/ABC-1]] by brain-save._' > "$RUN/hdr.want"
head -n 5 "$A" | cmp - "$RUN/hdr.want"
[ "$(grep -c '^  - 2026-07-' "$A")" = 13 ]
grep -q '^  - Older entries: \[\[Tasks/ABC-1/SessionArchive\]\]$' "$G/pages/Tasks___ABC-1.md"
grep '^  - Map: ' "$G/pages/Tasks___ABC-1.md" | grep -q 'Archive | \[\[Tasks/ABC-1/SessionArchive\]\]'
