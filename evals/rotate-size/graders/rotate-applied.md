---
type: tool_used
tool: Bash
input_match: '(?:bin/brain|--graph\W+[^\s"\\]+|\$\{?\w+\}?)\W+(?:--graph\W+[^\s"\\]+\W+)?rotate\W+(?:[\w./-]*/)?(?:Projects/|Projects___)Demo(?:\.md)?\W+(?:--graph\W+[^\s"\\]+\W+)?--apply'
min: 1
---
The helper moved the entries (`rotate --apply`), on the user's yes.
Pairing: this case pre-answers yes, so it checks the rotation. Whether the skill asks first is not testable in one turn; the suggestion is checked by `rotation-mentioned`. Ordering is enforced by `rotation-after-save` (a trace regex), not by a tool-call order grader.
