#!/bin/bash
# Build cv.pdf and copy it to the website and the Dokumenty folder,
# so all three copies are always the same file.
#
# Usage: ./build.sh            build and copy
#        ./build.sh --no-copy  build only
#
# Paths can be changed with SITE_PDF and DOCS_DIR.
set -euo pipefail
cd "$(dirname "$0")"

SITE_PDF="${SITE_PDF:-$HOME/Documents/PersonalWebsite/public/jakub-wisniewski-cv.pdf}"
DOCS_DIR="${DOCS_DIR:-$HOME/Documents/dokumenty}"
DOCS_PDF="$DOCS_DIR/Jakub_Wisniewski_CV.pdf"

# Stamp the PDF with cv.tex's time, not the build time, so the same cv.tex
# always gives the same file and an unchanged CV is not moved to "OLD CV".
if [ "$(uname)" = "Darwin" ]; then
  SOURCE_DATE_EPOCH=$(stat -f %m cv.tex)
else
  SOURCE_DATE_EPOCH=$(stat -c %Y cv.tex)
fi
export SOURCE_DATE_EPOCH FORCE_SOURCE_DATE=1

# pdflatex twice so the page numbers (1/2, 2/2) are right
pdflatex -interaction=nonstopmode -halt-on-error cv.tex >/dev/null
pdflatex -interaction=nonstopmode -halt-on-error cv.tex >/dev/null
echo "Built cv.pdf ($(pdfinfo cv.pdf 2>/dev/null | awk '/^Pages/ {print $2}') pages)"

[ "${1:-}" = "--no-copy" ] && exit 0

if [ -d "$(dirname "$SITE_PDF")" ]; then
  cp cv.pdf "$SITE_PDF"
  echo "Copied to $SITE_PDF"
else
  echo "Skipped website copy, folder not found: $(dirname "$SITE_PDF")"
fi

if [ -d "$DOCS_DIR" ]; then
  if [ -f "$DOCS_PDF" ] && ! cmp -s cv.pdf "$DOCS_PDF"; then
    # keep the old CV in "OLD CV", named by the month it was made
    mkdir -p "$DOCS_DIR/OLD CV"
    if [ "$(uname)" = "Darwin" ]; then
      month=$(stat -f %Sm -t %Y-%m "$DOCS_PDF")
    else
      month=$(date -r "$DOCS_PDF" +%Y-%m)
    fi
    old="$DOCS_DIR/OLD CV/Jakub_Wisniewski_CV_$month.pdf"
    n=2
    while [ -e "$old" ]; do
      old="$DOCS_DIR/OLD CV/Jakub_Wisniewski_CV_$month-$n.pdf"
      n=$((n + 1))
    done
    mv "$DOCS_PDF" "$old"
    echo "Moved old CV to $old"
  fi
  cp cv.pdf "$DOCS_PDF"
  echo "Copied to $DOCS_PDF"
else
  echo "Skipped Dokumenty copy, folder not found: $DOCS_DIR"
fi
