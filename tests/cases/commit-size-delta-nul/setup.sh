# H9: a NUL byte in a non-digest line. The would-be file is shorter than the Map change accounts for.
digest_page - > pages/Projects___Dig.md
printf '  - nul \000 tail\n' >> pages/Projects___Dig.md
cp pages/Projects___Dig.md "$TMPDIR/before.md"
