# PaperFlow Testing Procedure

## How to run the automated tests

```bash
cd ~/PaperFlow
bash tests/run_tests.sh
```
The suite copies `main.sh` and `scripts/` to a temporary folder, runs every test there and deletes the folder.
Your own papers, logs and backups are not touched. The exit status is 0 only if all tests pass.

## Required test cases and where they are covered

| Required test case | Automated test | Expected result |
|---|---|---|
| Empty inbox directory | T02 | `[WARN] The inbox is empty. Copy PDF files into papers/inbox/ and try again.` exit 0; scanner prints `(no PDF files found)` and `Total PDFs : 0` |
| Normal PDF files | T03, T08 | Files appear in `papers/organized/<Topic>/`, inbox becomes empty, `2 file(s) moved` |
| Filenames containing spaces | T04, T08, T11, T14 | `My Research Paper.pdf` is moved, scanned and archived correctly |
| Duplicate PDFs with identical contents | T09 | `Duplicate groups : 1`, all copies listed (also across folders), nothing deleted |
| Different PDFs with different contents | T09, T10 | The different file is not listed; `No duplicate PDF files found.` when all differ |
| Existing destination filenames | T05 | Original untouched, new file saved as `a_1.pdf`, `[WARN] … already exists …` |
| Successful backup creation | T11 | `Backup completed: paperflow_backup_<time>.zip`, valid ZIP, second backup creates a second file and leaves the first unchanged |
| Invalid menu input | T13 | `[ERROR] Invalid option 'abc'. Please type a number from 1 to 8.`; empty input and invalid `y/n` answers are rejected |
| Missing optional system utilities | T11, T12 | Missing `zip` → clear error, exit 1; missing `free`/`uptime`/`ps` → `[WARN] '<tool>' is not available …`, exit 0 |
| Activity log generation | T15 | `logs/activity.log` contains `ORGANIZE`, `SCAN`, `DUPLICATE`, `BACKUP`, `MONITOR`, `SYSTEM` lines with timestamps; option 6 shows exactly the requested number of lines |

Additional tests: T01 syntax check and permissions (including launch.sh), T06 invalid topic names / path traversal and missing files,
T07 interactive invalid selection and cancel, T14 menu options 1–5 and 7, T16 running from another directory, T17 launcher modes (`--inside`, `--help`, unknown option).

## Manual test procedure (for the viva)

1. **Empty inbox:** `./scripts/organize.sh` → warning message, no error.
2. **Normal files:** `bash tests/create_sample_pdfs.sh`, then menu option 1, files `1 2`, topic `Machine Learning` → two `[ OK ] Moved …` lines.
3. **Spaces:** `Machine Learning Basics.pdf` is one of the sample files and moves without problems.
4. **Name clash:** copy a moved file back into `papers/inbox/` and organize it into the same topic → `saving as '..._1.pdf'`.
5. **Duplicates:** menu option 3 → one group containing `Neural_Networks_Survey.pdf` and `Neural_Networks_Survey_copy.pdf`.
6. **Backup:** menu option 4 twice → two ZIP files in `backups/` (`ls backups`), `unzip -l backups/<file>.zip`.
7. **Invalid input:** at the menu type `abc`, `9`, empty line, then `8` and `maybe`.
8. **Missing utilities:** `PAPERFLOW_SIMULATE_MISSING="free uptime ps df" ./scripts/monitor.sh`.
9. **Log:** menu option 6, enter `5`; also `cat logs/activity.log`.

## Expected output of important cases

Duplicate detection (T09 / manual step 5):
```
== DUPLICATE PAPER DETECTOR ==
[INFO] Hashing 5 file(s) with SHA-256 ...

PaperFlow - Duplicate Detection Report
Generated : 2026-11-29 12:45:31
Method    : SHA-256 hash of file content
----------------------------------------------------------------

Group 1 - 3 identical files (SHA-256 79f5babd5a442067...)
    1) papers/organized/Neural_Networks/Neural_Networks_Survey.pdf
    2) papers/organized/Neural_Networks/Neural_Networks_Survey_1.pdf
    3) papers/organized/Neural_Networks/Neural_Networks_Survey_copy.pdf

----------------------------------------------------------------
SUMMARY
  Files compared      : 5
  Duplicate groups    : 1
  Redundant copies    : 2

No files were deleted. Review each group and remove unwanted
copies yourself, for example:  rm -- "papers/inbox/<file>.pdf"

[ OK ] Report saved to reports/duplicates_20261129_124531.txt
```

Backup (manual step 6):
```
== BACKUP SYSTEM ==
[INFO] Source     : papers/  (5 file(s))
[INFO] Destination: backups/paperflow_backup_20261129_124531.zip
[ OK ] Archive integrity test passed (unzip -t).
[ OK ] Backup completed: paperflow_backup_20261129_124531.zip (2.4 KB, 5 file(s) archived)

Most recent backups:
  paperflow_backup_20261129_124531.zip
```

## Recorded result of the automated run

The following is the real output of `bash tests/run_tests.sh` produced while building the project
(Ubuntu 24.04, Bash 5.2.21; **not** on WSL 2). Re-run it on your own machine and keep your own output for the report.

```
PaperFlow test run: 2026-12-12 12:35:19
Bash version: 5.2.21(1)-release
------------------------------------------------------------
PASS  T01 syntax OK (bash -n): main.sh
PASS  T01 syntax OK (bash -n): launch.sh
PASS  T01 syntax OK (bash -n): scripts/backup.sh
PASS  T01 syntax OK (bash -n): scripts/common.sh
PASS  T01 syntax OK (bash -n): scripts/duplicate.sh
PASS  T01 syntax OK (bash -n): scripts/monitor.sh
PASS  T01 syntax OK (bash -n): scripts/organize.sh
PASS  T01 syntax OK (bash -n): scripts/scan.sh
PASS  T01 main.sh is executable
PASS  T01 launch.sh is executable
PASS  T02 empty inbox: exit status 0
PASS  T02 empty inbox: friendly message
PASS  T02 scan of empty folders: exit status 0
PASS  T02 scan of empty folders: 'no PDF files found'
PASS  T02 scan of empty folders: total is 0
PASS  T03 organize all: exit status 0
PASS  T03 topic folder created (spaces -> underscore)
PASS  T03 a.pdf moved
PASS  T03 b.pdf moved
PASS  T03 inbox is now empty
PASS  T03 success message shown
PASS  T04 filename with spaces: exit status 0
PASS  T04 filename with spaces: file moved
PASS  T05 name clash: exit status 0
PASS  T05 name clash: original a.pdf untouched
PASS  T05 name clash: new file saved as a_1.pdf
PASS  T05 name clash: warning shown
PASS  T06 topic '../evil' rejected (exit 2)
PASS  T06 error message shown
PASS  T06 file still in inbox
PASS  T06 nothing created outside organized/
PASS  T06 missing file reported (exit 1)
PASS  T06 missing file message
PASS  T07 interactive: invalid number rejected
PASS  T07 interactive: cancel leaves file in inbox
PASS  T08 scan: exit status 0
PASS  T08 scan: total is 3
PASS  T08 scan: file name with spaces listed
PASS  T08 scan: report file created
PASS  T09 duplicates: exit status 0
PASS  T09 duplicates: one group found
PASS  T09 duplicates: 2 redundant copies
PASS  T09 duplicates: 'p1 copy.pdf' listed
PASS  T09 duplicates: file in other folder listed
PASS  T09 duplicates: different file NOT listed
PASS  T09 duplicates: nothing deleted (4 PDFs remain)
PASS  T10 no duplicates: message shown
PASS  T10 no PDFs at all: exit status 0 and message
PASS  T11 backup: exit status 0
PASS  T11 backup: completion message
PASS  T11 backup: ZIP file exists in backups/
PASS  T11 backup: archive passes unzip -t
PASS  T11 backup: archive contains file with spaces
PASS  T11 second backup: exit status 0
PASS  T11 second backup: two ZIP files now exist (no overwrite)
PASS  T11 second backup: first archive unchanged
PASS  T11 missing zip utility: exit status 1
PASS  T11 missing zip utility: helpful message
PASS  T12 monitor: exit status 0
PASS  T12 monitor: shows system info, CPU, memory, processes
PASS  T12 missing utilities: still exit status 0
PASS  T12 missing 'free' handled
PASS  T12 missing 'uptime' handled
PASS  T12 missing 'ps' handled
PASS  T13 invalid menu input: exit status 0 (clean exit)
PASS  T13 invalid text rejected
PASS  T13 invalid number rejected
PASS  T13 empty input rejected
PASS  T13 menu title displayed
PASS  T13 exit confirmation: invalid answer rejected
PASS  T13 exit confirmation: 'n' returns to menu, 'y' exits
PASS  T14 menu option 1 organizes a file with spaces
PASS  T14 menu option 2 runs the scanner
PASS  T14 menu option 3 runs duplicate detector
PASS  T14 menu option 6 shows the activity log
PASS  T14 menu option 7 shows project information
PASS  T14 menu option 4 runs the backup
PASS  T14 menu option 5 runs the monitor
PASS  T15 log file exists
PASS  T15 log contains ORGANIZE entries
PASS  T15 log contains SCAN entries
PASS  T15 log contains DUPLICATE entries
PASS  T15 log contains BACKUP entries
PASS  T15 log contains MONITOR entries
PASS  T15 log contains SYSTEM entries
PASS  T15 log lines start with a timestamp
PASS  T15 'view recent logs' shows exactly the requested 3 lines
PASS  T15 'view logs' rejects invalid number
PASS  T16 main.sh works when started from /
PASS  T16 scanner found the project folders from /
PASS  T17 launch.sh --inside runs the menu and exits cleanly
PASS  T17 launch.sh --inside shows the goodbye message
PASS  T17 launch.sh --help shows usage
PASS  T17 launch.sh rejects unknown option (exit 2)
------------------------------------------------------------
Passed: 94   Failed: 0   Total: 94
```
