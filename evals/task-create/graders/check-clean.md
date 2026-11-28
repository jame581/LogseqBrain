---
type: regex
target: trace
pattern: 'check pages/Tasks___ABC-12\.md: (?:no baseline [^\n]*?[1-9]\d* finding|\d+ new \((?:[1-9]\d* error|\d+ error, \d+ warn\), \d+ pre-existing.{1,12}digest: [1-9]\d* error))'
match: not_contains
---
No `brain check` line for the new page reports a finding or a new error, even one that was fixed later.
