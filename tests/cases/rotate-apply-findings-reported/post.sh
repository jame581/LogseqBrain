set -e
grep -q '^  - 2026-06-30: merged PR #44$' "$G/pages/Projects___R___SessionArchive.md"
grep -q '^pages/Projects___R___SessionArchive.md:6	' "$RUN/out"
grep -q '^check pages/Projects___R___SessionArchive.md: 1 new (1 error' "$RUN/out"
