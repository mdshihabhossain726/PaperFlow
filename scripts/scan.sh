#!/usr/bin/env bash
# =============================================================================
# scripts/scan.sh - Feature 2: PDF File Scanner
#
# Scans papers/inbox and papers/organized, lists every PDF with its size and
# location, prints a summary and saves the report in reports/.
# Exit status: 0 on success.
# =============================================================================
set -Eeuo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=common.sh
source "$SCRIPT_DIR/common.sh"

SECTION_COUNT=0   # files found by the last scan_section call
SECTION_BYTES=0   # their total size in bytes

# scan_section LABEL DIR - prints a table of the PDFs below DIR.
# NOTE: plain text only (no colours) because the output is saved to a file.
scan_section() {
    local label="$1" dir="$2" f size n=0 bytes=0
    local -a files=()
    SECTION_COUNT=0
    SECTION_BYTES=0
    echo
    echo "[$label]  $(rel_path "$dir")"
    mapfile -d '' -t files < <(find_pdfs "$dir")
    if ((${#files[@]} == 0)); then
        echo "  (no PDF files found)"
        return 0
    fi
    printf '  %-4s %-10s %-38s %s\n' "No." "Size" "Location" "File name"
    for f in "${files[@]}"; do
        size="$(stat -c %s -- "$f")"
        n=$((n + 1))
        bytes=$((bytes + size))
        printf '  %-4s %-10s %-38s %s\n' "$n" "$(human_size "$size")" \
            "$(dirname "$(rel_path "$f")")" "$(basename "$f")"
    done
    SECTION_COUNT=$n
    SECTION_BYTES=$bytes
}

# Prints the whole report (it is redirected into a file by main).
build_report() {
    local inbox_count organized_count total_bytes topic count
    echo "PaperFlow - PDF Scan Report"
    echo "Generated : $(date '+%Y-%m-%d %H:%M:%S')"
    echo "Project   : $PROJECT_ROOT"
    echo "----------------------------------------------------------------"

    scan_section "INBOX" "$INBOX_DIR"
    inbox_count=$SECTION_COUNT
    total_bytes=$SECTION_BYTES

    scan_section "ORGANIZED" "$ORGANIZED_DIR"
    organized_count=$SECTION_COUNT
    total_bytes=$((total_bytes + SECTION_BYTES))

    echo
    echo "----------------------------------------------------------------"
    echo "SUMMARY"
    echo "  Inbox PDFs        : $inbox_count"
    echo "  Organized PDFs    : $organized_count"
    echo "  Total PDFs        : $((inbox_count + organized_count))"
    echo "  Total size        : $(human_size "$total_bytes")"
    if ((organized_count > 0)); then
        echo "  PDFs per topic    :"
        while IFS= read -r -d '' topic; do
            # Pipe: find lists the PDFs, wc -l counts the lines.
            count="$(find "$topic" -type f -iname '*.pdf' | wc -l)"
            printf '      %-24s %s\n' "$(basename "$topic")" "$count"
        done < <(find "$ORGANIZED_DIR" -mindepth 1 -maxdepth 1 -type d -print0 | sort -z)
    fi
    if ((inbox_count + organized_count == 0)); then
        echo "  Nothing to show: put PDF files into papers/inbox/ first."
    fi
    # Remember the totals for the activity log.
    LOG_SUMMARY="inbox=$inbox_count organized=$organized_count total=$((inbox_count + organized_count)) size=$(human_size "$total_bytes")"
    return 0
}

main() {
    local report
    LOG_SUMMARY=""
    ensure_dirs
    echo "${BOLD}${CYAN}== PDF FILE SCANNER ==${RESET}"
    report="$(unique_path "$REPORT_DIR" "scan_report_$(stamp)" txt)"

    # Output redirection: the report text goes into the file, then we show it.
    if ! build_report > "$report"; then
        err "Scan failed."
        log_activity "SCAN" "Scan FAILED"
        return 1
    fi
    cat -- "$report"
    echo
    ok "Report saved to $(rel_path "$report")"
    log_activity "SCAN" "Scanned PDFs: $LOG_SUMMARY"
    return 0
}

main "$@"
