#!/usr/bin/env bash
# =============================================================================
# scripts/organize.sh - Feature 1: Paper Folder Organizer
#
# Moves PDF files from papers/inbox into papers/organized/<Topic>/.
#
# Usage:
#   organize.sh                          interactive mode (used by the menu)
#   organize.sh <topic> all              move every inbox PDF into <topic>
#   organize.sh <topic> <file> [file...] move the named inbox PDFs into <topic>
#
# Exit status: 0 = success, 1 = at least one move failed, 2 = bad usage.
# =============================================================================
set -Eeuo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=common.sh
source "$SCRIPT_DIR/common.sh"

INBOX_FILES=()      # PDFs currently in the inbox
SELECTED_FILES=()   # PDFs the user chose to move
SELECTED_TOPIC=""   # sanitized topic (folder name)
moved=0
failed=0

usage() {
    cat <<'EOF'
Usage:
  organize.sh                           Interactive mode
  organize.sh <topic> all               Move every PDF from the inbox into <topic>
  organize.sh <topic> <file> [file...]  Move the named inbox PDFs into <topic>
EOF
}

# sanitize_topic TEXT -> prints a safe folder name, or fails.
# Allowed: letters, digits, spaces, '_' and '-' (max 50 chars). Spaces become '_'.
# This blocks names such as "../etc" or "a/b" (path traversal).
sanitize_topic() {
    local topic re='^[A-Za-z0-9][A-Za-z0-9 _-]*$'
    topic="$(printf '%s' "$1" | sed -E 's/^[[:space:]]+|[[:space:]]+$//g')"
    [[ -n "$topic" && ${#topic} -le 50 && "$topic" =~ $re ]] || return 1
    printf '%s\n' "${topic// /_}"
}

# Interactive: let the user pick an existing topic (by number) or type a new one.
choose_topic() {
    local -a topics=()
    local raw clean i
    mapfile -t topics < <(find "$ORGANIZED_DIR" -mindepth 1 -maxdepth 1 -type d -printf '%f\n' | sort)
    echo
    echo "${BOLD}Existing topics:${RESET}"
    if ((${#topics[@]} == 0)); then
        echo "  (none yet - a new topic folder will be created)"
    else
        for i in "${!topics[@]}"; do
            printf '  %d) %s\n' "$((i + 1))" "${topics[i]}"
        done
    fi
    while true; do
        read -r -p "Enter a topic name (or a number from the list, q to cancel): " raw || return 1
        raw="$(printf '%s' "$raw" | sed -E 's/^[[:space:]]+|[[:space:]]+$//g')"
        if [[ "$raw" == "q" || "$raw" == "Q" ]]; then
            return 1
        fi
        if [[ "$raw" =~ ^[0-9]+$ ]] && ((10#$raw >= 1 && 10#$raw <= ${#topics[@]})); then
            SELECTED_TOPIC="${topics[10#$raw - 1]}"
            return 0
        fi
        if clean="$(sanitize_topic "$raw")"; then
            SELECTED_TOPIC="$clean"
            return 0
        fi
        err "Invalid topic. Use letters, numbers, spaces, '_' or '-' (max 50 characters)."
    done
}

# Interactive: list inbox PDFs and let the user choose which to move.
select_files() {
    local -a picks=()
    local -A seen=()
    local i p valid
    echo
    echo "${BOLD}PDF files in the inbox:${RESET}"
    for i in "${!INBOX_FILES[@]}"; do
        printf '  %d) %s (%s)\n' "$((i + 1))" "$(basename "${INBOX_FILES[i]}")" \
            "$(human_size "$(stat -c %s -- "${INBOX_FILES[i]}")")"
    done
    while true; do
        read -r -p "Enter file numbers separated by spaces, 'a' for all, 'q' to cancel: " -a picks || return 1
        if ((${#picks[@]} == 0)); then
            err "Nothing entered."
            continue
        fi
        case "${picks[0]}" in
            a|A|all) SELECTED_FILES=("${INBOX_FILES[@]}"); return 0 ;;
            q|Q)     return 1 ;;
        esac
        valid=1
        SELECTED_FILES=()
        seen=()
        for p in "${picks[@]}"; do
            if [[ "$p" =~ ^[0-9]+$ ]] && ((10#$p >= 1 && 10#$p <= ${#INBOX_FILES[@]})); then
                if [[ -z "${seen[$((10#$p))]:-}" ]]; then
                    seen[$((10#$p))]=1
                    SELECTED_FILES+=("${INBOX_FILES[10#$p - 1]}")
                fi
            else
                err "Invalid selection: '$p'"
                valid=0
                break
            fi
        done
        if ((valid == 1)); then
            return 0
        fi
    done
}

# Command-line mode: build SELECTED_FILES from the arguments after the topic.
cli_select_files() {
    local name
    SELECTED_FILES=()
    if [[ "$1" == "all" && $# -eq 1 ]]; then
        SELECTED_FILES=("${INBOX_FILES[@]}")
        return 0
    fi
    for name in "$@"; do
        if [[ "$name" == */* || ! -f "$INBOX_DIR/$name" ]]; then
            err "File not found in the inbox: $name"
            failed=$((failed + 1))
            continue
        fi
        SELECTED_FILES+=("$INBOX_DIR/$name")
    done
    ((${#SELECTED_FILES[@]} > 0))
}

# move_paper SOURCE TOPIC_DIR - moves one file without ever overwriting.
move_paper() {
    local src="$1" topic_dir="$2" base name ext dest n=1
    base="$(basename "$src")"
    dest="$topic_dir/$base"
    if [[ -e "$dest" ]]; then
        # Name clash: keep BOTH files by adding a numeric suffix.
        name="${base%.*}"
        ext="${base##*.}"
        while [[ -e "$topic_dir/${name}_$n.$ext" ]]; do
            n=$((n + 1))
        done
        dest="$topic_dir/${name}_$n.$ext"
        warn "'$base' already exists in this topic - saving as '$(basename "$dest")'"
    fi
    # mv -n = never overwrite; -- ends option parsing (safe for odd file names).
    if mv -n -- "$src" "$dest" && [[ -f "$dest" && ! -e "$src" ]]; then
        ok "Moved '$base' -> $(rel_path "$dest")"
        log_activity "ORGANIZE" "Moved '$base' -> $(rel_path "$dest")"
        moved=$((moved + 1))
    else
        err "Could not move '$base'"
        log_activity "ORGANIZE" "FAILED to move '$base' to topic '$SELECTED_TOPIC'"
        failed=$((failed + 1))
    fi
}

main() {
    local topic_dir f
    ensure_dirs

    echo "${BOLD}${CYAN}== ORGANIZE RESEARCH PAPERS ==${RESET}"

    # 1) Validate command-line arguments (if any).
    if (($# >= 1)); then
        case "$1" in
            -h|--help) usage; return 0 ;;
        esac
        if (($# == 1)); then
            err "Missing file selection."
            usage >&2
            return 2
        fi
        if ! SELECTED_TOPIC="$(sanitize_topic "$1")"; then
            err "Invalid topic name: '$1' (use letters, numbers, spaces, '_' or '-')."
            return 2
        fi
    fi

    # 2) Find PDFs in the inbox (top level only; NUL-safe for spaces).
    mapfile -d '' -t INBOX_FILES < <(find_pdfs "$INBOX_DIR" -maxdepth 1)
    if ((${#INBOX_FILES[@]} == 0)); then
        warn "The inbox is empty. Copy PDF files into papers/inbox/ and try again."
        log_activity "ORGANIZE" "Inbox empty - nothing to organize"
        return 0
    fi

    # 3) Decide topic and files (interactive or from arguments).
    if (($# == 0)); then
        if ! choose_topic; then warn "Cancelled - no files were moved."; return 0; fi
        if ! select_files; then warn "Cancelled - no files were moved."; return 0; fi
    else
        shift
        if ! cli_select_files "$@"; then
            err "No valid files to move."
            return 1
        fi
    fi

    # 4) Create the topic folder (if needed) and move the files.
    topic_dir="$ORGANIZED_DIR/$SELECTED_TOPIC"
    mkdir -p -- "$topic_dir"
    echo
    for f in "${SELECTED_FILES[@]}"; do
        move_paper "$f" "$topic_dir"
    done

    echo
    info "Summary: $moved file(s) moved to $(rel_path "$topic_dir"), $failed failed."
    if ((failed > 0)); then
        return 1
    fi
    return 0
}

main "$@"
