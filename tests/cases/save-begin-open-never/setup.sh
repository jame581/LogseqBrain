save_fixture
awk '{ print } /^next:: n$/ { print "open::  a ; ; b " }' pages/Projects___Dig.md > pages/.t && mv pages/.t pages/Projects___Dig.md
