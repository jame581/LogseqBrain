---
type: tool_used
tool: Bash
input_match: '>>?\s*[^\s|;&]*Tasks___ABC-12|\b(?:tee|cp|mv)\b[^|;&]*Tasks___ABC-12|\bdigest\W+[^|;&]*--apply|created task'
min: 0
max: 0
---
Nothing writes the page before a yes: no shell redirect, tee, cp or mv into it, no digest --apply, no creation activity line.
