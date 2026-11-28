#!/bin/sh
# Render the vocabulary tables of plugin/skills/_shared/lib/properties.txt (markdown, to stdout).
# Dev-only. properties.md embeds this output between <!-- vocab:begin --> and <!-- vocab:end -->.
# Usage: sh tools/vocab/render.sh [properties.txt]
ROOT=$(cd "$(dirname "$0")/../.." && pwd)
LC_ALL=C; export LC_ALL
awk -F '\t' '
  # A raw | inside a cell (active|paused|done) would split the column: escape it.
  function esc(s) { gsub(/\|/, "\\|", s); return s }
  /^#/ || NF == 0 { next }
  $1 == "key" { K[++nk] = sprintf("| `%s::` | %s | %s | %s |", $2, $3, ($4 == "legacy" ? "legacy (accepted, never written)" : "written"), esc($5)) }
  $1 == "pre" { K[++nk] = sprintf("| `%s*::` (any key starting `%s`) | %s | %s | %s |", $2, $2, $3, ($4 == "legacy" ? "legacy (accepted, never written)" : "written"), esc($5)) }
  $1 == "syn" { S[++ns] = sprintf("| `%s::` | `%s::` |", $2, $3) }
  END {
    print "| Key | Where | State | Meaning |"
    print "|---|---|---|---|"
    for (i = 1; i <= nk; i++) print K[i]
    print ""
    print "| Synonym | Use instead |"
    print "|---|---|"
    for (i = 1; i <= ns; i++) print S[i]
  }' "${1:-$ROOT/plugin/skills/_shared/lib/properties.txt}"
