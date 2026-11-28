sessionlog_page 20 2048 | awk '{ print } /^  - 2026-07-13/ { print "  - note" }' > pages/Projects___R.md
