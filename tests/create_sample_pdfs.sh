#!/usr/bin/env bash
# =============================================================================
# tests/create_sample_pdfs.sh - creates small DUMMY PDF files in papers/inbox
# so the project can be demonstrated without real papers.
# The files only contain a PDF header and a text line (they are test data and
# are not meant to be opened in a PDF viewer).
# Usage: bash tests/create_sample_pdfs.sh
# =============================================================================
set -Eeuo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
INBOX="$ROOT/papers/inbox"
mkdir -p -- "$INBOX"

# make_pdf FILE TEXT - same TEXT => identical content => identical hash.
make_pdf() {
    printf '%%PDF-1.4\n%% %s\n%%%%EOF\n' "$2" > "$1"
}

make_pdf "$INBOX/Machine Learning Basics.pdf"  "content-A"
make_pdf "$INBOX/Neural_Networks_Survey.pdf"   "content-B"
make_pdf "$INBOX/Operating Systems Notes.pdf"  "content-C"
make_pdf "$INBOX/Neural_Networks_Survey_copy.pdf" "content-B"   # duplicate of the one above
echo "Created 4 dummy PDF files in papers/inbox/ (two of them are identical)."
