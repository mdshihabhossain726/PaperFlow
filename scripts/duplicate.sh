#!/usr/bin/env bash
# =============================================================================
# scripts/duplicate.sh - Feature 3: Duplicate File Detector
#
# Finds PDFs with IDENTICAL CONTENT by comparing SHA-256 hashes (file names
# are ignored). Files are NEVER deleted - the user reviews the result.
# Exit status: 0 on success, 1 if hashing is impossible.
# =============================================================================
set -Eeuo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=common.sh
source "$SCRIPT_DIR/common.sh"

TMP_HASHES=""
cleanup() { [[ -n "$TMP_HASHES" ]] && rm -f -- "$TMP_HASHES"; return 0; }
trap cleanup EXIT

# compute_hashes: reads NUL-separated file names on stdin, prints "hash  path".
compute_hashes() {
    if has_cmd sha256sum; then
        xargs -0 -r sha256sum --
    elif has_cmd shasum; then
        xargs -0 -r shasum -a 256 --
    else
        err "No hashing utility found (install coreutils: sha256sum)."
        return 127
    fi
}

# print_groups FILE - reads the sorted "hash  path" list and prints each group
# of two or more files that share a hash.
print_groups() {
    awk -v root="$PROJECT_ROOT" '
        function flush(   i) {
            if (n > 1) {
                g++
                printf "Group %d - %d identical files (SHA-256 %s...)\n", g, n, substr(h, 1, 16)
                for (i = 1; i <= n; i++) printf "    %d) %s\n", i, p[i]
                printf "\n"
            }
            n = 0
        }
        {
            cur  = substr($0, 1, 64)
            path = substr($0, 67)
            if (index(path, root "/") == 1) path = substr(path, length(root) + 2)
            if (n > 0 && cur != h) flush()
            h = cur; n++; p[n] = path
        }
        END { flush() }
    ' "$1"
}

build_report() {
    local total groups unique extra
    total="$(wc -l < "$TMP_HASHES")"
    # Pipes: cut the 64-character hash, sort, then count groups / unique values.
    groups="$(cut -c1-64 "$TMP_HASHES" | sort | uniq -d | wc -l)"
    unique="$(cut -c1-64 "$TMP_HASHES" | sort -u | wc -l)"
    extra=$((total - unique))

    echo "PaperFlow - Duplicate Detection Report"
    echo "Generated : $(date '+%Y-%m-%d %H:%M:%S')"
    echo "Method    : SHA-256 hash of file content"
    echo "----------------------------------------------------------------"
    echo
    if ((groups == 0)); then
        echo "No duplicate PDF files found. All $total file(s) have unique content."
    else
        print_groups "$TMP_HASHES"
    fi
    echo "----------------------------------------------------------------"
    echo "SUMMARY"
    echo "  Files compared      : $total"
    echo "  Duplicate groups    : $groups"
    echo "  Redundant copies    : $extra"
    if ((groups > 0)); then
        echo
        echo "No files were deleted. Review each group and remove unwanted"
        echo "copies yourself, for example:  rm -- \"papers/inbox/<file>.pdf\""
    fi
    LOG_SUMMARY="compared=$total groups=$groups redundant=$extra"
    return 0
}

main() {
    local report
    local -a files=()
    LOG_SUMMARY=""
    ensure_dirs
    echo "${BOLD}${CYAN}== DUPLICATE PAPER DETECTOR ==${RESET}"

    mapfile -d '' -t files < <(find_pdfs "$INBOX_DIR"; find_pdfs "$ORGANIZED_DIR")
    if ((${#files[@]} == 0)); then
        warn "No PDF files found. Nothing to compare."
        log_activity "DUPLICATE" "No PDF files to compare"
        return 0
    fi
    if ((${#files[@]} == 1)); then
        info "Only one PDF file exists - at least two are needed to find duplicates."
        log_activity "DUPLICATE" "Only 1 PDF file - no comparison possible"
        return 0
    fi

    TMP_HASHES="$(mktemp)"
    info "Hashing ${#files[@]} file(s) with SHA-256 ..."
    # Pipeline: printf -> xargs/sha256sum -> sort (by hash) -> temporary file.
    if ! printf '%s\0' "${files[@]}" | compute_hashes | sort > "$TMP_HASHES"; then
        err "Could not calculate file hashes."
        log_activity "DUPLICATE" "Hashing FAILED"
        return 1
    fi

    report="$(unique_path "$REPORT_DIR" "duplicates_$(stamp)" txt)"
    build_report > "$report"
    echo
    cat -- "$report"
    echo
    ok "Report saved to $(rel_path "$report")"
    log_activity "DUPLICATE" "Duplicate check: $LOG_SUMMARY"
    return 0
}

main "$@"
