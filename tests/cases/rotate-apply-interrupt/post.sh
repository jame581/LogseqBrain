set -e
[ ! -e "$G/pages/Projects___R___SessionArchive.md" ]
# The page was never written, so it is not rewritten either, and no staged rollback copy is left behind.
if grep -q 'Projects___R.md restored' "$RUN/err"; then exit 1; fi
[ -z "$(find "$TMPDIR" -name 'rollback.*' 2>/dev/null)" ]
