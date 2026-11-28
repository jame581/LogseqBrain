# H8: a UTF-8 byte-order mark before the first property (Windows editors write one). type:: project must
# still be read, and the page total counts the BOM's 3 bytes.
printf '\357\273\277type:: project\n- ## Digest\n  - Id\n  - Map: +1 smaller sections, 6 B · page | 104 B\n- ## Notes\n  - n\n' > pages/Projects___Bom.md
