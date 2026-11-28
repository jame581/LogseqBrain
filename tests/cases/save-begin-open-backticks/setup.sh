save_fixture
awk '{ print } /^next:: n$/ { print "open:: use `a · b; c` here; d"; print "open-checked:: 2026-09-01" }' pages/Projects___Dig.md > pages/.t && mv pages/.t pages/Projects___Dig.md
