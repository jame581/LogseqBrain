# One CRLF line outside the digest: the byte check counts the \r, the write keeps it.
digest_page - > pages/Projects___Dig.md
printf '  - crlf line\r\n' >> pages/Projects___Dig.md
