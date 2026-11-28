# links.awk — `brain links`. Run from the graph root.
#   -v listfile=FILE -v ctx=N|"" -v max=BYTES -v scope=TEXT -v summary=1|0 ; the page name arrives as
#   ENVIRON["BRAIN_PAGE"] (not -v, which would rewrite backslashes).
# A link is "[[name]]" (also inside "#[[name]]"), matched whole and case-insensitively, outside backticks
# and fences; one per line. A mention is the name's last segment (the text after the last "/") as a whole word
# (not touched by [A-Za-z0-9-]) on a line that is not a link line. The page's own file is skipped.

function wordhit(s, w,   p, b, a, rest, off) {
  off = 0; rest = s
  while ((p = index(rest, w)) > 0) {
    b = (off + p > 1) ? substr(s, off + p - 1, 1) : ""
    a = substr(s, off + p + length(w), 1)
    if (b !~ /[A-Za-z0-9-]/ && a !~ /[A-Za-z0-9-]/) return 1
    off += p; rest = substr(s, off + 1)
  }
  return 0
}

function flush(f, a, b,   i, bytes) {
  bytes = 0
  for (i = a; i <= b; i++) bytes += length(cr(L[i])) + 1
  CTXB += bytes; NWIN++
  if (CTXB > max) { OVER = 1; return }
  WT[f] = WT[f] sprintf("%s:%d-%d\n", f, a, b)
  for (i = a; i <= b; i++) WT[f] = WT[f] cr(L[i]) "\n"
}

BEGIN {
  MAXHITS = 20; MAXBYTES = 4096; MAXFILES = 30
  if (max == "") max = 8192
  name = ENVIRON["BRAIN_PAGE"]; lname = tolower(name)
  tok = lname; sub(/.*\//, "", tok)
  self = name; gsub(/\//, "___", self); self = tolower("pages/" self ".md")
  needle = "[[" lname "]]"
  NL = 0; NM = 0; MF = 0; NFILES = 0; HB = 0; CTXB = 0; NWIN = 0; OVER = 0
  while ((getline f < listfile) > 0) {
    if (tolower(f) == self) continue
    N = 0; inf = 0; nl = 0; nm = 0; wa = 0
    while ((getline ln < f) > 0) L[++N] = ln
    close(f)
    for (i = 1; i <= N; i++) {
      t = cr(L[i])
      if (is_fence_line(t)) { inf = !inf; continue }
      if (inf) continue
      m = tolower(mask_code(t))
      if (index(m, needle)) {
        nl++; HN++
        h = t; sub(/^[ \t]+/, "", h)
        if (length(h) > 200) h = utf8_cut(h, 200) "…"
        HL[HN] = sprintf("%s:%d\t%s", f, i, h); HF[HN] = f
        HB += length(HL[HN]) + 1
        if (ctx != "") {
          a = i - ctx; b = i + ctx
          if (a < 1) a = 1
          if (b > N) b = N
          if (wa && a <= wb + 1) { if (b > wb) wb = b }
          else { if (wa) flush(f, wa, wb); wa = a; wb = b }
        }
      } else if (tok != "" && wordhit(m, tok)) nm++
    }
    if (wa) flush(f, wa, wb)
    for (i = 1; i <= N; i++) delete L[i]
    if (nl) { NFILES++; FN[NFILES] = f; FC[NFILES] = nl; NL += nl }
    if (nm) { NM += nm; MF++ }
  }
  # Order: journals newest first (the list is ascending), then pages A-Z.
  NO = 0
  for (i = NFILES; i >= 1; i--) if (FN[i] ~ /^journals\//) ORD[++NO] = i
  for (i = 1; i <= NFILES; i++) if (FN[i] !~ /^journals\//) ORD[++NO] = i
  if (summary) {
    if (NL == 0) print "links: 0 in 0 files"
    else if (FN[ORD[1]] ~ /^journals\//) printf "links: %d in %s (newest %s)\n", NL, pl(NFILES, "file"), FN[ORD[1]]
    else printf "links: %d in %s\n", NL, pl(NFILES, "file")
    exit 0
  }
  printf "links: %d in %s\n", NL, pl(NFILES, "file")
  printf "mentions: %d in %s\n", NM, pl(MF, "file")
  for (i = 1; i <= NO && i <= MAXFILES; i++) printf "%d\t%s\n", FC[ORD[i]], FN[ORD[i]]
  if (NO > MAXFILES) printf "+%d more files\n", NO - MAXFILES
  if (ctx == "" && NL <= MAXHITS && HB <= MAXBYTES) {
    for (k = 1; k <= NO; k++) for (i = 1; i <= HN; i++) if (HF[i] == FN[ORD[k]]) print HL[i]
    printf "coverage: showed %d of %s in %s (scope: %s)\n", NL, pl(NL, "link"), pl(NFILES, "file"), scope
    exit 0
  }
  if (ctx != "" && !OVER) {
    for (k = 1; k <= NO; k++) printf "%s", WT[FN[ORD[k]]]
    printf "coverage: showed %d of %s in %s, %s (scope: %s)\n", NL, pl(NL, "link"), pl(NWIN, "window"), hb(CTXB), scope
    exit 0
  }
  if (ctx != "")
    printf "coverage: showed 0 of %s in %s — context windows would be %s (cap %s) (scope: %s)\n", pl(NL, "link"), pl(NFILES, "file"), hb(CTXB), hb(max), scope
  else
    printf "coverage: showed 0 of %s in %s (scope: %s) — pass --context N for windows or name a narrower page\n", pl(NL, "link"), pl(NFILES, "file"), scope
  exit 0
}
