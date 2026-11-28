# H5: the digest's last bullet owns a fenced block. The Map goes after the closing fence, at the
# bullet's indentation — not between the bullet and its fence.
fence_page() {
  printf '%s\n' 'type:: project' '- ## Digest' '  - Id' '  - Hazard: x' '    ```' '    code' '    ```'
  [ -n "$1" ] && printf '  - Map: %s\n' "$1"
  printf '%s\n' '- ## Notes' '  - n'
}
fence_page '' > pages/Projects___F.md
