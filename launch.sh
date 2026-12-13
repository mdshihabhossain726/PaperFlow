#!/usr/bin/env bash
# =============================================================================
# launch.sh - opens PaperFlow in its OWN dedicated terminal window.
#
# Usage:  ./launch.sh          open a new terminal window running main.sh
#         ./launch.sh --inside run PaperFlow in the current terminal, then wait
#                              for Enter (used internally by the new window)
#
# Supported: WSL 2 (Windows Terminal or a normal console window),
#            GNOME Terminal and xterm on a Linux desktop.
# The new window is still a plain terminal - the program itself stays a
# command-line Bash application.
# =============================================================================
set -u

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SELF="$DIR/launch.sh"

# Runs inside the new window: start the menu, then keep the window open.
run_inside() {
    "$DIR/main.sh" || true
    echo
    read -r -p "Press Enter to close this window... " _ || true
}

# Opens the new window (nothing is installed or changed on the system).
open_window() {
    local distro="${WSL_DISTRO_NAME:-Ubuntu}"

    if grep -qi microsoft /proc/version 2>/dev/null; then
        # WSL: start the Windows side tools from a Windows path to avoid
        # "UNC paths are not supported" warnings.
        cd /mnt/c 2>/dev/null || true
        if command -v wt.exe >/dev/null 2>&1; then
            wt.exe -w new new-tab --title PaperFlow \
                wsl.exe -d "$distro" --cd "$DIR" bash ./launch.sh --inside
        elif command -v cmd.exe >/dev/null 2>&1; then
            cmd.exe /c start "PaperFlow" \
                wsl.exe -d "$distro" --cd "$DIR" bash ./launch.sh --inside
        else
            return 1
        fi
    elif [[ -n "${DISPLAY:-}${WAYLAND_DISPLAY:-}" ]] && command -v gnome-terminal >/dev/null 2>&1; then
        gnome-terminal --title=PaperFlow -- bash "$SELF" --inside
    elif [[ -n "${DISPLAY:-}" ]] && command -v xterm >/dev/null 2>&1; then
        xterm -T PaperFlow -e bash "$SELF" --inside &
    else
        return 1
    fi
}

case "${1:-}" in
    --inside)
        run_inside
        ;;
    -h|--help)
        sed -n '3,12p' "$SELF" | sed 's/^# \{0,1\}//'
        ;;
    "")
        if open_window; then
            echo "PaperFlow opened in a new terminal window."
        else
            echo "No supported terminal launcher found. Starting PaperFlow in this terminal instead..."
            run_inside
        fi
        ;;
    *)
        echo "Unknown option: $1 (use --help)" >&2
        exit 2
        ;;
esac
