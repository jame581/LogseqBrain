sessionlog_page 20 2048 | awk '{ print } /^  - 2026-07-01/ { print "    - 2026-06-01: nested" }' > pages/Projects___R.md
