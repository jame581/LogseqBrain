# properties.md's generated block must equal a fresh render of lib/properties.txt.
md="$ROOT/plugin/skills/_shared/properties.md"
sed -n '/<!-- vocab:begin -->/,/<!-- vocab:end -->/p' "$md" | sed '1d;$d' > "$RUN/vocab.committed"
sh "$ROOT/tools/vocab/render.sh" > "$RUN/vocab.fresh" || exit 1
diff "$RUN/vocab.committed" "$RUN/vocab.fresh"
