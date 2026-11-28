demo_page
sh "$BRAIN" --graph "$G" sections Projects/Demo > /dev/null || exit 1
_b=$(find "$TMPDIR" -type d -name base | head -n 1)
[ -n "$_b" ] || exit 1
_sd=$(dirname "$_b")
mkdir "$_sd/run.99999" "$_sd/rollback.99999" "$_sd/run.99998" || exit 1
touch -t 202001010000 "$_sd/run.99999" "$_sd/rollback.99999"
printf '%s\n' "$_sd" > "$TMPDIR/sweep-dir"
