printf '%s\n' 'status:: active' '- ## Notes' '  - old' > pages/Tasks___Chk.md
sh "$BRAIN" --graph "$G" sections Tasks/Chk > /dev/null
printf '%s\n' '  - why:: because' >> pages/Tasks___Chk.md
