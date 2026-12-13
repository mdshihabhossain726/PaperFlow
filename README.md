<p align="center">
  <img src="docs/banner.svg" alt="PaperFlow banner" width="100%">
</p>

<h1 align="center">PaperFlow</h1>

<p align="center">
  <b>Research Paper Workflow Automation System</b><br>
  A Bash-only Linux toolkit for <b>CSE 210: Operating Systems Lab</b> (Linux System Administration Toolkit)
</p>

<p align="center">
  <img alt="Language: Bash" src="https://img.shields.io/badge/Language-Bash-4EAA25?logo=gnubash&logoColor=white">
  <img alt="Platform: Ubuntu / WSL 2" src="https://img.shields.io/badge/Platform-Ubuntu%20%7C%20WSL%202-E95420?logo=ubuntu&logoColor=white">
  <img alt="Tests: 94 passing" src="https://img.shields.io/badge/Tests-94%20passing-brightgreen">
  <img alt="Course: CSE 210" src="https://img.shields.io/badge/Course-CSE%20210-2563eb">
  <img alt="Team of 4" src="https://img.shields.io/badge/BUBT-Team%20of%204-f59e0b">
</p>

<p align="center">
  <a href="#-quick-start">Quick Start</a> ·
  <a href="#8-feature-descriptions">Features</a> ·
  <a href="#13-sample-terminal-outputs">Sample Outputs</a> ·
  <a href="#12-testing-procedures">Testing</a> ·
  <a href="#16-group-member-information">Team</a> ·
  <a href="docs/">Docs</a>
</p>

---

## ✨ At a Glance

PaperFlow keeps your academic PDFs under control from one colourful terminal menu.

| 📂 Organize | 🔍 Scan | 🧬 Duplicates |
|:---|:---|:---|
| Move PDFs into topic folders. Spaces handled, nothing overwritten. | List every PDF with size and location, with totals and saved reports. | Find identical files by SHA-256 content hash. Nothing is deleted. |

| 💾 Backup | 📊 Monitor | 📝 Logs |
|:---|:---|:---|
| Timestamped ZIP backups, verified, never overwritten. | CPU, memory, uptime, disk and top processes. | Every action recorded in `logs/activity.log`. |

## 🚀 Quick Start

```bash
sudo apt install -y zip unzip        # one-time setup (Ubuntu / WSL 2)
cd ~/PaperFlow
chmod +x main.sh launch.sh scripts/*.sh tests/*.sh
bash tests/create_sample_pdfs.sh     # optional: dummy PDFs for a demo
./main.sh                            # start PaperFlow
```

> [!TIP]
> Run `./launch.sh` to open PaperFlow in its own dedicated terminal window, and `bash tests/run_tests.sh` to run the 94 automated checks.

## 📑 Table of Contents

1. 📘 [Project Introduction](#1-project-introduction)
2. 🎯 [Project Objectives](#2-project-objectives)
3. ❓ [Problem Statement](#3-problem-statement)
4. 💡 [Proposed Solution](#4-proposed-solution)
5. 🧰 [Technologies Used](#5-technologies-used)
6. 🖥️ [System Requirements](#6-system-requirements)
7. 🗂️ [Project Directory Structure](#7-project-directory-structure)
8. ⚙️ [Feature Descriptions](#8-feature-descriptions)
9. 🧠 [Operating Systems Concepts Demonstrated](#9-operating-systems-concepts-demonstrated)
10. 📥 [Installation Instructions (Ubuntu on WSL 2)](#10-installation-instructions-ubuntu-on-wsl-2)
11. ▶️ [Execution Instructions](#11-execution-instructions)
12. 🧪 [Testing Procedures](#12-testing-procedures)
13. 🖨️ [Sample Terminal Outputs](#13-sample-terminal-outputs)
14. ⚠️ [Limitations](#14-limitations)
15. 🔭 [Future Improvements](#15-future-improvements)
16. 👥 [Group Member Information](#16-group-member-information)
17. 📚 [Additional Documents](#17-additional-documents)
18. 🐙 [GitHub Repository and Course Requirements (CSE 210)](#18-github-repository-and-course-requirements-cse-210)
19. 🤖 [AI Assistance](#19-ai-assistance)

---

## 1. Project Introduction

PaperFlow helps students and researchers keep their academic PDF papers under control from a single
colourful terminal menu. It organizes papers into topic folders, scans and counts them, detects duplicate
files by content, creates timestamped ZIP backups, shows live system/process information and records every
important action in an activity log.

Every feature is built from real Linux commands (`find`, `mv`, `sha256sum`, `zip`, `ps`, `free`, `uptime`,
`tail`, …) glued together with Bash, so the project doubles as a hands-on demonstration of Operating Systems concepts.

## 2. Project Objectives

1. Apply Linux file system and directory management in a practical tool.
2. Demonstrate process management, background processes, exit statuses and permissions.
3. Show I/O redirection and pipes with real utilities.
4. Monitor CPU, memory and processes using standard Linux tools and the `/proc` file system.
5. Practise safe, robust Bash scripting (quoting, validation, error handling).
6. Provide backup, logging and testing procedures that can be shown in a lab viva.

## 3. Problem Statement

Researchers collect many PDF papers in one download folder. Files pile up with unclear names, duplicates
waste space and are hard to spot, there is no routine backup, and there is no record of what was done.
Doing this manually is slow and error-prone.

## 4. Proposed Solution

A menu-driven Bash application (`main.sh`) that launches five small feature scripts in `scripts/`, which
share one helper file (`scripts/common.sh`). All data stays in plain files and folders: no database, no
network, no extra dependencies beyond `zip`/`unzip`.

## 5. Technologies Used

| Item | Used for |
|---|---|
| Ubuntu Linux (WSL 2) | Runtime environment |
| Bash 4.4+ (tested with 5.2) | The only implementation language |
| GNU coreutils / findutils / procps | `find`, `mv`, `stat`, `sha256sum`, `ps`, `free`, `uptime`, `df`, … |
| `zip` / `unzip` | ZIP backups and integrity test |
| Git | Version control |
| VS Code or Nano | Editing |

## 6. System Requirements

- Windows 10/11 with **WSL 2** and an **Ubuntu** distribution (any Ubuntu/Debian Linux also works)
- Bash 4.4 or newer (Ubuntu ships 5.x), `zip` and `unzip` installed
- Roughly 1 MB of disk space plus room for your papers and backups

## 7. Project Directory Structure

```
PaperFlow/
├── main.sh                  # Main menu (entry point)
├── launch.sh                # Opens PaperFlow in its own terminal window (optional)
├── README.md                # This file
├── scripts/
│   ├── organize.sh          # Feature 1: paper folder organizer
│   ├── scan.sh              # Feature 2: PDF file scanner
│   ├── duplicate.sh         # Feature 3: duplicate file detector
│   ├── backup.sh            # Feature 4: automated ZIP backup
│   ├── monitor.sh           # Feature 5: process and resource monitor
│   └── common.sh            # Support file: paths, colours, logging, helpers (sourced)
├── papers/
│   ├── inbox/               # Put new PDFs here
│   └── organized/           # Topic folders are created here
├── backups/                 # paperflow_backup_YYYYMMDD_HHMMSS.zip files
├── logs/
│   └── activity.log         # Feature 6: activity logger output
├── reports/                 # Saved scan and duplicate reports
├── samples/
│   └── sample_papers/       # Dummy input PDFs for demos and screenshots
├── tests/
│   ├── run_tests.sh         # Automated test suite (runs on a temporary copy)
│   └── create_sample_pdfs.sh# Creates dummy PDFs for demonstrations
└── docs/                    # OS concepts, report outline, viva Q&A, testing, demo guide, checklist
```

How the files connect: `main.sh` and each script `source scripts/common.sh`, which computes `PROJECT_ROOT`
from its own location (so everything works from any current directory). `main.sh` starts every feature as a
**child process** (`bash scripts/<feature>.sh`) and reads its exit status.

## 8. Feature Descriptions

| # | Feature | What it does |
|---|---|---|
| 1 | **Paper Folder Organizer** (`organize.sh`) | Lists inbox PDFs, lets you pick files and a topic (existing number or new name), creates `papers/organized/<Topic>/` automatically and moves the files. Spaces in file names are handled; existing files are **never overwritten** (a numeric suffix `_1`, `_2` … is added); topic names are validated (no `/` or `..`). |
| 2 | **PDF File Scanner** (`scan.sh`) | Finds PDFs in inbox and organized folders recursively, prints number, size, location and name, a per-topic summary and totals, handles empty folders and saves a report to `reports/`. |
| 3 | **Duplicate File Detector** (`duplicate.sh`) | Hashes every PDF with `sha256sum`, groups files with identical hashes (names are ignored) and shows all locations. **Nothing is deleted automatically.** Report saved to `reports/`. |
| 4 | **Automated Backup** (`backup.sh`) | Zips `papers/` into `backups/paperflow_backup_<timestamp>.zip`, runs `zip` as a background process with a spinner, verifies the archive with `unzip -t`, never overwrites older backups and reports errors. |
| 5 | **Process and Resource Monitor** (`monitor.sh`) | Shows system information, uptime and load, CPU model/cores/usage, memory (`free` or `/proc/meminfo`), disk usage and the top processes by CPU and memory. Missing optional tools are detected and replaced by `/proc` fallbacks or skipped with a warning. |
| 6 | **Activity Logger** (`common.sh` + menu option 6) | Every feature appends `date time \| ACTION \| message` to `logs/activity.log`; option 6 shows the most recent N entries (or all). |

Menu option 7 shows project information, group placeholders and the real `ls -l` permissions of the scripts.

### Exit statuses

| Status | Meaning |
|---|---|
| 0 | Success (also "nothing to do", e.g. an empty inbox) |
| 1 | Operation failed (backup error, missing zip, a file could not be moved) |
| 2 | Bad usage (invalid topic name, missing arguments) |
| 130 | Interrupted with Ctrl+C |

## 9. Operating Systems Concepts Demonstrated

| # | OS concept | Where it is demonstrated |
|---|---|---|
| 1 | Linux file system management | Organizer (`mkdir -p`, `mv -n`), scanner (`find`, `stat`), the project directory tree |
| 2 | Directory and file operations | Creating topic folders, moving files, safe quoting for names with spaces, NUL-separated `find -print0` |
| 3 | Bash shell scripting | Functions, `case`, loops, arrays, `[[ ]]`, `trap`, `set -Eeuo pipefail` in every script |
| 4 | Process management | `main.sh` starts scripts as child processes, `$$` / `$PPID`, exit status `$?`, `ps` and process lists in the monitor |
| 5 | File permissions | `chmod +x` on scripts, `chmod 750 backups`, `ls -l` shown in menu option 7 |
| 6 | CPU and memory monitoring | Monitor: `/proc/stat` sampling, `free`, `/proc/meminfo`, `uptime`, `nproc` |
| 7 | Input and output redirection | `>` reports, `>>` log, `>&2` errors, `< /proc/stat`, `2>/dev/null`, `<(…)` process substitution |
| 8 | Pipes | `find \| sort -z`, `printf \| xargs sha256sum \| sort`, `tail \| nl`, `ps \| sed`, `cut \| sort \| uniq -d \| wc -l` |
| 9 | Command-line utilities | `find`, `sort`, `uniq`, `cut`, `awk`, `sed`, `stat`, `date`, `df`, `wc`, `tail`, `nl`, `mktemp` |
| 10 | Background processes | Backup: `zip … &` + spinner + `wait`; monitor: CPU sampling in the background |
| 11 | Backup and archive management | `zip -r`, timestamp names, no-overwrite rule, `unzip -t` integrity check |
| 12 | Logging and automation | `log_activity`, `logs/activity.log`, automated test suite `tests/run_tests.sh` |

A longer explanation is in [`docs/OS_CONCEPTS.md`](docs/OS_CONCEPTS.md).

## 10. Installation Instructions (Ubuntu on WSL 2)

1. Install WSL 2 and Ubuntu (PowerShell as administrator): `wsl --install -d Ubuntu`, then restart and create your Linux user.
2. Open the Ubuntu terminal and install the archive tools:
   ```bash
   sudo apt update
   sudo apt install -y zip unzip
   ```
3. Copy the project into your **Linux home directory**:
   ```bash
   cd ~
   unzip /mnt/c/Users/<YourWindowsName>/Downloads/PaperFlow.zip
   cd PaperFlow
   ```
   > [!WARNING]
   > Do not keep the project under `/mnt/c/...`. Linux permissions (`chmod`) do not work there and Windows line endings can break the scripts.
4. Make the scripts executable:
   ```bash
   chmod +x main.sh scripts/*.sh tests/*.sh
   ```
5. If you edited a file in a Windows editor and see errors like `$'\r': command not found`, convert the line endings:
   ```bash
   sed -i 's/\r$//' main.sh scripts/*.sh tests/*.sh
   ```
6. (Optional) Put the project under Git:
   ```bash
   git init && git add . && git commit -m "PaperFlow: initial version"
   ```

## 11. Execution Instructions

```bash
cd ~/PaperFlow
bash tests/create_sample_pdfs.sh   # optional: dummy PDFs for a demo
./main.sh                          # start the menu (or: bash main.sh)
./launch.sh                        # or: open PaperFlow in its own dedicated terminal window
```

You can also run any feature directly, from any directory:

```bash
./scripts/organize.sh                                   # interactive
./scripts/organize.sh "Machine Learning" all            # non-interactive: move all inbox PDFs
./scripts/organize.sh "Deep Learning" "My Paper.pdf"    # move selected files
./scripts/scan.sh
./scripts/duplicate.sh
./scripts/backup.sh
./scripts/monitor.sh
NO_COLOR=1 ./main.sh                                    # disable colours
```

`launch.sh` opens a new Windows Terminal (or console) window when run from WSL 2, or a GNOME Terminal/xterm window on a Linux desktop, and starts the menu in it. If no supported terminal is found it simply runs the menu in the current terminal. It is only a convenience: the application is still a command-line Bash program.

Real PDFs: copy them into `papers/inbox/` (for example `cp /mnt/c/Users/<you>/Downloads/*.pdf papers/inbox/`).

## 12. Testing Procedures

Run the complete automated suite (it works on a temporary copy, so your data is safe):

```bash
bash tests/run_tests.sh
```

It covers: empty inbox, normal PDFs, file names with spaces, identical and different PDFs, existing destination
file names, backup creation and no-overwrite, invalid menu input, missing optional utilities (simulated with
`PAPERFLOW_SIMULATE_MISSING`), activity-log generation and running from another directory.
Manual test steps and expected outputs are in [`docs/TESTING.md`](docs/TESTING.md).

**Result of the test run performed while building this project** (Ubuntu 24.04, Bash 5.2 — see the note in
the Limitations section): **94 passed, 0 failed.** The full list is in `docs/TESTING.md`. Please run the suite
again on your own WSL 2 machine before the evaluation.

## 13. Sample Terminal Outputs

All outputs below were produced by actually running the scripts (colours turned off with `NO_COLOR=1`). Click a title to expand it.

<details open>
<summary><b>Main menu</b></summary>

```
========================================
              PAPERFLOW
     Research Paper Workflow System
========================================

  1. Organize Research Papers
  2. Scan PDF Files
  3. Detect Duplicate Papers
  4. Create Backup
  5. Monitor System Resources
  6. View Activity Logs
  7. Project Information
  8. Exit

========================================

Select an option:
```

</details>

<details open>
<summary><b>Organize papers</b> <i>(<code>./scripts/organize.sh "Machine Learning" "Machine Learning Basics.pdf"</code>, then a second topic)</i></summary>

```
== ORGANIZE RESEARCH PAPERS ==

[ OK ] Moved 'Machine Learning Basics.pdf' -> papers/organized/Machine_Learning/Machine Learning Basics.pdf

[INFO] Summary: 1 file(s) moved to papers/organized/Machine_Learning, 0 failed.
== ORGANIZE RESEARCH PAPERS ==

[ OK ] Moved 'Neural_Networks_Survey.pdf' -> papers/organized/Neural_Networks/Neural_Networks_Survey.pdf
[ OK ] Moved 'Neural_Networks_Survey_copy.pdf' -> papers/organized/Neural_Networks/Neural_Networks_Survey_copy.pdf

[INFO] Summary: 2 file(s) moved to papers/organized/Neural_Networks, 0 failed.
```

</details>

<details>
<summary><b>Name clash:</b> <i>an existing file is not overwritten</i></summary>

```
== ORGANIZE RESEARCH PAPERS ==

[WARN] 'Neural_Networks_Survey.pdf' already exists in this topic - saving as 'Neural_Networks_Survey_1.pdf'
[ OK ] Moved 'Neural_Networks_Survey.pdf' -> papers/organized/Neural_Networks/Neural_Networks_Survey_1.pdf

[INFO] Summary: 1 file(s) moved to papers/organized/Neural_Networks, 0 failed.
```

</details>

<details>
<summary><b>Empty inbox</b></summary>

```
[WARN] The inbox is empty. Copy PDF files into papers/inbox/ and try again.
```

</details>

<details>
<summary><b>Scan PDF files</b></summary>

```
== PDF FILE SCANNER ==
PaperFlow - PDF Scan Report
Generated : 2026-11-29 12:45:31
Project   : /tmp/demo
----------------------------------------------------------------

[INBOX]  papers/inbox
  (no PDF files found)

[ORGANIZED]  papers/organized
  No.  Size       Location                               File name
  1    27 B       papers/organized/Machine_Learning      Machine Learning Basics.pdf
  2    27 B       papers/organized/Neural_Networks       Neural_Networks_Survey.pdf
  3    27 B       papers/organized/Neural_Networks       Neural_Networks_Survey_1.pdf
  4    27 B       papers/organized/Neural_Networks       Neural_Networks_Survey_copy.pdf
  5    27 B       papers/organized/Operating_Systems     Operating Systems Notes.pdf

----------------------------------------------------------------
SUMMARY
  Inbox PDFs        : 0
  Organized PDFs    : 5
  Total PDFs        : 5
  Total size        : 135 B
  PDFs per topic    :
      Machine_Learning         1
      Neural_Networks          3
      Operating_Systems        1

[ OK ] Report saved to reports/scan_report_20261129_124531.txt
```

</details>

<details>
<summary><b>Detect duplicates</b></summary>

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

</details>

<details>
<summary><b>Create backup</b></summary>

```
== BACKUP SYSTEM ==
[INFO] Source     : papers/  (5 file(s))
[INFO] Destination: backups/paperflow_backup_20261129_124531.zip
[ OK ] Archive integrity test passed (unzip -t).
[ OK ] Backup completed: paperflow_backup_20261129_124531.zip (2.4 KB, 5 file(s) archived)

Most recent backups:
  paperflow_backup_20261129_124531.zip
```

</details>

<details>
<summary><b>Monitor system resources</b> <i>first part of the output; values depend on the machine</i></summary>

```
== SYSTEM RESOURCE MONITOR ==

== SYSTEM INFORMATION ==
  Hostname:          vm
  Operating sys.:    Ubuntu 24.04.5 LTS
  Kernel:            Linux 6.18.44-fc-v880
  Architecture:      x86_64
  Current user:      root
  Shell:             /bin/bash
  WSL:               no
  Date and time:     2026-11-29 12:45:31 UTC

== SYSTEM UPTIME ==
  Up for:            up 3 minutes
  Booted at:         2026-11-29 12:42:19
  Load average:      0.16, 0.04, 0.01

== CPU ==
  Model:             Intel(R) Xeon(R) Processor @ 2.30GHz
  Logical cores:     1
  CPU usage (1 s):   2.0%

== MEMORY ==
                 total        used        free      shared  buff/cache   available
  Mem:           3.9Gi       187Mi       3.8Gi        12Mi        53Mi       3.7Gi
  Swap:             0B          0B          0B

  Memory in use:     4.7%

== DISK USAGE (project drive) ==
  Filesystem      Size  Used Avail Use% Mounted on
  /dev/vda        252G  6.6G   10G  40% /

== RUNNING PROCESSES ==
  Total processes:   56
  This script:       PID 3340 (parent PID 3055)

  Top 10 processes by CPU usage:
      PID  PPID USER         %CPU %MEM STAT COMMAND
        1     0 root          0.1  0.1 SLl  process_api
       69     1 root          0.0  0.7 Sl   rclone-filestor
       28     2 root          0.0  0.0 I    kworker/u4:1-ext4-rsv-conversion
       11     2 root          0.0  0.0 I    kworker/0:1-events
       68     1 64321         0.0  0.0 SL   7
       12     2 root          0.0  0.0 I    kworker/u4:0-flush-254:0
       14     2 root          0.0  0.0 S    ksoftirqd/0
       15     2 root          0.0  0.0 I    rcu_preempt
        2     0 root          0.0  0.0 S    kthreadd
```

</details>

<details>
<summary><b>Missing optional utilities</b> <i><code>PAPERFLOW_SIMULATE_MISSING="free uptime"</code></i></summary>

```
[WARN] 'uptime' is not available - reading /proc/uptime instead.
  Up for:            0 hour(s), 3 minute(s)

== CPU ==
  Model:             Intel(R) Xeon(R) Processor @ 2.30GHz
  Logical cores:     1
  CPU usage (1 s):   3.0%

== MEMORY ==
[WARN] 'free' is not available - using /proc/meminfo instead.
  MemTotal:          3991.9 MB
  MemAvailable:      3804.4 MB
  SwapTotal:            0.0 MB
  SwapFree:             0.0 MB

  Memory in use:     4.7%

== DISK USAGE (project drive) ==
  Filesystem      Size  Used Avail Use% Mounted on
```

</details>

<details>
<summary><b>View activity logs</b> <i>menu option 6, last 6 entries</i></summary>

```
== ACTIVITY LOG ==  (logs/activity.log)
Total log entries: 11

  1  2026-11-29 12:45:31 | SCAN      | Scanned PDFs: inbox=0 organized=5 total=5 size=135 B
  2  2026-11-29 12:45:31 | DUPLICATE | Duplicate check: compared=5 groups=1 redundant=2
  3  2026-11-29 12:45:31 | BACKUP    | Created backups/paperflow_backup_20261129_124531.zip (2.4 KB, 5 files)
  4  2026-11-29 12:45:32 | MONITOR   | Resource report shown (cpu=2.0% mem=4.7%)
  5  2026-11-29 12:45:33 | MONITOR   | Resource report shown (cpu=3.0% mem=4.7%)
  6  2026-11-29 12:45:33 | SYSTEM    | PaperFlow started (PID 3461)
```

</details>

<details>
<summary><b>Invalid menu input and exit confirmation</b></summary>

```
[ERROR] Invalid option 'abc'. Please type a number from 1 to 8.
[ OK ] Thank you for using PaperFlow. Goodbye!
```

</details>

## 14. Limitations

- Only PDF files are handled (matching is by the `.pdf` extension, case-insensitive), not by file content type.
- Topic names allow English letters, digits, spaces, `_` and `-` only.
- Duplicate detection finds identical files only, not similar papers.
- Backups are full backups every time (no incremental backups) and are created manually from the menu.
- `monitor.sh` gives a snapshot, not a continuously updating display.
- The project was built and tested on an Ubuntu 24.04 Linux system, **not** on WSL 2 itself. WSL 2 runs a real
  Linux kernel with the same tools, so no differences are expected, but the suite should be re-run on WSL 2.
- Keep the project in the Linux file system (`~`); on `/mnt/c` Linux permission changes (`chmod`) have no effect.

## 15. Future Improvements

- Scheduled automatic backups with `cron`, and automatic deletion of backups older than N days.
- Keyword-based automatic topic suggestions from file names.
- Interactive deletion of duplicates after confirmation.
- Incremental backups with `tar --listed-incremental` or `rsync`.
- Continuous monitoring mode and CPU/memory threshold alerts.
- Log rotation and filtering the log by action or date.

## 16. Group Member Information

| Role | Name | Student ID | Contribution |
|---|---|---|---|
| Team Leader | Md. Shihab Hossain | 20255103266 | `main.sh`, `launch.sh`, `scripts/common.sh`, `README.md`, GitHub repository, integration, report |
| Member 2 | Srabone Jahan Joita | 20255103244 | `scripts/duplicate.sh`, `scripts/backup.sh`, documentation in `docs/` |
| Member 3 | Md. Solaiman Badsha | 20255103245 | `scripts/monitor.sh`, `tests/`, sample files |
| Member 4 | Md. Soriful Islam Samir | 20234103158 | `scripts/organize.sh`, `scripts/scan.sh` |

University: Bangladesh University of Business and Technology (BUBT) · Course: CSE 210 Operating Systems Lab · Intake 55, Section 7 · Course teacher: Sumit Alam Khan, Lecturer, Department of CSE

## 17. Additional Documents

| Document | Contents |
|---|---|
| [`docs/OS_CONCEPTS.md`](docs/OS_CONCEPTS.md) | Explanation of every OS concept with code references |
| [`docs/REPORT_OUTLINE.md`](docs/REPORT_OUTLINE.md) | Chapter-by-chapter outline of the project report |
| [`docs/VIVA_QUESTIONS.md`](docs/VIVA_QUESTIONS.md) | 25 viva questions with short answers |
| [`docs/TESTING.md`](docs/TESTING.md) | Test cases, expected outputs and the recorded test run |
| [`docs/DEMO_GUIDE.md`](docs/DEMO_GUIDE.md) | Step-by-step demonstration script (about 8 minutes) |
| [`docs/VERIFICATION_CHECKLIST.md`](docs/VERIFICATION_CHECKLIST.md) | Final submission checklist |

## 18. GitHub Repository and Course Requirements (CSE 210)

**Repository URL:** https://github.com/mdshihabhossain726/PaperFlow

| Course requirement | Where it is satisfied |
|---|---|
| All Bash source files (`.sh`) | `main.sh`, `launch.sh`, `scripts/*.sh`, `tests/*.sh` |
| README with setup and run instructions | Sections 10 and 11 |
| Description of features | Section 8 |
| Explanation of directory structure | Section 7 |
| Configuration / sample input files | `samples/sample_papers/` (no configuration file is needed) |
| Project proposal | [`docs/PROPOSAL.md`](docs/PROPOSAL.md) |
| Project report (PDF) | `docs/PaperFlow_Report.pdf` (screenshots added before submission) |
| Meaningful commits by every member | Each member commits and pushes their own part from their own GitHub account |

## 19. AI Assistance

The initial code structure was generated with Claude (AI), which the course instructor allowed.
The team reviewed, ran, tested and modified the code, and each member's actual contribution is
listed in the report.

---

<p align="center">
  Built with Bash for <b>CSE 210: Operating Systems Lab</b> · Bangladesh University of Business and Technology (BUBT)<br>
  Team Leader <a href="https://github.com/mdshihabhossain726">Md. Shihab Hossain</a> ·
  Srabone Jahan Joita · Md. Solaiman Badsha · Md. Soriful Islam Samir<br>
  Course teacher: Sumit Alam Khan, Lecturer, Department of CSE
</p>
