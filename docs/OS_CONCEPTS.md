# Operating Systems Concepts in PaperFlow

Each section explains the concept, then shows exactly where PaperFlow demonstrates it.

## 1. Linux file system management
Linux stores everything in one directory tree. Programs create, find, move and inspect files through system
calls that commands such as `mkdir`, `mv`, `find` and `stat` wrap.
- `organize.sh`: `mkdir -p` creates `papers/organized/<Topic>/`; `mv -n -- src dest` moves a file without overwriting.
- `scan.sh`: `find … -iname '*.pdf'` walks the tree; `stat -c %s` reads the size stored in the file's inode.
- `common.sh`: `ensure_dirs` builds the whole project tree on first use.

## 2. Directory and file operations
- Paths are built from `PROJECT_ROOT` (computed from `BASH_SOURCE[0]`), so scripts work from any current directory.
- File names with spaces are protected by quoting (`"$file"`) and by NUL-separated lists (`find -print0`, `sort -z`, `mapfile -d ''`, `xargs -0`).
- `--` after a command stops option parsing, so a file named `-x.pdf` cannot be mistaken for an option.

## 3. Bash shell scripting
Every script starts with `#!/usr/bin/env bash` and `set -Eeuo pipefail`:
`-e` exit on error, `-u` error on unset variables, `-o pipefail` fail when any command in a pipe fails, `-E` make the `ERR` trap work inside functions.
Functions, `case`, `while`/`for` loops, indexed and associative arrays, regular expressions with `[[ =~ ]]`, here-documents and `trap` are all used.

## 4. Process management
- A **process** is a running program with a PID. `main.sh` starts each feature with `bash scripts/<name>.sh`, creating a **child process**; the parent waits for it and reads its **exit status** (`rc=$?`).
- `$$` is the current PID and `$PPID` the parent PID (shown in menu option 7 and in the monitor).
- `monitor.sh` lists processes with `ps -eo pid,ppid,user,pcpu,pmem,stat,comm --sort=-pcpu` and counts them with `ps -e | wc -l`.
- Pressing Ctrl+C sends `SIGINT`; `main.sh` handles it with `trap handle_interrupt INT`, logs it and exits with status 130.

## 5. File permissions
Every file has owner/group/other permissions (`rwx`). Scripts need the execute bit (`chmod +x`).
`ensure_dirs` sets `chmod 750` on `backups/` (owner: full access, group: read/enter, others: none).
Menu option 7 runs `ls -l` to display the real permission strings.

## 6. CPU and memory monitoring
- CPU: `/proc/stat` holds cumulative CPU time counters. `monitor.sh` reads them twice, one second apart, and computes usage = (Δtotal − Δidle) / Δtotal × 100.
- Memory: `free -h`, or `/proc/meminfo` (`MemTotal`, `MemAvailable`) as a fallback; "memory in use" = (total − available) / total.
- Uptime/load: `uptime` (or `/proc/uptime`). Cores: `nproc`. Disk: `df -h`.

## 7. Input and output redirection
Every process has stdin (0), stdout (1) and stderr (2).
| Syntax | Used for |
|---|---|
| `> file` | Saving scan/duplicate reports (`build_report > "$report"`) |
| `>> file` | Appending to `logs/activity.log` |
| `>&2` | Sending error messages to stderr (`err`) |
| `2>/dev/null`, `>/dev/null` | Silencing expected noise (`kill -0`, `unzip -tq`) |
| `< /proc/stat` | Reading CPU counters |
| `< <(command)` | Process substitution feeding `mapfile` |

## 8. Pipes
A pipe (`|`) connects the stdout of one process to the stdin of the next; both run at the same time.
- `find … -print0 | sort -z` – sorted NUL-separated file list
- `printf '%s\0' files | xargs -0 sha256sum | sort` – hash every file, sort by hash
- `cut -c1-64 hashes | sort | uniq -d | wc -l` – number of duplicate groups
- `tail -n N activity.log | nl` – recent log lines with numbers
- `ps … | sed -n '1,11p'` – top 10 processes

## 9. Command-line utilities
`find`, `sort`, `uniq`, `cut`, `awk`, `sed`, `tr`, `wc`, `tail`, `nl`, `stat`, `date`, `df`, `uname`, `mktemp`, `sha256sum`, `zip`, `unzip`, `ps`, `free`, `uptime`, `nproc`. Each is used for one clear purpose (see the comments in the scripts).

## 10. Background processes
A command followed by `&` runs in the background; `$!` is its PID; `wait PID` collects its exit status.
- `backup.sh`: `( cd … && zip -r -q … ) &` runs while `spinner` polls the process with `kill -0 "$pid"`.
- `monitor.sh`: `sample_cpu > "$CPU_TMP" &` measures CPU for one second while system information is printed, then `wait` joins it.

## 11. Backup and archive management
`zip -r` compresses `papers/` into `backups/paperflow_backup_YYYYMMDD_HHMMSS.zip`. `unique_path` adds `_1`, `_2` … when the name exists so old backups are never overwritten. `unzip -tq` tests the archive and a damaged archive is removed.

## 12. Logging and automation
`log_activity ACTION "message"` appends `YYYY-MM-DD HH:MM:SS | ACTION | message` for organizing, scanning, duplicate checks, backups, monitoring and menu events. Option 6 displays recent entries. `tests/run_tests.sh` automates the whole test procedure (94 checks). Scheduling with `cron` is listed as a future improvement.
