# Final Project Verification Checklist

Items marked **[x]** were verified by the automated test run while building the project (Ubuntu 24.04).
Items marked **[ ]** must be done by your group on your own machine.

## Structure and code
- [x] All required files and folders exist (`main.sh`, `README.md`, `scripts/*.sh`, `papers/inbox`, `papers/organized`, `backups`, `logs/activity.log`, `reports`)
- [x] Every script passes `bash -n` and is executable (T01)
- [x] Only Bash is used – no Python, Java, JavaScript, PHP or Node.js; no database, GUI, web or cloud code
- [x] Scripts use `#!/usr/bin/env bash`, `set -Eeuo pipefail`, quoted variables, functions and comments
- [x] Scripts work from any current directory (T16)

## Features
- [x] Organizer: topic folders created, spaces handled, no overwriting, clear messages (T03–T07)
- [x] Scanner: lists names, sizes, locations, counts, handles empty folders (T02, T08)
- [x] Duplicate detector: SHA-256 groups, nothing deleted (T09, T10)
- [x] Backup: timestamped ZIP, integrity test, no overwrite, error handling (T11)
- [x] Monitor: processes, CPU, memory, uptime, system info, missing tools handled (T12)
- [x] Logger: all operations logged with date/time, "view logs" option (T15)
- [x] Menu: 8 options, colours, validation, return to menu, exit confirmation (T13, T14)

## Documentation
- [x] README with all 17 required sections
- [x] OS concepts mapping, report outline, viva questions, demo guide, testing document

## To do on your own machine (WSL 2)
- [ ] Install `zip` and `unzip`, unpack the project in your Linux home folder, run `chmod +x main.sh scripts/*.sh tests/*.sh`
- [ ] Run `bash tests/run_tests.sh` on WSL 2 and confirm `Failed: 0`; save the output/screenshot for the report
- [ ] Try the program with a few of your real PDFs
- [ ] Fill in group member names, IDs, section, semester and supervisor in `README.md` and `main.sh` (menu option 7)
- [ ] Take screenshots of each menu option for the report
- [ ] Practise the demonstration (`docs/DEMO_GUIDE.md`) and the viva questions
- [ ] Commit the project with Git (`git init`, `git add .`, `git commit`)
