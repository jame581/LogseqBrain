# Exactly one unknown-property-key finding: logseqx-key, which only looks like the prefix.
[ "$(grep -c "$(printf '\tunknown-property-key\t')" "$RUN/out")" = 1 ]
grep -q 'logseqx-key:: is not in the vocabulary' "$RUN/out"
