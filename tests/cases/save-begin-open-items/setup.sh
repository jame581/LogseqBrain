save_fixture
awk '{ print } /^next:: n$/ { print "open:: a · b; c"; print "open-checked:: 2026-08-01" }' pages/Projects___Dig.md > pages/.t && mv pages/.t pages/Projects___Dig.md
