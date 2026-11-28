# where.awk — `brain where`. Run from the graph root.
#   -v listfile=FILE -v scope=TEXT ; the query "key" or "key::value" arrives as ENVIRON["BRAIN_WHERE"]
#   (not -v, which would rewrite backslashes).
# A property line is "[ws][- ]key:: value" (key case-insensitive), outside backticks and fences. With a value
# in the query, the line's value must contain it (case-insensitive substring).

BEGIN {
  MAXHITS = 20; MAXBYTES = 4096; MAXFILES = 30
  q = ENVIRON["BRAIN_WHERE"]
  p = index(q, "::")
  if (p > 0) { key = substr(q, 1, p - 1); want = tolower(substr(q, p + 2)); sub(/^[ \t]+/, "", want); sub(/[ \t]+$/, "", want) }
  else { key = q; want = "" }
  lkey = tolower(key); kl = length(lkey) + 2
  N = 0; NFILES = 0; NH = 0; HN = 0; HB = 0
  while ((getline f < listfile) > 0) {
    nh = 0; inf = 0
    while ((getline ln < f) > 0) {
      N++
      t = cr(ln)
      if (is_fence_line(t)) { inf = !inf; continue }
      if (inf) continue
      m = mask_code(t)
      pre = m; sub(/^[ \t]*(- )?/, "", pre)
      off = length(m) - length(pre)
      if (tolower(substr(pre, 1, kl)) != lkey "::") continue
      c = substr(pre, kl + 1, 1)
      if (c != "" && c != " " && c != "\t") continue
      val = substr(t, off + kl + 1); sub(/^[ \t]+/, "", val); sub(/[ \t]+$/, "", val)
      if (want != "" && index(tolower(val), want) == 0) continue
      h = substr(t, off + 1, kl) " " val
      if (length(h) > 200) h = utf8_cut(h, 200) "…"
      nh++; HN++
      HL[HN] = sprintf("%s:%d\t%s", f, N, h); HF[HN] = f
      HB += length(HL[HN]) + 1
    }
    close(f); N = 0
    if (nh) { NFILES++; FN[NFILES] = f; FC[NFILES] = nh; NH += nh }
  }
  NO = 0
  for (i = NFILES; i >= 1; i--) if (FN[i] ~ /^journals\//) ORD[++NO] = i
  for (i = 1; i <= NFILES; i++) if (FN[i] !~ /^journals\//) ORD[++NO] = i
  printf "where: %d in %s\n", NH, pl(NFILES, "file")
  if (NH <= MAXHITS && HB <= MAXBYTES) {
    for (k = 1; k <= NO; k++) for (i = 1; i <= HN; i++) if (HF[i] == FN[ORD[k]]) print HL[i]
    printf "coverage: showed %d of %s in %s (scope: %s)\n", NH, pl(NH, "line"), pl(NFILES, "file"), scope
    exit 0
  }
  for (i = 1; i <= NO && i <= MAXFILES; i++) printf "%d\t%s\n", FC[ORD[i]], FN[ORD[i]]
  if (NO > MAXFILES) printf "+%d more files\n", NO - MAXFILES
  printf "coverage: showed 0 of %s in %s (scope: %s) — name a narrower key::value or --page for the lines\n", pl(NH, "line"), pl(NFILES, "file"), scope
  exit 0
}
