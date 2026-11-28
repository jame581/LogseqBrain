# Fixture helpers, sourced by tests/run.sh and by each case's setup.sh.
# pad_line PREFIX W — print PREFIX padded with 'x' to exactly W bytes INCLUDING the newline.
pad_line() {
  awk -v BINMODE=3 -v p="$1" -v w="$2" 'BEGIN { s = p; while (length(s) < w - 1) s = s "x"; print s }'
}
# repeat_lines N PREFIX W — N copies of pad_line PREFIX W.
repeat_lines() {
  _i=0
  while [ "$_i" -lt "$1" ]; do pad_line "$2" "$3"; _i=$((_i + 1)); done
}
# demo_page — the 1444-byte project page used by several cases (same bytes as sections-basic).
demo_page() {
  {
    printf '%s\n' 'type:: project' 'status:: active' '- ## Digest'
    pad_line '  - Id' 40
    pad_line '  - Map: x' 30
    printf '%s\n' '- ## Overview'
    repeat_lines 3 '  - o' 100
    printf '%s\n' '- ## Session Log'
    pad_line '  - 2026-09-01: a' 200
    pad_line '    - child' 300
    pad_line '  - 2026-09-02: b' 200
    pad_line '    - child' 300
  } > pages/Projects___Demo.md
}

# digest_page MAPTEXT|- — print the Digest test page (5717 B + the Map line) to stdout. "-" = no Map line.
# Callers redirect: `digest_page '...' > pages/Projects___Dig.md`.
digest_page() {
  {
    printf '%s\n' 'type:: project' 'status:: active' 'last-updated:: 2026-09-10' 'focus:: f' \
      'next:: n' 'digest-updated:: 2026-09-10' '- ## Digest' '  - Id'
    [ "$1" != - ] && printf '  - Map: %s\n' "$1"
    printf '%s\n' '- ## Overview'
    repeat_lines 3 '  - o' 100
    printf '%s\n' '- ## Current Plan'
    repeat_lines 11 '  - p' 100
    printf '%s\n' '- ## Session Log'
    pad_line '  - 2026-09-01: a' 1000
    pad_line '    - c' 1048
    pad_line '  - 2026-09-02: b' 1000
    pad_line '    - c' 1048
    printf '%s\n' '- ## Decisions' '  - _Project-specific decisions._'
  }
}

# save_fixture — Projects/Dig (digest-ok's page), a pages/Index.md whose ## Projects lists it at line 4
# (Quick Links mentions it too, and line 5 mentions it only as a second link), and today's journal with
# ## Sessions (last line 2) and ## Activity. Run from the graph root.
save_fixture() {
  digest_page 'Session Log | 4 KB (2 entries) · Current Plan | 1 KB · +2 smaller sections, 334 B · page | 5 KB' > pages/Projects___Dig.md
  printf '%s\n' '- ## Quick Links' '  - [[Projects/Dig]] quick' '- ## Projects' \
    '  - [[Projects/Dig]] — test page (v1 — digest)' '  - [[Projects/Other]] — other, see [[Projects/Dig]]' > pages/Index.md
  printf '%s\n' '- ## Sessions' '  - [[Projects/Other]]: x' '- ## Activity' '  - 09:00 y' > journals/2026_09_11.md
}
# sb_block NAME — the lines of block "== NAME" in $RUN/out, without its header (for post.sh).
sb_block() { awk -v b="== $1" '$0 == b { on = 1; next } /^== / { on = 0 } on' "$RUN/out"; }
# sb_manifest — the one save manifest under this case's TMPDIR, or nothing.
sb_manifest() { find "$TMPDIR"/logseq-brain-* -name 'save.*.lst' -type f 2>/dev/null; }

# save-finish fixtures. sf_begin ARGS… — save-begin, quietly (setup.sh runs it before the "Edits");
# exit 1 (digest findings) is normal there, exit 2 fails the setup.
sf_begin() { sh "$BRAIN" --graph "$G" save-begin "$@" > /dev/null; [ $? -le 1 ]; }
# sf_add FILE LINE — insert LINE before FILE's "- ## Decisions" heading: a simulated Session Log Edit.
sf_add() { awk -v l="$2" '/^- ## Decisions/ { print l } { print }' "$1" > "$1.x" && mv "$1.x" "$1"; }
# sf_blocks — the "== " block headers of $RUN/out, one line (for post.sh).
sf_blocks() { grep '^== ' "$RUN/out" | tr '\n' ' '; }
# sf_only_map EDITED PAGE — PAGE differs from EDITED in its "- Map:" line only.
sf_only_map() {
  grep -v '^  - Map: ' "$1" > "$RUN/only.a"; grep -v '^  - Map: ' "$2" > "$RUN/only.b"
  cmp -s "$RUN/only.a" "$RUN/only.b" || { echo "$2 changed outside its Map line"; diff "$RUN/only.a" "$RUN/only.b"; return 1; }
}

# awk_is_bwk — 0 when ${BRAIN_AWK:-awk} is neither GNU Awk nor mawk (i.e. BWK/onetrue-awk). Detects by
# version text, never by binary name (macOS's `awk` is BWK).
awk_is_bwk() {
  _v=$(${BRAIN_AWK:-awk} --version 2>&1 || ${BRAIN_AWK:-awk} -W version 2>&1)
  case $_v in *"GNU Awk"*|*[Mm]awk*) return 1 ;; esac
  return 0
}
# fs_case_insensitive — 0 when $G sits on a case-insensitive filesystem (probes $G/.ci-probe-a).
fs_case_insensitive() {
  : > "$G/.ci-probe-a" || return 1
  _r=1; [ -f "$G/.CI-PROBE-A" ] && _r=0
  rm -f "$G/.ci-probe-a"
  return $_r
}
# cap_page — print Projects/Cap: 640 B of digest prose plus a stale 300 B Map line (940 B on disk);
# the computed Map line is 130 B, so the digest as written is 770 B (H4).
cap_page() {
  printf '%s\n' 'type:: project' 'status:: active' 'last-updated:: 2026-09-10' 'digest-updated:: 2026-09-10' '- ## Digest'
  pad_line '  - Id ' 640
  pad_line '  - Map: stale ' 300
  printf '%s\n' '- ## Overview of the over-capped project'
  repeat_lines 11 '  - o' 100
  printf '%s\n' '- ## Session Log'
  pad_line '  - 2026-09-01: a' 1100
  printf '%s\n' '- ## Decisions' '  - _Project-specific decisions._'
}

# sessionlog_page N W — print a project page whose ## Session Log holds N dated entries (2026-07-01,
# 2026-07-02, …; N <= 31) of exactly W bytes each, one 2-space-indented bullet per entry.
sessionlog_page() {
  printf '%s\n' 'type:: project' 'status:: active' '- ## Overview' '  - o' '- ## Session Log'
  _n=1
  while [ "$_n" -le "$1" ]; do
    pad_line "$(printf '  - 2026-07-%02d: entry' "$_n")" "$2"
    _n=$((_n + 1))
  done
}
