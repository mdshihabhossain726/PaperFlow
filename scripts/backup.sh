#!/usr/bin/env bash
# =============================================================================
# scripts/backup.sh - Feature 4: Automated Backup System
#
# Creates a timestamped ZIP archive of the papers/ directory in backups/.
# Existing backups are never overwritten. The zip command runs as a
# BACKGROUND process (&) while a small progress indicator is shown.
# Exit status: 0 = backup created, 1 = error.
# =============================================================================
set -Eeuo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=common.sh
source "$SCRIPT_DIR/common.sh"

# spinner PID - animates while the background process PID is still running.
# "kill -0" sends no signal; it only tests whether the process exists.
spinner() {
    local pid="$1" frames='|/-\' i=0
    while kill -0 "$pid" 2>/dev/null; do
        if [[ -t 1 ]]; then
            printf '\r  %s Creating backup...' "${frames:i%4:1}"
        fi
        i=$((i + 1))
        sleep 0.1
    done
    if [[ -t 1 ]]; then
        printf '\r\033[K'
    fi
}

main() {
    local dest file_count pid rc=0 size archive_entries
    ensure_dirs
    echo "${BOLD}${CYAN}== BACKUP SYSTEM ==${RESET}"

    if [[ ! -d "$PAPERS_DIR" ]]; then
        err "The papers directory does not exist: $PAPERS_DIR"
        log_activity "BACKUP" "FAILED - papers directory missing"
        return 1
    fi
    if ! has_cmd zip; then
        err "The 'zip' utility is not installed. Install it with: sudo apt install zip"
        log_activity "BACKUP" "FAILED - zip utility not installed"
        return 1
    fi

    file_count="$(find "$PAPERS_DIR" -type f ! -name '.gitkeep' | wc -l)"
    if ((file_count == 0)); then
        warn "The papers directory contains no files; the backup will be empty."
    fi

    dest="$(unique_path "$BACKUP_DIR" "paperflow_backup_$(stamp)" zip)"
    info "Source     : $(rel_path "$PAPERS_DIR")/  ($file_count file(s))"
    info "Destination: $(rel_path "$dest")"

    # Run zip in a subshell in the BACKGROUND. "cd" makes the archive contain
    # relative paths (papers/...) instead of absolute ones.
    ( cd "$PROJECT_ROOT" && zip -r -q "$dest" papers ) &
    pid=$!
    spinner "$pid"
    # "wait PID" returns the exit status of the background process.
    wait "$pid" || rc=$?

    if ((rc != 0)) || [[ ! -s "$dest" ]]; then
        rm -f -- "$dest"
        err "Backup failed (zip exit status $rc). No archive was kept."
        log_activity "BACKUP" "FAILED - zip exit status $rc"
        return 1
    fi

    # Optional integrity test with unzip.
    if has_cmd unzip; then
        if unzip -tq "$dest" >/dev/null 2>&1; then
            ok "Archive integrity test passed (unzip -t)."
        else
            rm -f -- "$dest"
            err "Archive integrity test FAILED. The damaged backup was removed."
            log_activity "BACKUP" "FAILED - integrity test"
            return 1
        fi
        archive_entries="$(unzip -Z1 "$dest" | grep -vcE '/$|\.gitkeep$' || true)"
    else
        warn "'unzip' not available - integrity test skipped."
        archive_entries="$file_count"
    fi

    size="$(human_size "$(stat -c %s -- "$dest")")"
    ok "Backup completed: $(basename "$dest") ($size, $archive_entries file(s) archived)"
    log_activity "BACKUP" "Created $(rel_path "$dest") ($size, $archive_entries files)"

    echo
    echo "Most recent backups:"
    ls -1t -- "$BACKUP_DIR" | grep '\.zip$' | sed -n '1,5p' | sed 's/^/  /' || true
    return 0
}

main "$@"
