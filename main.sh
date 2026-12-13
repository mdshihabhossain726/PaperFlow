#!/usr/bin/env bash
# =============================================================================
# main.sh - PaperFlow main menu (entry point)
#
# Shows the menu, validates input and launches the feature scripts in
# scripts/ as separate child processes (bash scripts/xxx.sh).
# Run it with:  ./main.sh     or     bash main.sh
# =============================================================================
set -Eeuo pipefail

MAIN_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/common.sh
source "$MAIN_DIR/scripts/common.sh"

CLEAR_NEXT=1   # 1 = clear the screen before drawing the menu

show_menu() {
    if [[ "$CLEAR_NEXT" -eq 1 && -t 1 ]] && has_cmd clear; then
        clear
    fi
    CLEAR_NEXT=1
    echo "${CYAN}========================================${RESET}"
    echo "${BOLD}${MAGENTA}              PAPERFLOW${RESET}"
    echo "${BOLD}     Research Paper Workflow System${RESET}"
    echo "${CYAN}========================================${RESET}"
    echo
    echo "  ${GREEN}1.${RESET} Organize Research Papers"
    echo "  ${GREEN}2.${RESET} Scan PDF Files"
    echo "  ${GREEN}3.${RESET} Detect Duplicate Papers"
    echo "  ${GREEN}4.${RESET} Create Backup"
    echo "  ${GREEN}5.${RESET} Monitor System Resources"
    echo "  ${GREEN}6.${RESET} View Activity Logs"
    echo "  ${GREEN}7.${RESET} Project Information"
    echo "  ${GREEN}8.${RESET} Exit"
    echo
    echo "${CYAN}========================================${RESET}"
    echo
}

# Waits for Enter so the user can read the output before the menu returns.
pause() {
    read -r -p "Press Enter to return to the main menu... " _ || true
}

# Runs a feature script in a CHILD PROCESS and reports its exit status.
run_feature() {
    local script="$1" rc=0
    bash "$SCRIPTS_DIR/$script" || rc=$?
    if ((rc != 0)); then
        warn "$script finished with exit status $rc"
    fi
    pause
}

# Option 6: show the most recent log lines (pipe: tail | nl).
view_logs() {
    local count total
    ensure_dirs
    echo "${BOLD}${CYAN}== ACTIVITY LOG ==${RESET}  ($(rel_path "$LOG_FILE"))"
    if [[ ! -s "$LOG_FILE" ]]; then
        warn "The activity log is empty."
        return 0
    fi
    total="$(wc -l < "$LOG_FILE")"
    echo "Total log entries: $total"
    read -r -p "How many recent entries to show? [10, or 'a' for all]: " count || count=""
    count="${count//[[:space:]]/}"
    count="${count:-10}"
    echo
    case "$count" in
        a|A|all)
            nl -ba -w3 -s'  ' "$LOG_FILE"
            ;;
        *)
            if [[ "$count" =~ ^[1-9][0-9]*$ ]]; then
                tail -n "$count" "$LOG_FILE" | nl -ba -w3 -s'  '
            else
                err "Invalid number '$count'. Please enter a positive whole number or 'a'."
                return 0
            fi
            ;;
    esac
    log_activity "LOGVIEW" "Viewed activity log (requested: $count)"
}

# Option 7: project information, including real file permissions.
show_project_info() {
    echo "${BOLD}${CYAN}== PROJECT INFORMATION ==${RESET}"
    cat <<INFO

  Project  : $APP_NAME - Research Paper Workflow Automation System
  Version  : $APP_VERSION
  Course   : CSE 210 - Operating Systems Lab
  Language : Bash shell scripting (Ubuntu Linux on WSL 2)
  Folder   : $PROJECT_ROOT

  Group members:
    Team Leader : Md. Shihab Hossain - 20255103266
    Member 2    : Srabone Jahan Joita - 20255103244
    Member 3    : Md. Solaiman Badsha - 20255103245
    Member 4    : Md. Soriful Islam Samir - 20234103158
    Course teacher: Sumit Alam Khan, Lecturer, Dept. of CSE

  Features and the OS concept each one demonstrates:
    1 Organize  -> file system management, mv/mkdir, safe quoting
    2 Scan      -> find, pipes, I/O redirection (report files)
    3 Duplicate -> sha256sum hashing, pipes (find|xargs|sort)
    4 Backup    -> zip archives, background process (&, wait)
    5 Monitor   -> process, CPU and memory monitoring (ps, /proc)
    6 Logs      -> logging, append redirection (>>), tail | nl
    All         -> file permissions, exit statuses, child processes

  File permissions of the project scripts (ls -l):
INFO
    (cd "$PROJECT_ROOT" && ls -l main.sh scripts/*.sh) | sed 's/^/    /'
    echo
    echo "  Current shell process ID (PID): $$   Parent PID: $PPID"
    log_activity "INFO" "Viewed project information"
}

confirm_exit() {
    local answer
    while true; do
        read -r -p "Are you sure you want to exit? (y/n): " answer || return 0
        case "${answer//[[:space:]]/}" in
            y|Y|yes|YES|Yes) return 0 ;;
            n|N|no|NO|No)    return 1 ;;
            *) err "Please answer 'y' or 'n'." ;;
        esac
    done
}

handle_interrupt() {
    echo
    log_activity "SYSTEM" "PaperFlow interrupted by user (Ctrl+C)"
    warn "Interrupted. Goodbye!"
    exit 130
}

main() {
    local choice
    ensure_dirs
    trap handle_interrupt INT
    log_activity "SYSTEM" "PaperFlow started (PID $$)"

    while true; do
        show_menu
        if ! read -r -p "Select an option: " choice; then
            echo
            log_activity "SYSTEM" "PaperFlow closed (end of input)"
            exit 0
        fi
        choice="${choice//[[:space:]]/}"
        case "$choice" in
            1) run_feature organize.sh ;;
            2) run_feature scan.sh ;;
            3) run_feature duplicate.sh ;;
            4) run_feature backup.sh ;;
            5) run_feature monitor.sh ;;
            6) view_logs; pause ;;
            7) show_project_info; pause ;;
            8)
                if confirm_exit; then
                    log_activity "SYSTEM" "PaperFlow exited normally"
                    ok "Thank you for using $APP_NAME. Goodbye!"
                    exit 0
                fi
                ;;
            "")
                err "No option entered. Please type a number from 1 to 8."
                CLEAR_NEXT=0
                ;;
            *)
                err "Invalid option '$choice'. Please type a number from 1 to 8."
                CLEAR_NEXT=0
                ;;
        esac
    done
}

main "$@"
