# The heading's own property lines (Logseq writes collapsed:: and id:: there) stay on the heading.
sessionlog_page 20 2048 | awk '{ print } /^- ## Session Log/ { print "  collapsed:: true"; print "  id:: 650a1b2c-0000-4000-8000-000000000001" }' > pages/Projects___R.md
cp pages/Projects___R.md "$TMPDIR/page.before"
