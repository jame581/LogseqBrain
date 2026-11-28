! grep -q 'oversized-digest' "$RUN/out" || { echo "oversized-digest reported"; grep oversized "$RUN/out"; exit 1; }
grep -q 'stale-map' "$RUN/out" || { echo "stale-map missing — lint did not run the digest rules"; cat "$RUN/out"; exit 1; }
