{ printf '%s\n' 'type:: task' 'status:: active' 'last-updated:: 2026-09-10' 'focus:: f' 'next:: n' \
    'digest-updated:: 2026-09-01' '- ## Digest' '  - Id'
  sessionlog_page 20 2048 | sed -n '3,$p'; } > pages/Tasks___ABC-1.md
sh "$BRAIN" --graph "$G" digest Tasks/ABC-1 --apply > /dev/null
