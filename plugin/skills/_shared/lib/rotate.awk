# rotate.awk — `brain rotate`.  -v rel=REL -v name=PAGENAME -v nonl=0|1 -v mode=plan
#   -v keepmin=5 -v target=16384 -v trigger=32768
# mode=plan prints the dry-run plan and writes nothing. (mode=apply is added beside it, reusing
# rot_entries() and rot_cut().)
# Entry: a top-level child of ## Session Log (the minimum bullet indent in the section) whose text starts
# yyyy-MM-dd, plus every following line up to the next top-level bullet — fenced blocks included, a fence
# line never starts an entry. The moved entries are one contiguous run of the oldest dated entries, ending
# before the first undated top-level bullet that follows a dated entry.
# The target is measured on the whole section after the move: heading + the archive marker (when not
# already there) + undated bullets + kept entries.
{ L[++N] = $0 }

# Locates the one ## Session Log; sets SK (its section index). Exits 2 when there is none or several.
function rot_section(   k, n) {
  n = 0
  for (k = 1; k <= NS; k++) if (SH[k] == "Session Log") { n++; SK = k }
  if (n != 1) {
    printf "brain: %s has %d ## Session Log sections — cannot rotate\n", rel, n > "/dev/stderr"
    exit 2
  }
}

# Fills EN (dated entries), ES[e]/EE[e] (first/last line), EBY[e] (bytes), EDATE[e]; UNIT (the page's indent
# unit); MARKER (1 when the archive link is already in the section); BREAK (line of the first undated
# top-level bullet after a dated entry, or 0) and RUN (dated entries before it).
function rot_entries(   i, t, minind, lead, cur, seen, ind, link) {
  minind = -1
  for (i = SL[SK] + 1; i <= SE[SK]; i++) {
    if (FENCE[i]) continue
    t = cr(L[i])
    if (t ~ /^[ \t]*- /) { ind = indent_w(t); if (minind < 0 || ind < minind) minind = ind }
  }
  UNIT = "  "; unit_set = 0; EN = 0; MARKER = 0; BREAK = 0; RUN = 0; cur = 0; seen = 0
  link = "[[" name "/SessionArchive]]"
  for (i = SL[SK] + 1; i <= SE[SK]; i++) {
    t = cr(L[i])
    if (!FENCE[i] && index(t, link)) MARKER = 1
    if (!FENCE[i] && t ~ /^[ \t]*- / && indent_w(t) == minind) {
      cur = 0
      lead = t; sub(/- .*$/, "", lead)
      if (!unit_set) { UNIT = lead; unit_set = 1 }
      if (bullet_text(t) ~ /^[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]/) {
        EN++; ES[EN] = i; EBY[EN] = 0; EDATE[EN] = substr(bullet_text(t), 1, 10); cur = EN; seen = 1
        if (!BREAK) RUN++
      } else if (seen && !BREAK) BREAK = i
    }
    if (cur) { EE[cur] = i; EBY[cur] += lbytes(i) }
  }
}

# Fills CUT (entries to move) and STOPPED (1 when the run limit, not the target, ended the cut); sets SIZE
# (section bytes now), AFTER (section bytes after the move), MOVED (bytes moved).
function rot_cut(   marker, maxm, m, b) {
  SIZE = lbytes(SL[SK]) + SB[SK]
  marker = MARKER ? 0 : length(UNIT) + length("- Older entries: " "[[" name "/SessionArchive]]") + 1
  maxm = EN - keepmin; if (maxm < 0) maxm = 0
  if (RUN < maxm) maxm = RUN
  CUT = 0; MOVED = 0; AFTER = SIZE + marker
  while (AFTER > target + 0 && CUT < maxm) { CUT++; MOVED += EBY[CUT]; AFTER -= EBY[CUT] }
  STOPPED = (AFTER > target + 0 && CUT == RUN && RUN < EN - keepmin)
}

END {
  NONL = nonl; scan(); rot_section(); rot_entries(); rot_cut()
  if (mode == "plan") {
    printf "session-log: %d B, %d entries (trigger %d B)\n", SIZE, EN, trigger
    if (SIZE <= trigger + 0) { print "plan: nothing to rotate (under trigger)"; exit 0 }
    if (EN <= keepmin + 0) { printf "plan: nothing to rotate (only %d dated entries)\n", EN; exit 0 }
    for (e = 1; e <= CUT; e++) printf "move: %s\t%d\n", EDATE[e], EBY[e]
    printf "plan: move %d entries, %s → %s/SessionArchive; keep %d (%s)", CUT, hb(MOVED), name, EN - CUT, hb(AFTER)
    if (STOPPED) printf "; stopped at an undated bullet (line %d)", BREAK
    printf "\n"
    exit 0
  }
  printf "brain: rotate mode not implemented: %s\n", mode > "/dev/stderr"
  exit 2
}
