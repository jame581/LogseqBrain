# rotcheck.awk — verify a rotation (`brain rotate --apply`) before anything is written.
#   awk -f core.awk -f rotcheck.awk -v nonl=0|1 -v name=PAGENAME -v today=yyyy-MM-dd
#     -v s=N -v e=N -v mpos=N -v ins=N -v lead=ENC -v pu=ENC -v au=ENC
#     -v pa=PAGE_AFTER -v ab=ARCHIVE_BEFORE|"" -v aa=ARCHIVE_AFTER   PAGE_BEFORE
# s..e: the moved lines of the page; mpos: the line the marker follows (0: no marker); ins: the archive
# line the moved lines follow (-1: a new archive, after its header). lead/pu/au: the engine's claims for
# the page's top-level lead, the page's indent unit and the archive's (t = tab, s = space). They are
# recomputed here from the page and the pre-move archive, and a claim that disagrees is refused.
# It reads the files rotate.awk produced and asserts, independently of how they were made:
#   (a) page-after = page-before minus the one range s..e (whole entries of ## Session Log), plus at
#       most the fixed marker line, as the first child of ## Session Log (after the heading's own lines);
#   (b) archive-after = archive-before (or the fixed header) with the moved lines inserted together, in
#       order, at the end of its ## Archived Session Log section;
#   (c) each moved line, leading whitespace removed, is byte-identical to its original;
#   (d) the leading whitespace differs only by the unit conversion, and only when the units differ.
# On success prints d1=<page size change> d2=<archive size change> for commit_pair's size check.
# Any failure: a reason on stderr, exit 2.
{ L[++N] = $0 }

function fail(msg) { printf "brain: rotation check failed — %s; nothing written\n", msg > "/dev/stderr"; exit 2 }
function dec(w) { gsub(/t/, "\t", w); gsub(/s/, " ", w); return w }
function rd(f, arr,   n, t) { n = 0; while ((getline t < f) > 0) arr[++n] = t; close(f); return n }
function strip(x) { sub(/^[ \t]+/, "", x); return x }
function leadof(x) { match(x, /^[ \t]*/); return substr(x, 1, RLENGTH) }

# The archive lead for a page lead w: each whole page unit (by indent_w columns) becomes one archive
# unit, a remainder stays spaces. Identity when the units agree.
function conv(w,   cw, uw, lv, o, k) {
  if (PU == AU) return w
  cw = indent_w(w); uw = indent_w(PU); lv = int(cw / uw); o = ""
  for (k = 0; k < lv; k++) o = o AU
  for (k = 0; k < cw - lv * uw; k++) o = o " "
  return o
}

# unit_of(top, child, fallback) — an indent unit: the top-level lead, else the first child's (a tab,
# or its spaces), else fallback.
function unit_of(top, child, fb) {
  if (top != "") return top
  if (child != "") return (child ~ /^\t/) ? "\t" : child
  return fb
}

# depth(x) — a line's indent level in archive units.
function depth(x) { return indent_w(leadof(x)) / indent_w(AU) }

# The moved entries must land at the archive section's own top-level depth: a deeper or shallower run
# nests under an old entry or out of the section. Checked on the archive as it would be written.
function depth_ok(first, want) {
  if (depth(first) != want) fail("the moved entries would sit at depth " depth(first) " in the archive, its entries at depth " want)
}

# One moved line: archive line n against page line o, checks (c) and (d).
function moved_ok(n, o, i) {
  if ((strip(n) "") != (strip(o) "")) fail("moved line " i " changed after its indentation")
  if ((n "") != (conv(leadof(o)) strip(o))) fail("moved line " i " changed in its indentation")
}

END {
  NONL = nonl; scan()
  s += 0; e += 0; mpos += 0; ins += 0
  if (s < 1 || e < s || e >= N) fail("moved range " s "-" e " is not inside the page")
  k = 0
  for (j = 1; j <= NS; j++) if (SH[j] == "Session Log" && SL[j] < s && e <= SE[j]) k = j
  if (!k) fail("the moved lines are not inside ## Session Log")
  # The marker follows the heading and the heading's own continuation lines (collapsed::, id::).
  hl = SL[k]; while (hl < SE[k] && !FENCE[hl + 1] && cr(L[hl + 1]) !~ /^[ \t]*- /) hl++
  if (mpos && mpos != hl) fail("the marker does not follow the ## Session Log heading and its properties")
  # The page's top level, lead and unit, from the page itself.
  minind = -1; LEAD = ""; child = ""; tl = 0
  for (i = SL[k] + 1; i <= SE[k]; i++) {
    t = cr(L[i])
    if (!FENCE[i] && t ~ /^[ \t]*- /) { ind = indent_w(t); if (minind < 0 || ind < minind) minind = ind }
  }
  for (i = SL[k] + 1; i <= SE[k]; i++) {
    t = cr(L[i])
    if (FENCE[i] || t !~ /^[ \t]*- /) continue
    lw = t; sub(/- .*$/, "", lw)
    if (indent_w(t) == minind) { if (!tl) { LEAD = lw; tl = 1 } }
    else if (child == "") child = lw
  }
  # An undated top-level bullet led differently from the dated entry above it may be that entry's child.
  dl = ""; ds = 0
  for (i = SL[k] + 1; i <= SE[k]; i++) {
    t = cr(L[i])
    if (FENCE[i] || t !~ /^[ \t]*- / || indent_w(t) != minind) continue
    lw = t; sub(/- .*$/, "", lw)
    if (is_dated(t)) { dl = lw; ds = 1 }
    else if (ds && lw != dl) fail("line " i " is an undated bullet indented unlike the entry above it (mixed indentation)")
  }
  PU = unit_of(LEAD, child, "  ")
  if (dec(lead) != LEAD) fail("the engine's top-level lead differs from the page's")
  if (dec(pu) != PU) fail("the engine's indent unit differs from the page's")
  if (FENCE[s] || cr(L[s]) !~ /^[ \t]*- / || indent_w(cr(L[s])) != minind) fail("line " s " is not a top-level bullet")
  if (!is_dated(L[s])) fail("line " s " does not start a dated entry")
  for (i = s; i <= e; i++) {
    t = cr(L[i])
    if (!FENCE[i] && t ~ /^[ \t]*- / && indent_w(t) == minind && !is_dated(t)) fail("line " i " is a top-level bullet without a date")
  }
  t = cr(L[e + 1])
  if (e < SE[k] && (FENCE[e + 1] || t !~ /^[ \t]*- / || indent_w(t) > indent_w(cr(L[s]))))
    fail("the moved run ends inside an entry (line " e ")")
  CRS = (L[SL[k]] ~ /\r$/) ? "\r" : ""
  MK = LEAD "- Older entries: [[" name "/SessionArchive]]" CRS
  if (!mpos) {
    has = 0
    for (i = SL[k] + 1; i <= SE[k]; i++)
      if ((i < s || i > e) && index(L[i], "[[" name "/SessionArchive]]") && bullet_text(L[i]) ~ /^Older entries:/) has = 1
    if (!has) fail("no marker added and none on the page")
  }

  # (a) the page
  NP = rd(pa, P); j = 0
  for (i = 1; i <= N; i++) {
    if (i >= s && i <= e) continue
    j++; if ((P[j] "") != (L[i] "")) fail("page line " i " changed")
    if (i == mpos) { j++; if ((P[j] "") != MK) fail("the marker line is not the fixed text") }
  }
  if (j != NP) fail("the page has " NP " lines, expected " j)
  d1 = mpos ? length(MK) + 1 : 0
  for (i = s; i <= e; i++) d1 -= length(L[i]) + 1

  # (b)-(d) the archive
  NA1 = rd(aa, A1); d2 = 0; M = e - s + 1
  if (ab == "") {
    if (ins != -1) fail("a new archive has no insertion line")
    AU = PU
    if (dec(au) != AU) fail("the engine's archive unit differs from the page's (a new archive is not converted)")
    H[1] = "type:: session-archive" CRS
    H[2] = ((name ~ /^Tasks\//) ? "task:: [[" : "project:: [[") name "]]" CRS
    H[3] = "created:: " today CRS
    H[4] = "- ## Archived Session Log" CRS
    H[5] = LEAD "- _Entries rotated from [[" name "]] by brain-save._" CRS
    for (j = 1; j <= 5; j++) { if ((A1[j] "") != H[j]) fail("archive header line " j " is not the fixed text"); d2 += length(H[j]) + 1 }
    depth_ok(A1[6], depth(H[5]))
    for (i = s; i <= e; i++) { moved_ok(A1[5 + i - s + 1], L[i], i); d2 += length(A1[5 + i - s + 1]) + 1 }
    if (NA1 != 5 + M) fail("the new archive has " NA1 " lines, expected " 5 + M)
  } else {
    NA0 = rd(ab, A0); inf = 0; hk = 0; hend = 0; nh = 0
    for (i = 1; i <= NA0; i++) {
      if (is_fence_line(A0[i])) { A0F[i] = 1; inf = !inf; continue }
      A0F[i] = inf
      if (inf || heading_text(A0[i]) == "") continue
      if (hk && !hend) hend = i - 1
      if (heading_text(A0[i]) == "Archived Session Log") { nh++; if (!hk) hk = i }
    }
    if (nh != 1) fail("the archive has " nh " ## Archived Session Log sections")
    if (!hend) hend = NA0
    inf = 0; for (i = 1; i <= hend; i++) if (is_fence_line(A0[i])) inf = !inf
    if (inf) fail("the archive's code fence is open at the insertion line " hend)
    # The archive's unit, from the pre-move archive's section.
    aminind = -1; atop = ""; achild = ""; atl = 0
    for (i = hk + 1; i <= hend; i++) {
      t = cr(A0[i])
      if (A0F[i] || t !~ /^[ \t]*- /) continue
      ind = indent_w(t); if (aminind < 0 || ind < aminind) aminind = ind
    }
    for (i = hk + 1; i <= hend; i++) {
      t = cr(A0[i])
      if (A0F[i] || t !~ /^[ \t]*- /) continue
      lw = t; sub(/- .*$/, "", lw)
      if (indent_w(t) == aminind) { if (!atl) { atop = lw; atl = 1 } }
      else if (achild == "") achild = lw
    }
    AU = unit_of(atop, achild, PU)
    if (dec(au) != AU) fail("the engine's archive unit differs from the archive's")
    if (aminind >= 0) depth_ok(A1[ins + 1], indent_w(atop) / indent_w(AU))
    if (ins != hend) fail("the insertion line " ins " is not the end of ## Archived Session Log (" hend ")")
    for (i = 1; i <= ins; i++) if ((A1[i] "") != (A0[i] "")) fail("archive line " i " changed")
    if (PU != AU) for (i = s; i <= e; i++) if (FENCE[i]) fail("moved line " i " is fenced code, and its indentation would be converted")
    for (i = s; i <= e; i++) { moved_ok(A1[ins + i - s + 1], L[i], i); d2 += length(A1[ins + i - s + 1]) + 1 }
    for (i = ins + 1; i <= NA0; i++) if ((A1[i + M] "") != (A0[i] "")) fail("archive line " i " changed")
    if (NA1 != NA0 + M) fail("the archive has " NA1 " lines, expected " NA0 + M)
  }
  print "d1=" d1
  print "d2=" d2
}
