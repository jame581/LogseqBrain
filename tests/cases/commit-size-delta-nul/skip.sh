# BWK awk cuts a line at a NUL byte, so its rewrite drops bytes the line compare cannot see; only the
# size check catches that. gawk and mawk keep NULs and write the page correctly.
! awk_is_bwk
