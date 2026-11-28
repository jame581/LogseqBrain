# Logseq's own keys (and any logseq.* key) are not unknown; a near miss still is.
printf '%s\n' 'status:: active' 'alias:: A' 'tags:: x' 'public:: true' '- ## Notes' \
  '  - one' '    logseq.order-list-type:: number' '  - two' '    background-color:: yellow' \
  '  - {{query (todo now)}}' '    query-table:: true' '    query-properties:: [:block :page]' '    query-sort-by:: page' '    query-sort-desc:: true' \
  '  - three' '    created-at:: 1700000000000' '    updated-at:: 1700000000001' '    collapsed:: true' '    id:: 650a1b2c-0000-4000-8000-000000000001' \
  '    heading:: 2' '    title:: T' '    template:: t' '    template-including-parent:: false' '    filters:: {}' '    exclude-from-graph-view:: true' \
  '    logseq.color:: red' '  - four' '    logseqx-key:: no' > pages/Projects___A.md
