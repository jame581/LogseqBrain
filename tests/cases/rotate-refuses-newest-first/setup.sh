# Newest first: position-based cutting would archive the newest entries.
{ sessionlog_page 20 2048 | sed -n '1,5p'; sessionlog_page 20 2048 | sed -n '6,$p' | sort -r; } > pages/Projects___R.md
