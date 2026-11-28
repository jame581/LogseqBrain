! grep -q '^over:' "$RUN/out" || { echo "over: reported"; grep '^over:' "$RUN/out"; exit 1; }
grep -q '^  - Map: Overview of the over-capped project | 1 KB' "$G/pages/Projects___Cap.md" || { echo "Map not rewritten"; exit 1; }
