# Viva Questions and Short Answers

1. **What is PaperFlow?** A Bash menu application that organizes, scans, de-duplicates and backs up research PDFs, monitors the system and logs activity.
2. **Why Bash only?** The lab focuses on the Linux shell; Bash calls real OS utilities directly, which makes OS concepts visible.
3. **What does `#!/usr/bin/env bash` do?** It tells the kernel which interpreter runs the script, found through `PATH`, so it is more portable than a fixed path.
4. **What does `set -Eeuo pipefail` mean?** `-e` stop on error, `-u` unset variables are errors, `pipefail` a pipe fails if any stage fails, `-E` ERR trap also works in functions.
5. **How do you handle file names with spaces?** Every variable is quoted, and file lists use NUL separators (`find -print0`, `sort -z`, `xargs -0`, `mapfile -d ''`).
6. **How do you avoid overwriting files?** `mv -n` plus a check; on a name clash a suffix `_1`, `_2` is added. Backups use `unique_path`.
7. **How are duplicates detected?** By comparing SHA-256 hashes of the file contents; the file name is irrelevant. Equal hash means identical content.
8. **Why SHA-256 and not file size or name?** Names and sizes can match for different files; a cryptographic hash makes accidental collisions practically impossible.
9. **Why are duplicates not deleted automatically?** Deleting is irreversible and the user must decide which copy to keep; PaperFlow only reports.
10. **What is a process?** A running instance of a program with its own PID, memory and resources.
11. **Where does PaperFlow create child processes?** `main.sh` runs each feature as `bash scripts/x.sh`; pipelines also create processes for every command.
12. **What are `$$`, `$?`, `$!` and `$PPID`?** Current PID, last exit status, PID of the last background job, and parent PID.
13. **What is a background process?** One started with `&`; the shell continues without waiting. `wait` later collects its status. Used for `zip` and CPU sampling.
14. **What does `kill -0 PID` do?** It sends no signal; it only checks whether the process exists (used by the spinner).
15. **What is a pipe?** A kernel buffer connecting one process's stdout to another's stdin, e.g. `tail log | nl`.
16. **Difference between `>` and `>>`?** `>` truncates and overwrites the file; `>>` appends. Reports use `>`, the log uses `>>`.
17. **What are file descriptors 0, 1 and 2?** stdin, stdout and stderr. `err()` writes to 2 with `>&2`.
18. **How is CPU usage calculated?** Read `/proc/stat` twice one second apart; usage = (Δtotal − Δidle) / Δtotal × 100.
19. **What is `/proc`?** A virtual file system where the kernel exposes process and system information (`/proc/stat`, `/proc/meminfo`, `/proc/uptime`).
20. **Difference between `free` and `/proc/meminfo`?** `free` formats data read from `/proc/meminfo`; the script falls back to the file when `free` is missing.
21. **How are file permissions used?** `chmod +x` makes scripts runnable; `chmod 750 backups`; `ls -l` shows `rwx` for owner/group/others.
22. **What happens when `zip` is not installed?** `has_cmd zip` fails, an install hint is printed, the event is logged and the script exits with status 1.
23. **How do you handle Ctrl+C?** `trap handle_interrupt INT` logs the event and exits with status 130.
24. **How can the scripts run from any directory?** `PROJECT_ROOT` is computed from `BASH_SOURCE[0]`, not from the current directory.
25. **How was the project tested?** `tests/run_tests.sh` runs 94 automated checks on a temporary copy; manual steps are in `docs/TESTING.md`.
