# rotate.awk — `brain rotate`.  -v rel=REL -v name=PAGENAME -v nonl=0|1 -v mode=plan|apply
#   -v keepmin=5 -v target=16384 -v trigger=32768
#   -v skip=mixed|fence|afence (test-only: skip that refusal, so rotcheck.awk's own is tested)
#   apply also: -v arch=FILE|"" (the existing archive) -v anonl=0|1 -v archrel=REL -v today=yyyy-MM-dd
#               -v outpage=FILE -v outarch=FILE -v outmeta=FILE
# mode=plan prints the dry-run plan and writes nothing. mode=apply writes the would-be page and archive
# to outpage/outarch, the move's parameters to outmeta (for rotcheck.awk), and prints the `rotated:`
# line; it writes nothing when there is nothing to rotate (the plan's reason is printed instead).
# Entry: a top-level child of ## Session Log (the minimum bullet indent in the section) whose text starts
# yyyy-MM-dd, plus every following line up to the next top-level bullet — fenced blocks included, a fence
# line never starts an entry. The moved entries are one contiguous run of the oldest dated entries, ending
# before the first undated top-level bullet that follows a dated entry. An undated top-level bullet whose
# leading whitespace differs from the dated entry above it is refused (exit 2): it may be that entry's child.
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
  # A CRLF page gets CRLF template lines (marker, archive header): the moved lines keep their own.
  CRS = (L[SL[SK]] ~ /\r$/) ? "\r" : ""
}

# TOPLEAD = leading whitespace of a top-level bullet; IUNIT = the indent unit. Fills EN (dated entries), ES[e]/EE[e] (first/last line), EBY[e] (bytes), EDATE[e]; TOPLEAD, IUNIT; MARKER (1 when a top-level "Older entries:" bullet links the archive); BREAK (line of the first undated
# top-level bullet after a dated entry, or 0) and RUN (dated entries before it).
function rot_entries(   i, t, minind, lead, cur, seen, ind, link, d, unit_set, child, dlead) {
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
        dlead = lead
        d = t; sub(/^[ \t]*- (###+ +)?\[?\[?/, "", d)
        EN++; ES[EN] = i; EBY[EN] = 0; EDATE[EN] = substr(d, 1, 10); cur = EN; seen = 1
        if (!BREAK) RUN++
      } else if (seen && lead != dlead && skip != "mixed") {
        # A tab child under a 2-space entry measures as top level: whose child it is cannot be told,
        # and cutting there would split the entry between the two files.
        printf "brain: mixed indentation in ## Session Log of %s — line %d is an undated bullet indented unlike the entry above it; fix the indentation (brain-doctor), then rerun\n", rel, i > "/dev/stderr"
        exit 2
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
  marker = MARKER ? 0 : length(TOPLEAD) + length("- Older entries: " "[[" name "/SessionArchive]]") + length(CRS) + 1
  maxm = EN - keepmin; if (maxm < 0) maxm = 0
  if (RUN < maxm) maxm = RUN
  CUT = 0; MOVED = 0; AFTER = SIZE + marker
  while (AFTER > target + 0 && CUT < maxm) { CUT++; MOVED += EBY[CUT]; AFTER -= EBY[CUT] }
  STOPPED = (AFTER > target + 0 && CUT == RUN && RUN < EN - keepmin)
}

# The cut is by position (oldest first, as entries are appended). A log written newest-first would lose
# its newest entries: refuse when the first entry to move is dated after the last one kept.
function rot_order() {
  if (CUT >= 1 && EDATE[1] > EDATE[EN]) {
    printf "brain: ## Session Log of %s looks newest-first (%s at the top, %s at the bottom) — rotation moves the top entries; not rotating\n", rel, EDATE[1], EDATE[EN] > "/dev/stderr"
    exit 2
  }
}

function rot_plan(   e) {
  printf "session-log: %d B, %d entries (trigger %d B)\n", SIZE, EN, trigger
  if (SIZE <= trigger + 0) { print "plan: nothing to rotate (under trigger)"; exit 0 }
  if (EN <= keepmin + 0) { printf "plan: nothing to rotate (only %d dated entries)\n", EN; exit 0 }
  rot_order()
  for (e = 1; e <= CUT; e++) printf "move: %s\t%d\n", EDATE[e], EBY[e]
  printf "plan: move %d entries, %s → %s/SessionArchive; keep %d (%s)", CUT, hb(MOVED), name, EN - CUT, hb(AFTER)
  if (STOPPED) printf "; stopped at an undated bullet (line %d)", BREAK
  printf "\n"
  exit 0
}

# Leading whitespace as t (tab) / s (space), for passing to rotcheck.awk.
function ws_enc(w) { gsub(/\t/, "t", w); gsub(/ /, "s", w); return w }

function rep(u, n,   o) { o = ""; while (n-- > 0) o = o u; return o }

# The moved line s with its leading whitespace converted from the page's unit IUNIT to the archive's AU:
# each whole IUNIT width (tab = 2 columns, as indent_w counts) becomes one AU, a remainder stays spaces.
function reindent(s,   w, rest, uw, lv) {
  if (!CONV) return s
  rest = s; sub(/^[ \t]+/, "", rest)
  w = indent_w(s); uw = indent_w(IUNIT); lv = int(w / uw)
  return rep(AU, lv) rep(" ", w - lv * uw) rest
}

# Reads the existing archive into A[1..NA]; sets INS (its ## Archived Session Log section's last line)
# and AU (that section's indent unit; IUNIT when it holds no bullet) and CONV (1 when they differ).
function rot_archive(   i, inf, hk, n, t, minind, ind, top, child, lead) {
  NA = 0
  while ((getline t < arch) > 0) A[++NA] = t
  close(arch)
  inf = 0; n = 0; hk = 0; INS = 0
  for (i = 1; i <= NA; i++) {
    if (is_fence_line(A[i])) { AF[i] = 1; inf = !inf; continue }
    AF[i] = inf
    if (inf || heading_text(A[i]) == "") continue
    if (hk && !INS) INS = i - 1
    if (heading_text(A[i]) == "Archived Session Log") { n++; if (!hk) hk = i }
  }
  if (n == 0) { printf "brain: %s has no ## Archived Session Log\n", archrel > "/dev/stderr"; exit 2 }
  if (n > 1) { printf "brain: %s has %d ## Archived Session Log sections — cannot rotate\n", archrel, n > "/dev/stderr"; exit 2 }
  if (!INS) INS = NA
  # Entries appended inside an unclosed fence would become code.
  inf = 0
  for (i = 1; i <= INS; i++) if (is_fence_line(A[i])) inf = !inf
  if (inf && skip != "afence") {
    printf "brain: %s has an unclosed code fence where the entries would go — close it (brain-doctor), then rerun\n", archrel > "/dev/stderr"
    exit 2
  }
  minind = -1; top = ""; child = ""
  for (i = hk + 1; i <= INS; i++) {
    t = cr(A[i])
    if (AF[i] || t !~ /^[ \t]*- /) continue
    ind = indent_w(t)
    if (minind < 0 || ind < minind) minind = ind
  }
  for (i = hk + 1; i <= INS; i++) {
    t = cr(A[i])
    if (AF[i] || t !~ /^[ \t]*- /) continue
    lead = t; sub(/- .*$/, "", lead)
    if (indent_w(t) == minind) { if (top == "") top = lead }
    else if (child == "") child = lead
  }
  if (top != "") AU = top
  else if (child != "") AU = (child ~ /^\t/) ? "\t" : child
  else AU = IUNIT
  CONV = (AU != IUNIT)
  # The moved entries must land at the depth the archive's own entries sit at: converting the unit
  # keeps each line's level, so a different top-level depth would nest them under an old entry.
  if (minind >= 0 && indent_w(top) / indent_w(AU) != indent_w(TOPLEAD) / indent_w(IUNIT)) {
    printf "brain: %s nests entries at a different depth than %s — not rotating\n", archrel, name > "/dev/stderr"
    exit 2
  }
}

# A run that crashed between its two writes left the moved lines at the end of the archive section
# while the page still holds them: refuse rather than append them twice. Checks whether the section
# ends with the first k lines to move, for any k.
function rot_dup(s, e,   k, j, ok, m) {
  m = e - s + 1
  for (k = 1; k <= m && k <= INS; k++) {
    ok = 1
    for (j = 1; j <= k && ok; j++) if ((A[INS - k + j] "") != (reindent(L[s + j - 1]) "")) ok = 0
    if (ok) {
      printf "brain: %s already holds these entries — a previous rotation was interrupted; check both files\n", archrel > "/dev/stderr"
      exit 2
    }
  }
}

# rout(line) buffers one output line; rflush(FILE, nl) writes the buffer to FILE, the last line without
# a newline when nl is 1 (so a file's final-newline status is kept).
function rout(s) { O[++NO] = s }
function rflush(f, nl,   i) {
  for (i = 1; i <= NO; i++) printf "%s%s", O[i], ((i == NO && nl) ? "" : "\n") > f
  close(f); NO = 0
}

function rot_apply(   i, s, e, m) {
  if (SIZE <= trigger + 0) { print "plan: nothing to rotate (under trigger)"; exit 0 }
  if (EN <= keepmin + 0) { printf "plan: nothing to rotate (only %d dated entries)\n", EN; exit 0 }
  if (CUT < 1) { print "plan: nothing to rotate (no entry can move)"; exit 0 }
  rot_order()
  # A column-0 "## Session Log" leaves its entries at column 0, siblings of the heading: there is no
  # archive depth that holds them the same way.
  if (cr(L[SL[SK]]) !~ /^- ## /) { printf "brain: rotate needs a bullet heading (- ## Session Log) in %s\n", name > "/dev/stderr"; exit 2 }
  s = ES[1]; e = EE[CUT]
  CONV = 0; AU = IUNIT; INS = -1
  if (arch != "") { rot_archive(); rot_dup(s, e) }
  # Converting the unit rewrites each line's whole leading whitespace. Inside a fenced block part of
  # that is the code's own indentation, which must stay byte-identical: refuse rather than guess.
  if (CONV && skip != "fence") for (i = s; i <= e; i++) if (FENCE[i]) {
    printf "brain: %s and %s use different indent units, and a moved entry holds fenced code (line %d) — converting would change the code's indentation; not rotating\n", rel, archrel, i > "/dev/stderr"
    exit 2
  }
  # The marker goes before the section's first bullet: after the heading and its own continuation
  # lines (collapsed::, id::), which belong to the heading block and must stay with it.
  m = 0
  if (!MARKER) { m = SL[SK]; while (m < SE[SK] && !FENCE[m + 1] && cr(L[m + 1]) !~ /^[ \t]*- /) m++ }
  # The page: everything but lines s..e, plus the marker as the Session Log's first child.
  NO = 0
  for (i = 1; i <= N; i++) {
    if (i >= s && i <= e) continue
    rout(L[i])
    if (i == m) rout(TOPLEAD "- Older entries: [[" name "/SessionArchive]]" CRS)
  }
  rflush(outpage, nonl + 0)
  # The archive: the header (a new one) or its lines through INS, the moved lines, then the rest.
  NO = 0
  if (arch == "") {
    rout("type:: session-archive" CRS)
    rout(((name ~ /^Tasks\//) ? "task:: [[" : "project:: [[") name "]]" CRS)
    rout("created:: " today CRS)
    rout("- ## Archived Session Log" CRS)
    rout(TOPLEAD "- _Entries rotated from [[" name "]] by brain-save._" CRS)
  } else for (i = 1; i <= INS; i++) rout(A[i])
  for (i = s; i <= e; i++) rout(reindent(L[i]))
  if (arch != "") for (i = INS + 1; i <= NA; i++) rout(A[i])
  rflush(outarch, (arch != "") ? anonl + 0 : 0)
  printf "s=%d\ne=%d\nmpos=%d\nins=%d\nlead=%s\npu=%s\nau=%s\n", s, e, m, INS, ws_enc(TOPLEAD), ws_enc(IUNIT), ws_enc(AU) > outmeta
  close(outmeta)
  printf "rotated: %d %s, %s → %s; kept %d (%s)\n", CUT, ((CUT == 1) ? "entry" : "entries"), hb(MOVED), archrel, EN - CUT, hb(AFTER)
  exit 0
}

END {
  NONL = nonl; scan(); rot_section(); rot_entries(); rot_cut()
  if (mode == "plan") rot_plan()
  if (mode == "apply") rot_apply()
  printf "brain: rotate mode not implemented: %s\n", mode > "/dev/stderr"
  exit 2
}
