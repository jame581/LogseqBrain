n=1
while [ $n -le 35 ]; do printf '%s\n' "- status:: blocked" > "pages/P$(printf %02d $n).md"; n=$((n + 1)); done
