# Project Proposal — CSE 210: Operating Systems Lab

**1. Project title:** PaperFlow — Research Paper Workflow Automation System

**2. Team members**

| Role | Name | Student ID |
|---|---|---|
| Team Leader | Md. Shihab Hossain | 20255103266 |
| Member 2 | Srabone Jahan Joita | 20255103244 |
| Member 3 | Md. Solaiman Badsha | 20255103245 |
| Member 4 | Md. Soriful Islam Samir | 20234103158 |

**3. Problem statement and objectives**
Students and researchers collect many PDF papers in one folder. Files pile up with unclear names, identical
copies waste space, nothing is backed up regularly and there is no record of what was done. Doing this by hand
is slow and error-prone.
Objectives: (a) organize papers into topic folders safely, (b) scan and count them, (c) find duplicates by
content, (d) create timestamped ZIP backups, (e) monitor processes and system resources, (f) keep an activity
log, (g) apply Linux and Bash concepts from the lab in one working tool.

**4. Main features**
1. Paper folder organizer (topic folders, no overwriting, file names with spaces)
2. PDF file scanner (names, sizes, locations, per-topic summary, saved reports)
3. Duplicate file detector (SHA-256 content hashing, nothing deleted automatically)
4. Automated backup system (timestamped ZIP, integrity test, background process)
5. System process and resource monitor (CPU, memory, uptime, processes, missing-tool fallbacks)
6. Activity logger (`logs/activity.log`, view recent entries)
7. Colourful menu-driven interface with input validation and exit confirmation

**5. How Bash scripting is used**
Functions and separate script files for each feature, `case` menus, loops and arrays, regular-expression input
validation, `find`/`sort`/`xargs`/`sha256sum`/`zip`/`ps`/`free`/`awk`/`sed` in pipelines, I/O redirection for
reports and logs, background processes (`&`, `wait`), `trap` for Ctrl+C, exit statuses, `set -Eeuo pipefail`.

**6. Initial distribution of responsibilities**

| Member | Responsibility |
|---|---|
| Md. Shihab Hossain (Leader) | `main.sh` (menu, validation, log viewer, project info), `launch.sh`, `scripts/common.sh`, `README.md`, GitHub repository, integration |
| Srabone Jahan Joita | `scripts/duplicate.sh`, `scripts/backup.sh`, documentation in `docs/` |
| Md. Solaiman Badsha | `scripts/monitor.sh`, `tests/`, sample files |
| Md. Soriful Islam Samir | `scripts/organize.sh`, `scripts/scan.sh` |

Everyone also tests the whole project and prepares to explain and demonstrate it.

**7. Feasibility:** The project uses only standard Linux tools plus `zip`/`unzip`, needs no network or database
and fits comfortably in the available time.
