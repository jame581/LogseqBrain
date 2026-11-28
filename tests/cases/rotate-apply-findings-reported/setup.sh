# The oldest entry predates the #-escaping rule: it moves verbatim and the check reports it.
sessionlog_page 20 2048 | awk '{ print } /^- ## Session Log/ { print "  - 2026-06-30: merged PR #44" }' > pages/Projects___R.md
