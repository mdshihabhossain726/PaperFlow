#!/usr/bin/env bash
# =============================================================================
# scripts/monitor.sh - Feature 5: System Process and Resource Monitor
#
# Shows system information, uptime, CPU, memory, disk and running processes.
# Every optional utility (free, uptime, ps, df ...) is checked first; when it
# is missing a fallback (usually /proc) is used or the section is skipped.
# The CPU usage sample runs as a BACKGROUND process while other data is shown.
# Exit status: 0 always (missing tools are not fatal).
# =============================================================================
set -Eeuo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=common.sh
source "$SCRIPT_DIR/common.sh"

CPU_TMP=""
cleanup() { [[ -n "$CPU_TMP" ]] && rm -f -- "$CPU_TMP"; return 0; }
trap cleanup EXIT

section() { echo; echo "${BOLD}${CYAN}== $1 ==${RESET}"; }
row()     { printf '  %-18s %s\n' "$1" "$2"; }

# sample_cpu: measures CPU usage by reading /proc/stat twice, one second apart.
# Prints a percentage such as "7.5" (or "N/A").
sample_cpu() {
    local u1 n1 s1 i1 w1 q1 sq1 st1 u2 n2 s2 i2 w2 q2 sq2 st2 t1 t2 idle1 idle2
    if [[ ! -r /proc/stat ]]; then
        echo "N/A"
        return 0
    fi
    read -r _ u1 n1 s1 i1 w1 q1 sq1 st1 _ < /proc/stat
    sleep 1
    read -r _ u2 n2 s2 i2 w2 q2 sq2 st2 _ < /proc/stat
    t1=$((u1 + n1 + s1 + i1 + ${w1:-0} + ${q1:-0} + ${sq1:-0} + ${st1:-0}))
    t2=$((u2 + n2 + s2 + i2 + ${w2:-0} + ${q2:-0} + ${sq2:-0} + ${st2:-0}))
    idle1=$((i1 + ${w1:-0}))
    idle2=$((i2 + ${w2:-0}))
    awk -v dt="$((t2 - t1))" -v di="$((idle2 - idle1))" \
        'BEGIN { if (dt <= 0) print "0.0"; else printf "%.1f", (dt - di) * 100 / dt }'
}

os_name() {
    local name=""
    if [[ -r /etc/os-release ]]; then
        name="$(grep -m1 '^PRETTY_NAME=' /etc/os-release | cut -d= -f2- | tr -d '"' || true)"
    fi
    printf '%s\n' "${name:-unknown}"
}

show_system_info() {
    local wsl="no"
    section "SYSTEM INFORMATION"
    if grep -qi microsoft /proc/version 2>/dev/null; then
        wsl="yes (running under WSL)"
    fi
    row "Hostname:"     "$(uname -n)"
    row "Operating sys.:" "$(os_name)"
    row "Kernel:"       "$(uname -sr)"
    row "Architecture:" "$(uname -m)"
    row "Current user:" "${USER:-$(id -un)}"
    row "Shell:"        "${SHELL:-unknown}"
    row "WSL:"          "$wsl"
    row "Date and time:" "$(date '+%Y-%m-%d %H:%M:%S %Z')"
}

show_uptime() {
    local secs
    section "SYSTEM UPTIME"
    if has_cmd uptime; then
        row "Up for:"       "$(uptime -p 2>/dev/null || uptime)"
        row "Booted at:"    "$(uptime -s 2>/dev/null || echo 'n/a')"
        row "Load average:" "$(uptime | sed 's/.*load average[s]*: //')"
    else
        warn "'uptime' is not available - reading /proc/uptime instead."
        if [[ -r /proc/uptime ]]; then
            secs="$(cut -d. -f1 /proc/uptime)"
            row "Up for:" "$((secs / 3600)) hour(s), $((secs % 3600 / 60)) minute(s)"
        else
            warn "Uptime information is not available on this system."
        fi
    fi
}

show_cpu() {
    local model cores usage
    section "CPU"
    model="$(grep -m1 'model name' /proc/cpuinfo 2>/dev/null | cut -d: -f2 | sed 's/^ *//' || true)"
    if has_cmd nproc; then
        cores="$(nproc)"
    else
        cores="$(grep -c '^processor' /proc/cpuinfo 2>/dev/null || echo unknown)"
    fi
    row "Model:" "${model:-unknown}"
    row "Logical cores:" "$cores"
    # Wait for the background sampling process started in main().
    wait "$CPU_PID" || true
    usage="$(cat -- "$CPU_TMP")"
    CPU_USAGE="${usage:-N/A}"
    row "CPU usage (1 s):" "${CPU_USAGE}%"
}

show_memory() {
    section "MEMORY"
    if has_cmd free; then
        free -h | sed 's/^/  /'
    else
        warn "'free' is not available - using /proc/meminfo instead."
    fi
    if [[ -r /proc/meminfo ]]; then
        MEM_USAGE="$(awk '/^MemTotal:/ {t=$2} /^MemAvailable:/ {a=$2}
            END { if (t > 0) printf "%.1f", (t - a) * 100 / t; else print "N/A" }' /proc/meminfo)"
        if ! has_cmd free; then
            awk '/^(MemTotal|MemAvailable|SwapTotal|SwapFree):/ {printf "  %-16s %8.1f MB\n", $1, $2/1024}' /proc/meminfo
        fi
        echo
        row "Memory in use:" "${MEM_USAGE}%"
    else
        warn "Memory information is not available on this system."
    fi
}

show_disk() {
    section "DISK USAGE (project drive)"
    if has_cmd df; then
        df -h "$PROJECT_ROOT" | sed 's/^/  /'
    else
        warn "'df' is not available - disk usage skipped."
    fi
}

show_processes() {
    section "RUNNING PROCESSES"
    if ! has_cmd ps; then
        warn "'ps' is not available - process list skipped."
        return 0
    fi
    row "Total processes:" "$(ps -e --no-headers | wc -l)"
    row "This script:" "PID $$ (parent PID $PPID)"
    echo
    echo "  Top 10 processes by CPU usage:"
    ps -eo pid,ppid,user:12,pcpu,pmem,stat,comm --sort=-pcpu | sed -n '1,11p' | sed 's/^/    /'
    echo
    echo "  Top 5 processes by memory usage:"
    ps -eo pid,ppid,user:12,pcpu,pmem,stat,comm --sort=-pmem | sed -n '1,6p' | sed 's/^/    /'
}

main() {
    CPU_USAGE="N/A"
    MEM_USAGE="N/A"
    ensure_dirs
    CPU_TMP="$(mktemp)"
    echo "${BOLD}${CYAN}== SYSTEM RESOURCE MONITOR ==${RESET}"

    # Start the 1-second CPU sample in the BACKGROUND (&), keep working,
    # and collect its result later with "wait".
    sample_cpu > "$CPU_TMP" &
    CPU_PID=$!

    show_system_info
    show_uptime
    show_cpu
    show_memory
    show_disk
    show_processes

    echo
    ok "Resource report complete."
    log_activity "MONITOR" "Resource report shown (cpu=${CPU_USAGE}% mem=${MEM_USAGE}%)"
    return 0
}

main "$@"
