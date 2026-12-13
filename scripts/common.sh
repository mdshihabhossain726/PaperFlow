#!/usr/bin/env bash
# =============================================================================
# scripts/common.sh - shared helpers for PaperFlow
#
# This file is SOURCED (not executed) by main.sh and by every script in
# scripts/. It keeps paths, colours, logging and small utilities in ONE place
# so no code is duplicated.
#
# Key idea: PROJECT_ROOT is computed from the location of THIS file, so every
# script works no matter which directory the terminal is currently in.
# =============================================================================

# --- Project paths -----------------------------------------------------------
# BASH_SOURCE[0] = path of this file; dirname + cd + pwd gives an absolute path.
PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SCRIPTS_DIR="$PROJECT_ROOT/scripts"
PAPERS_DIR="$PROJECT_ROOT/papers"
INBOX_DIR="$PAPERS_DIR/inbox"
ORGANIZED_DIR="$PAPERS_DIR/organized"
BACKUP_DIR="$PROJECT_ROOT/backups"
LOG_DIR="$PROJECT_ROOT/logs"
LOG_FILE="$LOG_DIR/activity.log"
REPORT_DIR="$PROJECT_ROOT/reports"
APP_NAME="PaperFlow"
APP_VERSION="1.0"

# --- ANSI colours ------------------------------------------------------------
# Colours are only used when output goes to a terminal (-t 1) and the user has
# not set NO_COLOR. This keeps redirected output and log files clean.
if [[ -t 1 && -z "${NO_COLOR:-}" ]]; then
    RED=$'\033[1;31m'; GREEN=$'\033[1;32m'; YELLOW=$'\033[1;33m'
    BLUE=$'\033[1;34m'; MAGENTA=$'\033[1;35m'; CYAN=$'\033[1;36m'
    BOLD=$'\033[1m'; RESET=$'\033[0m'
else
    RED=""; GREEN=""; YELLOW=""; BLUE=""; MAGENTA=""; CYAN=""; BOLD=""; RESET=""
fi

# --- Message helpers (errors go to stderr = file descriptor 2) ----------------
info() { printf '%s[INFO]%s %s\n'    "$CYAN"   "$RESET" "$*"; }
ok()   { printf '%s[ OK ]%s %s\n'    "$GREEN"  "$RESET" "$*"; }
warn() { printf '%s[WARN]%s %s\n'    "$YELLOW" "$RESET" "$*"; }
err()  { printf '%s[ERROR]%s %s\n'   "$RED"    "$RESET" "$*" >&2; }

# Reports unexpected failures (installed as an ERR trap below).
on_error() {
    local rc=$?
    err "Unexpected error (exit code $rc) near line ${1:-?} of $(basename "$0")"
}
trap 'on_error $LINENO' ERR

# --- Directory preparation ---------------------------------------------------
# Creates every directory PaperFlow needs. "mkdir -p" is safe to repeat.
ensure_dirs() {
    if ! mkdir -p -- "$INBOX_DIR" "$ORGANIZED_DIR" "$BACKUP_DIR" "$LOG_DIR" "$REPORT_DIR"; then
        err "Could not create the project directories under $PROJECT_ROOT"
        return 1
    fi
    if ! touch -- "$LOG_FILE"; then
        err "Could not create the log file: $LOG_FILE"
        return 1
    fi
    # File permissions: only the owner may write/enter the backups folder.
    # (Ignored silently on file systems that do not support Unix permissions.)
    chmod 750 "$BACKUP_DIR" 2>/dev/null || true
    return 0
}

# --- Activity logging --------------------------------------------------------
# Usage: log_activity ACTION "message"
# Appends one line:  YYYY-MM-DD HH:MM:SS | ACTION | message
# ">>" is output redirection in append mode.
log_activity() {
    local action="$1" message="$2"
    if ! printf '%s | %-9s | %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$action" "$message" >> "$LOG_FILE"; then
        warn "Could not write to the activity log ($LOG_FILE)"
    fi
    return 0
}

# --- Utilities ---------------------------------------------------------------
# has_cmd NAME: succeeds when a command exists. For testing, the variable
# PAPERFLOW_SIMULATE_MISSING="free uptime" pretends those commands are absent.
has_cmd() {
    local wanted="$1" fake
    for fake in ${PAPERFLOW_SIMULATE_MISSING:-}; do
        if [[ "$fake" == "$wanted" ]]; then
            return 1
        fi
    done
    command -v "$wanted" >/dev/null 2>&1
}

# human_size BYTES -> "1.5 MB"
human_size() {
    awk -v b="$1" 'BEGIN {
        split("B KB MB GB TB", u, " "); i = 1
        while (b >= 1024 && i < 5) { b /= 1024; i++ }
        if (i == 1) printf "%d %s", b, u[i]; else printf "%.1f %s", b, u[i]
    }'
}

# stamp -> 20261129_153045 (used in file names)
stamp() { date '+%Y%m%d_%H%M%S'; }

# rel_path PATH -> path relative to the project root (for tidy output)
rel_path() { printf '%s\n' "${1#"$PROJECT_ROOT"/}"; }

# unique_path DIR BASENAME EXT -> a path that does not exist yet.
# Adds _1, _2, ... so earlier files (backups, reports) are never overwritten.
unique_path() {
    local dir="$1" base="$2" ext="$3" candidate n=1
    candidate="$dir/$base.$ext"
    while [[ -e "$candidate" ]]; do
        candidate="$dir/${base}_$n.$ext"
        n=$((n + 1))
    done
    printf '%s\n' "$candidate"
}

# find_pdfs DIR [extra find options]
# Prints NUL-separated, sorted PDF paths. NUL separators (-print0 / sort -z)
# make file names containing spaces or even newlines completely safe.
find_pdfs() {
    local dir="$1"
    shift
    find "$dir" "$@" -type f -iname '*.pdf' -print0 | sort -z
}
