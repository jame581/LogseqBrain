sessionlog_page 20 2048 | awk '{ print } /^- ## Session Log/ { print "  - Older entries: [[Projects/R/SessionArchive]]" }' > pages/Projects___R.md
cp pages/Projects___R.md "$TMPDIR/page.before"
