n=1
while [ $n -le 35 ]; do printf '%s\n' "- [[Tasks/ABC-12]]" > "pages/P$(printf %02d $n).md"; n=$((n + 1)); done
