n=1
while [ $n -le 5 ]; do { printf '%s' "- [[Tasks/ABC-12]] "; awk 'BEGIN{for(i=0;i<190;i++)printf "x"; print ""}'; } > "pages/P$n.md"; n=$((n + 1)); done
{ printf '%s' "- [[Tasks/ABC-12]] "; awk 'BEGIN{for(i=0;i<190;i++)printf "x"; print ""}'; } > pages/P6.md
n=7; while [ $n -le 20 ]; do cp pages/P1.md pages/P$n.md; n=$((n + 1)); done
