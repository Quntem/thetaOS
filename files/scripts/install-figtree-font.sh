#!/usr/bin/env bash
set -euo pipefail

# Pin to the upstream Figtree release commit so image builds are repeatable.
font_url="https://raw.githubusercontent.com/googlefonts/figtree/032dfa7fe219ef3a02890d6d3add84eacc9aebfe/fonts/variable"
font_dir="/usr/share/fonts/figtree"
tmp_dir="$(mktemp -d)"
trap 'rm -rf "$tmp_dir"' EXIT

curl --fail --location --silent --show-error \
  "$font_url/Figtree%5Bwght%5D.ttf" \
  --output "$tmp_dir/Figtree[wght].ttf"
curl --fail --location --silent --show-error \
  "$font_url/Figtree-Italic%5Bwght%5D.ttf" \
  --output "$tmp_dir/Figtree-Italic[wght].ttf"
curl --fail --location --silent --show-error \
  "https://raw.githubusercontent.com/googlefonts/figtree/032dfa7fe219ef3a02890d6d3add84eacc9aebfe/OFL.txt" \
  --output "$tmp_dir/OFL.txt"

install -D -m 0644 "$tmp_dir/Figtree[wght].ttf" "$font_dir/Figtree[wght].ttf"
install -D -m 0644 "$tmp_dir/Figtree-Italic[wght].ttf" "$font_dir/Figtree-Italic[wght].ttf"
install -D -m 0644 "$tmp_dir/OFL.txt" "$font_dir/OFL.txt"

fc-cache --force "$font_dir"
