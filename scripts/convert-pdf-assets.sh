#!/usr/bin/env bash
# Convert PDF assets to PNG for web display.
# Only converts PDFs that were copied by prepare-content.sh.
# Called conditionally — skipped when the actions/cache hits.
set -euo pipefail

sudo apt-get update -qq
sudo apt-get install -y -qq poppler-utils texlive-extra-utils

# Convert all PDFs in static/projects/ to PNG (handles nested dirs and spaces in filenames)
find static/projects/ -name '*.pdf' -type f | while IFS= read -r pdf; do
  png="${pdf%.pdf}.png"
  pdfcrop "$pdf" "$pdf" > /dev/null 2>&1 || true
  if pdftoppm -png -r 150 -singlefile "$pdf" "${png%.png}" 2>&1; then
    echo "  Converted: $pdf"
  else
    echo "  WARNING: Failed to convert $pdf (skipping)"
  fi
done
