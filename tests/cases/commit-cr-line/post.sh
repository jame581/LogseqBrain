[ "$(cat "$RUN/exit")" -le 1 ] || { echo "exit $(cat "$RUN/exit")"; exit 1; }
od -c "$G/pages/Projects___Dig.md" | grep -q 'l   i   n   e  \\r  \\n' || { echo "\\r lost"; od -c "$G/pages/Projects___Dig.md" | tail -n 3; exit 1; }
grep -q '^  - Map: ' "$G/pages/Projects___Dig.md" || { echo "no Map written"; exit 1; }
