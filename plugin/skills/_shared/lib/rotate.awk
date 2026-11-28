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

# TOPLEAD = leading whitespace of a top-level bullet; IUNIT = the indent unit. Fills EN (dated entries), ES[e]/EE[e] (first/last line), EBY[e] (bytes), EDATE[e]; TOPLEAD, IUNIT; MARKER (1 when a top-level "Older entries:" bullet links the archive); BREAK (line of the first undated
# top-level bullet after a dated entry, or 0) and RUN (dated entries before it).
function rot_entries(   i, t, minind, lead, cur, seen, ind, link, d, unit_set, child) {
  minind = -1
  for (i = SL[SK] + 1; i <= SE[SK]; i++) {
    if (FENCE[i]) continue
    t = cr(L[i])
    if (t ~ /^[ \t]*- /) { ind = indent_w(t); if (minind < 0 || ind < minind) minind = ind }
  }
  TOPLEAD = ""; IUNIT = ""; unit_set = 0; child = ""; EN = 0; MARKER = 0; BREAK = 0; RUN = 0; cur = 0; seen = 0
  link = "[[" name "/SessionArchive]]"
  for (i = SL[SK] + 1; i <= SE[SK]; i++) {
    t = cr(L[i])
    if (!FENCE[i] && t ~ /^[ \t]*- / && indent_w(t) == minind) {
      cur = 0
      lead = t; sub(/- .*$/, "", lead)
      if (!unit_set) { TOPLEAD = lead; unit_set = 1 }
      if (index(t, link) && bullet_text(t) ~ /^Older entries:/) MARKER = 1
      if (is_dated(t)) {
        d = t; sub(/^[ \t]*- (###+ +)?\[?\[?/, "", d)
        EN++; ES[EN] = i; EBY[EN] = 0; EDATE[EN] = substr(d, 1, 10); cur = EN; seen = 1
        if (!BREAK) RUN++
      } else if (seen && !BREAK) BREAK = i
    }
    else if (!FENCE[i] && child == "" && t ~ /^[ \t]*- / && indent_w(t) > minind) { child = t; sub(/- .*$/, "", child) }
    if (cur) { EE[cur] = i; EBY[cur] += lbytes(i) }
  }
  # IUNIT: one indent step: TOPLEAD when it is not empty, else the first child's lead (a tab, or its spaces).
  if (TOPLEAD != "") IUNIT = TOPLEAD
  else if (child ~ /^\t/) IUNIT = "\t"
  else IUNIT = (child != "") ? child : "  "
}

# Fills CUT (entries to move) and STOPPED (1 when the run limit, not the target, ended the cut); sets SIZE
# (section bytes now), AFTER (section bytes after the move), MOVED (bytes moved).
function rot_cut(   marker, maxm) {
  SIZE = lbytes(SL[SK]) + SB[SK]
  marker = MARKER ? 0 : length(TOPLEAD) + length("- Older entries: " "[[" name "/SessionArchive]]") + 1
  maxm = EN - keepmin; if (maxm < 0) maxm = 0
  if (RUN < maxm) maxm = RUN
  CUT = 0; MOVED = 0; AFTER = SIZE + marker
  while (AFTER > target + 0 && CUT < maxm) { CUT++; MOVED += EBY[CUT]; AFTER -= EBY[CUT] }
  STOPPED = (AFTER > target + 0 && CUT == RUN && RUN < EN - keepmin)
}

function rot_plan(   e) {
  printf "session-log: %d B, %d entries (trigger %d B)\n", SIZE, EN, trigger
  if (SIZE <= trigger + 0) { print "plan: nothing to rotate (under trigger)"; exit 0 }
  if (EN <= keepmin + 0) { printf "plan: nothing to rotate (only %d dated entries)\n", EN; exit 0 }
  for (e = 1; e <= CUT; e++) printf "move: %s\t%d\n", EDATE[e], EBY[e]
  printf "plan: move %d entries, %s → %s/SessionArchive; keep %d (%s)", CUT, hb(MOVED), name, EN - CUT, hb(AFTER)
  if (STOPPED) printf "; stopped at an undated bullet (line %d)", BREAK
  printf "\n"
  exit 0
}

END {
  NONL = nonl; scan(); rot_section(); rot_entries(); rot_cut()
  if (mode == "plan") rot_plan()
  printf "brain: rotate mode not implemented: %s\n", mode > "/dev/stderr"
  exit 2
}
