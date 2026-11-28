mkdir -p journals
n=1
while [ $n -le 25 ]; do
  printf '%s\n' "- link [[Tasks/ABC-12]] $n" > "journals/2026_08_$(printf %02d $n).md"
  n=$((n + 1))
done
