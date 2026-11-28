---
type: regex
target: trace
pattern: 'activity: \d\d:\d\d saved \[\[Projects/Demo\]\][\s\S]*rotated: \d+ entries, '
---
Ordering: the helper's `rotated:` output comes after the save's own `saved` activity line, so the rotation ran after `save-finish`. Real output only: the skill text carries `N`, not digits.
