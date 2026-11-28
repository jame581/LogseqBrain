# A run that crashed between its two writes: the archive already ends with the 13 entries to move.
sessionlog_page 20 2048 > pages/Projects___R.md
{ printf '%s\n' 'type:: session-archive' 'project:: [[Projects/R]]' 'created:: 2026-09-01' '- ## Archived Session Log' \
    '  - _Entries rotated from [[Projects/R]] by brain-save._'; sessionlog_page 13 2048 | sed -n '6,$p'; } > pages/Projects___R___SessionArchive.md
