b=$(find "$TMPDIR"/logseq-brain-* -name 'pages%Projects___R.md' -type f | head -n 1)
[ -n "$b" ]
! grep -q 'later line' "$b"
