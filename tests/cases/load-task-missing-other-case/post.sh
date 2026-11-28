! grep -qi 'offer:' "$RUN/out" "$RUN/err" 2>/dev/null || exit 1
if fs_case_insensitive; then
  [ "$(cat "$RUN/exit")" = 0 ] || exit 1
else
  [ "$(cat "$RUN/exit")" = 2 ] || exit 1
  grep -q 'did you mean: Tasks/Abc-12' "$RUN/out" "$RUN/err" || exit 1
fi
