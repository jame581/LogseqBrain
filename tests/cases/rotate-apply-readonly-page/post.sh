# The page was never opened for writing: it is not reported, least of all as NOT restored.
if grep -q 'Projects___R.md NOT restored' "$RUN/err"; then exit 1; fi
if grep -q 'Projects___R.md restored' "$RUN/err"; then exit 1; fi
[ -z "$(find "$TMPDIR" -name 'rollback.*' 2>/dev/null)" ]
chmod 644 "$G/pages/Projects___R.md"
