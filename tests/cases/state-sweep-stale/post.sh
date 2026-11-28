_sd=$(cat "$TMPDIR/sweep-dir")
[ ! -e "$_sd/run.99999" ] || { echo "stale run.99999 still present"; exit 1; }
[ -e "$_sd/rollback.99999" ] || { echo "rollback.99999 was removed"; exit 1; }
[ -e "$_sd/run.99998" ] || { echo "fresh run.99998 was removed"; exit 1; }
