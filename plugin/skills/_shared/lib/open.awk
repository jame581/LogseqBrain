# open.awk — save-begin's "== open" block: the page-top open:: items and when they were last checked.
#   -v today=yyyy-MM-dd   the day ages are measured against
# Items split on " · " and "; " outside backtick spans; trimmed; empty ones dropped.
{ L[++N] = $0 }
END {
  NONL = nonl; scan_props()
  v = ("open" in PROP) ? PROP["open"] : ""
  m = mask_code(v); n = length(v); st = 1; ni = 0; i = 1
  while (i <= n + 1) {
    w = 0
    if (i <= n) {
      if (substr(m, i, 4) == " · ") w = 4      # " · " is 4 bytes: U+00B7 is two
      else if (substr(m, i, 2) == "; ") w = 2
      if (w == 0) { i++; continue }
    }
    t = substr(v, st, i - st)
    sub(/^[ \t]+/, "", t); sub(/[ \t\r]+$/, "", t)
    if (t != "") ITEM[++ni] = t
    if (i > n) break
    st = i + w; i = st
  }
  if (ni == 0) { print "open: none"; exit 0 }
  for (i = 1; i <= ni; i++) print "open: " ITEM[i]
  oc = ("open-checked" in PROP) ? PROP["open-checked"] : ""
  sub(/^[ \t]+/, "", oc); sub(/[ \t\r]+$/, "", oc)
  if (oc == "") print "open-checked: never · ask"
  else if (days(oc) < 0 || days(oc) > days(today)) print "open-checked: invalid (" oc ") · ask"
  else {
    a = days(today) - days(oc)
    print "open-checked: " oc " (" dd(a) ")" ((a > 30) ? " · ask" : "")
  }
}
