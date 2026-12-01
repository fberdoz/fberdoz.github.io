#!/usr/bin/env bash
# Prepare Hugo content from knowledge-base data.
# Copies CV data and project pages (with smart asset filtering).
set -euo pipefail

# --- CV data ---
mkdir -p data static/papers
cp _kb/cv/cv.yaml data/
cp _kb/cv/publications.yaml data/ 2>/dev/null || true
cp _kb/cv/teaching.yaml data/ 2>/dev/null || true
cp _kb/cv/cv.pdf static/papers/ 2>/dev/null || true
cp _kb/cv/cv-long.pdf static/papers/ 2>/dev/null || true

# --- Project pages ---
# Only processes projects that have both a page.md (or page.html) AND
# a matching project: entry in publications.yaml.
# Assets are selectively copied: only files referenced in the page content.
mkdir -p content/projects
for dir in _kb/projects/*/; do
  name=$(basename "$dir")

  # Find page source
  src=""
  [ -f "$dir/page.md" ] && src="$dir/page.md"
  [ -z "$src" ] && [ -f "$dir/page.html" ] && src="$dir/page.html"
  [ -z "$src" ] && continue

  # Skip if no matching (uncommented) publication entry. Stay silent: the CI
  # log is public and must not name unpublished projects.
  grep -qE "^ +project: *\"?${name}\"? *$" data/publications.yaml || continue

  # Inject frontmatter and copy page
  { echo '---'; echo "publication: \"$name\""; echo '---'; cat "$src"; } > "content/projects/$name.md"
  echo "  Project page: $name"

  # Collect assets referenced in page content
  # Matches: src="assets/foo.pdf", src="assets/file with spaces.pdf", ![alt](assets/bar.png)
  assets=$(grep -oP 'src="assets/\K[^"]+' "$src" || true)
  assets+=$'\n'$(grep -oP '!\[[^\]]*\]\(assets/\K[^)]+' "$src" || true)

  # Also include the thumbnail from publications.yaml (stored as .png, source is .pdf)
  thumb=$(grep -A20 "project: *\"*${name}\"*" data/publications.yaml | grep -oP 'thumbnail: *"assets/\K[^"]+' | head -1 || true)
  if [ -n "$thumb" ]; then
    # Add the PDF source version of the thumbnail
    assets+=$'\n'"${thumb%.png}.pdf"
  fi
  if [ -n "$assets" ] && [ -d "$dir/assets" ]; then
    mkdir -p "static/projects/$name/assets"
    while IFS= read -r asset; do
      if [ -f "$dir/assets/$asset" ]; then
        mkdir -p "static/projects/$name/assets/$(dirname "$asset")"
        cp "$dir/assets/$asset" "static/projects/$name/assets/$asset"
        echo "    Asset: $asset"
      fi
    done <<< "$assets"
  fi
done

# Rewrite .pdf → .png in img src attributes (browsers can't render PDFs in <img>)
for md in content/projects/*.md; do
  [ -f "$md" ] || continue
  sed -i 's/\(<img[^>]*src="[^"]*\)\.pdf"/\1.png"/g' "$md"
done

# --- Teaching guides ---
# Canonical versions live in the knowledge-base (notes/guides/); copied verbatim.
cp _kb/notes/guides/*-guide.md content/teaching/

rm -rf _kb
