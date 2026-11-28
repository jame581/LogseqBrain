save_fixture
awk '{ print } /^next:: n$/ { print "open:: a"; print "open-checked:: soon" }' pages/Projects___Dig.md > pages/.t && mv pages/.t pages/Projects___Dig.md
