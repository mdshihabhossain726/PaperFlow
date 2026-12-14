#!/usr/bin/env bash
# =============================================================================
# tests/run_tests.sh - automated test suite for PaperFlow
#
# The tests run on a TEMPORARY COPY of the project, so your real papers,
# logs and backups are never touched.
# Usage: bash tests/run_tests.sh        (exit status 0 = all tests passed)
# =============================================================================
set -uo pipefail
export NO_COLOR=1

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORK="$(mktemp -d)"
trap 'rm -rf -- "$WORK"' EXIT
P="$WORK/PaperFlow"
mkdir -p "$P"
cp -a "$SRC/main.sh" "$SRC/launch.sh" "$SRC/scripts" "$P/"

PASS=0
FAIL=0

check() {   # check "description" command args...
    local desc="$1"
    shift
    if "$@"; then
        printf 'PASS  %s\n' "$desc"
        PASS=$((PASS + 1))
    else
        printf 'FAIL  %s\n' "$desc"
        FAIL=$((FAIL + 1))
    fi
}
contains()    { grep -qF -- "$2" <<<"$1"; }
not_contain() { ! grep -qF -- "$2" <<<"$1"; }
matches()     { grep -Eq -- "$2" <<<"$1"; }
make_pdf()    { printf '%%PDF-1.4\n%% %s\n%%%%EOF\n' "$2" > "$1"; }
reset_papers() { rm -rf -- "$P/papers"; mkdir -p "$P/papers/inbox" "$P/papers/organized"; }
count_pdfs()  { find "$1" -type f -iname '*.pdf' | wc -l; }

echo "PaperFlow test run: $(date '+%Y-%m-%d %H:%M:%S')"
echo "Bash version: ${BASH_VERSION}"
echo "------------------------------------------------------------"

# --- T01: syntax and permissions ----------------------------------------------
for f in "$P/main.sh" "$P/launch.sh" "$P"/scripts/*.sh; do
    check "T01 syntax OK (bash -n): ${f#"$P"/}" bash -n "$f"
done
check "T01 main.sh is executable" test -x "$P/main.sh"
check "T01 launch.sh is executable" test -x "$P/launch.sh"

# --- T02: empty inbox ---------------------------------------------------------
reset_papers
out="$(bash "$P/scripts/organize.sh" AI all 2>&1)"; rc=$?
check "T02 empty inbox: exit status 0" test "$rc" -eq 0
check "T02 empty inbox: friendly message" contains "$out" "The inbox is empty"
out="$(bash "$P/scripts/scan.sh" 2>&1)"; rc=$?
check "T02 scan of empty folders: exit status 0" test "$rc" -eq 0
check "T02 scan of empty folders: 'no PDF files found'" contains "$out" "(no PDF files found)"
check "T02 scan of empty folders: total is 0" matches "$out" 'Total PDFs +: 0'

# --- T03: normal PDFs ---------------------------------------------------------
reset_papers
make_pdf "$P/papers/inbox/a.pdf" "content-1"
make_pdf "$P/papers/inbox/b.pdf" "content-2"
out="$(bash "$P/scripts/organize.sh" "Machine Learning" all 2>&1)"; rc=$?
check "T03 organize all: exit status 0" test "$rc" -eq 0
check "T03 topic folder created (spaces -> underscore)" test -d "$P/papers/organized/Machine_Learning"
check "T03 a.pdf moved" test -f "$P/papers/organized/Machine_Learning/a.pdf"
check "T03 b.pdf moved" test -f "$P/papers/organized/Machine_Learning/b.pdf"
check "T03 inbox is now empty" test "$(count_pdfs "$P/papers/inbox")" -eq 0
check "T03 success message shown" contains "$out" "2 file(s) moved"

# --- T04: filename with spaces ------------------------------------------------
make_pdf "$P/papers/inbox/My Research Paper.pdf" "content-3"
out="$(bash "$P/scripts/organize.sh" "Deep Learning" "My Research Paper.pdf" 2>&1)"; rc=$?
check "T04 filename with spaces: exit status 0" test "$rc" -eq 0
check "T04 filename with spaces: file moved" test -f "$P/papers/organized/Deep_Learning/My Research Paper.pdf"

# --- T05: existing destination file is not overwritten ------------------------
make_pdf "$P/papers/inbox/a.pdf" "NEW-content"
out="$(bash "$P/scripts/organize.sh" "Machine Learning" a.pdf 2>&1)"; rc=$?
check "T05 name clash: exit status 0" test "$rc" -eq 0
check "T05 name clash: original a.pdf untouched" grep -q "content-1" "$P/papers/organized/Machine_Learning/a.pdf"
check "T05 name clash: new file saved as a_1.pdf" grep -q "NEW-content" "$P/papers/organized/Machine_Learning/a_1.pdf"
check "T05 name clash: warning shown" contains "$out" "already exists"

# --- T06: invalid topic / path traversal -------------------------------------
make_pdf "$P/papers/inbox/z.pdf" "content-z"
out="$(bash "$P/scripts/organize.sh" "../evil" z.pdf 2>&1)"; rc=$?
check "T06 topic '../evil' rejected (exit 2)" test "$rc" -eq 2
check "T06 error message shown" contains "$out" "Invalid topic name"
check "T06 file still in inbox" test -f "$P/papers/inbox/z.pdf"
check "T06 nothing created outside organized/" test ! -e "$P/papers/evil"
out="$(bash "$P/scripts/organize.sh" "AI" missing.pdf 2>&1)"; rc=$?
check "T06 missing file reported (exit 1)" test "$rc" -eq 1
check "T06 missing file message" contains "$out" "File not found in the inbox"

# --- T07: interactive organize with invalid input then cancel ------------------
out="$(printf 'NLP\n7\nq\n' | bash "$P/scripts/organize.sh" 2>&1)"; rc=$?
check "T07 interactive: invalid number rejected" contains "$out" "Invalid selection: '7'"
check "T07 interactive: cancel leaves file in inbox" test -f "$P/papers/inbox/z.pdf"

# --- T08: scan with known contents --------------------------------------------
reset_papers
make_pdf "$P/papers/inbox/x.pdf" "x"
mkdir -p "$P/papers/organized/Topic A"
make_pdf "$P/papers/organized/Topic A/y.pdf" "y"
make_pdf "$P/papers/organized/Topic A/with space.pdf" "s"
out="$(bash "$P/scripts/scan.sh" 2>&1)"; rc=$?
check "T08 scan: exit status 0" test "$rc" -eq 0
check "T08 scan: total is 3" matches "$out" 'Total PDFs +: 3'
check "T08 scan: file name with spaces listed" contains "$out" "with space.pdf"
check "T08 scan: report file created" test -n "$(find "$P/reports" -name 'scan_report_*.txt' | head -n 1)"

# --- T09: duplicates ----------------------------------------------------------
reset_papers
make_pdf "$P/papers/inbox/p1.pdf" "same-content"
make_pdf "$P/papers/inbox/p1 copy.pdf" "same-content"
mkdir -p "$P/papers/organized/AI"
make_pdf "$P/papers/organized/AI/p1_final.pdf" "same-content"
make_pdf "$P/papers/inbox/q.pdf" "different-content"
out="$(bash "$P/scripts/duplicate.sh" 2>&1)"; rc=$?
check "T09 duplicates: exit status 0" test "$rc" -eq 0
check "T09 duplicates: one group found" matches "$out" 'Duplicate groups +: 1'
check "T09 duplicates: 2 redundant copies" matches "$out" 'Redundant copies +: 2'
check "T09 duplicates: 'p1 copy.pdf' listed" contains "$out" "p1 copy.pdf"
check "T09 duplicates: file in other folder listed" contains "$out" "AI/p1_final.pdf"
check "T09 duplicates: different file NOT listed" not_contain "$out" "q.pdf"
check "T09 duplicates: nothing deleted (4 PDFs remain)" test "$(count_pdfs "$P/papers")" -eq 4

# --- T10: no duplicates -------------------------------------------------------
reset_papers
make_pdf "$P/papers/inbox/m.pdf" "one"
make_pdf "$P/papers/inbox/n.pdf" "two"
out="$(bash "$P/scripts/duplicate.sh" 2>&1)"; rc=$?
check "T10 no duplicates: message shown" contains "$out" "No duplicate PDF files found"
reset_papers
out="$(bash "$P/scripts/duplicate.sh" 2>&1)"; rc=$?
check "T10 no PDFs at all: exit status 0 and message" contains "$out" "Nothing to compare"

# --- T11: backup --------------------------------------------------------------
reset_papers
make_pdf "$P/papers/inbox/m.pdf" "one"
make_pdf "$P/papers/inbox/n n.pdf" "two"
out="$(bash "$P/scripts/backup.sh" 2>&1)"; rc=$?
check "T11 backup: exit status 0" test "$rc" -eq 0
check "T11 backup: completion message" contains "$out" "Backup completed"
first_zip="$(find "$P/backups" -name 'paperflow_backup_*.zip' | head -n 1)"
check "T11 backup: ZIP file exists in backups/" test -s "$first_zip"
check "T11 backup: archive passes unzip -t" bash -c 'unzip -tq "$1" >/dev/null' _ "$first_zip"
check "T11 backup: archive contains file with spaces" bash -c 'unzip -Z1 "$1" | grep -qF "papers/inbox/n n.pdf"' _ "$first_zip"
sum_before="$(sha256sum "$first_zip" | cut -d' ' -f1)"
out="$(bash "$P/scripts/backup.sh" 2>&1)"; rc=$?
check "T11 second backup: exit status 0" test "$rc" -eq 0
check "T11 second backup: two ZIP files now exist (no overwrite)" test "$(find "$P/backups" -name '*.zip' | wc -l)" -eq 2
check "T11 second backup: first archive unchanged" test "$(sha256sum "$first_zip" | cut -d' ' -f1)" = "$sum_before"
out="$(PAPERFLOW_SIMULATE_MISSING="zip" bash "$P/scripts/backup.sh" 2>&1)"; rc=$?
check "T11 missing zip utility: exit status 1" test "$rc" -eq 1
check "T11 missing zip utility: helpful message" contains "$out" "'zip' utility is not installed"

# --- T12: monitor -------------------------------------------------------------
out="$(bash "$P/scripts/monitor.sh" 2>&1)"; rc=$?
check "T12 monitor: exit status 0" test "$rc" -eq 0
check "T12 monitor: shows system info, CPU, memory, processes" bash -c 'echo "$1" | grep -q "SYSTEM INFORMATION" && echo "$1" | grep -q "== CPU ==" && echo "$1" | grep -q "== MEMORY ==" && echo "$1" | grep -q "RUNNING PROCESSES"' _ "$out"
out="$(PAPERFLOW_SIMULATE_MISSING="free uptime ps df" bash "$P/scripts/monitor.sh" 2>&1)"; rc=$?
check "T12 missing utilities: still exit status 0" test "$rc" -eq 0
check "T12 missing 'free' handled" contains "$out" "'free' is not available"
check "T12 missing 'uptime' handled" contains "$out" "'uptime' is not available"
check "T12 missing 'ps' handled" contains "$out" "'ps' is not available"

# --- T13: main menu -----------------------------------------------------------
out="$(printf 'abc\n9\n\n8\ny\n' | bash "$P/main.sh" 2>&1)"; rc=$?
check "T13 invalid menu input: exit status 0 (clean exit)" test "$rc" -eq 0
check "T13 invalid text rejected" contains "$out" "Invalid option 'abc'"
check "T13 invalid number rejected" contains "$out" "Invalid option '9'"
check "T13 empty input rejected" contains "$out" "No option entered"
check "T13 menu title displayed" contains "$out" "Research Paper Workflow System"
out="$(printf '8\nmaybe\nn\n8\ny\n' | bash "$P/main.sh" 2>&1)"; rc=$?
check "T13 exit confirmation: invalid answer rejected" contains "$out" "Please answer 'y' or 'n'"
check "T13 exit confirmation: 'n' returns to menu, 'y' exits" contains "$out" "Goodbye"

# --- T14: menu drives the features --------------------------------------------
reset_papers
make_pdf "$P/papers/inbox/Paper One.pdf" "menu-test"
out="$(printf '1\nNLP\n1\n\n8\ny\n' | bash "$P/main.sh" 2>&1)"; rc=$?
check "T14 menu option 1 organizes a file with spaces" test -f "$P/papers/organized/NLP/Paper One.pdf"
out="$(printf '2\n\n3\n\n6\n5\n\n7\n\n8\ny\n' | bash "$P/main.sh" 2>&1)"; rc=$?
check "T14 menu option 2 runs the scanner" contains "$out" "PDF FILE SCANNER"
check "T14 menu option 3 runs duplicate detector" contains "$out" "DUPLICATE PAPER DETECTOR"
check "T14 menu option 6 shows the activity log" contains "$out" "ACTIVITY LOG"
check "T14 menu option 7 shows project information" contains "$out" "PROJECT INFORMATION"
out="$(printf '4\n\n8\ny\n' | bash "$P/main.sh" 2>&1)"
check "T14 menu option 4 runs the backup" contains "$out" "Backup completed"
out="$(printf '5\n\n8\ny\n' | bash "$P/main.sh" 2>&1)"
check "T14 menu option 5 runs the monitor" contains "$out" "SYSTEM RESOURCE MONITOR"

# --- T15: activity log --------------------------------------------------------
log="$P/logs/activity.log"
check "T15 log file exists" test -s "$log"
for action in ORGANIZE SCAN DUPLICATE BACKUP MONITOR SYSTEM; do
    check "T15 log contains $action entries" grep -q "| $action " "$log"
done
check "T15 log lines start with a timestamp" bash -c '! grep -vqE "^[0-9]{4}-[0-9]{2}-[0-9]{2} [0-9]{2}:[0-9]{2}:[0-9]{2} \| " "$1"' _ "$log"
out="$(printf '6\n3\n\n8\ny\n' | bash "$P/main.sh" 2>&1)"
check "T15 'view recent logs' shows exactly the requested 3 lines" test "$(grep -cE '^ *[0-9]+  [0-9]{4}-' <<<"$out")" -eq 3
out="$(printf '6\nabc\n\n8\ny\n' | bash "$P/main.sh" 2>&1)"
check "T15 'view logs' rejects invalid number" contains "$out" "Invalid number 'abc'"

# --- T16: works from any current directory ------------------------------------
out="$(cd / && printf '2\n\n8\ny\n' | bash "$P/main.sh" 2>&1)"; rc=$?
check "T16 main.sh works when started from /" test "$rc" -eq 0
check "T16 scanner found the project folders from /" contains "$out" "Total PDFs"

# --- T17: launcher (the new-window part itself needs a real desktop/WSL, so only the safe modes are tested)
out="$(printf '8\ny\n\n' | bash "$P/launch.sh" --inside 2>&1)"; rc=$?
check "T17 launch.sh --inside runs the menu and exits cleanly" test "$rc" -eq 0
check "T17 launch.sh --inside shows the goodbye message" contains "$out" "Goodbye"
out="$(bash "$P/launch.sh" --help 2>&1)"; rc=$?
check "T17 launch.sh --help shows usage" contains "$out" "dedicated terminal window"
out="$(bash "$P/launch.sh" --bad 2>&1)"; rc=$?
check "T17 launch.sh rejects unknown option (exit 2)" test "$rc" -eq 2

echo "------------------------------------------------------------"
echo "Passed: $PASS   Failed: $FAIL   Total: $((PASS + FAIL))"
if ((FAIL > 0)); then
    exit 1
fi
exit 0
