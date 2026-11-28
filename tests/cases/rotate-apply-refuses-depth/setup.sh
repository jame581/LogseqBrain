# The reviewer's repro (a): entries at 2 spaces under "- ## Session Log", an archive whose plain heading
# holds column-0 entries — the moved entries would nest under its last old entry.
sessionlog_page 20 2048 > pages/Projects___R.md
printf '%s\n' 'type:: session-archive' 'project:: [[Projects/R]]' '## Archived Session Log' '- 2026-01-01: old' '  - child' > pages/Projects___R___SessionArchive.md
