# A TERM after the truncating write but before the write is marked done: the cleanup trap must put
# the original page back byte-for-byte.
digest_page - > pages/Projects___Dig.md
cp pages/Projects___Dig.md "$TMPDIR/before.md"
