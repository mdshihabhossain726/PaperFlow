# Project Demonstration Guide (about 8 minutes)

**Preparation (before the evaluation)**
```bash
cd ~/PaperFlow
chmod +x main.sh scripts/*.sh tests/*.sh
bash tests/run_tests.sh          # shows "Failed: 0"
rm -f papers/inbox/*.pdf         # start with a clean demo
bash tests/create_sample_pdfs.sh # 4 dummy PDFs, two are identical
./main.sh
```

| Step | Action | What to say / expected result |
|---|---|---|
| 1 | Show the menu | Colourful menu, bash functions, input validation. Type `abc` → "Invalid option". |
| 2 | Option 7 | Project info, group members, `ls -l` permissions (concept 5), PID/PPID (concept 4). |
| 3 | Option 2 | Scanner lists 4 PDFs with sizes (find, stat, redirection – report saved in `reports/`). |
| 4 | Option 1 | Choose files `1 2`, topic `Machine Learning` (spaces in file names work, folder is created). Repeat with topic `Neural Networks`, files `a`. |
| 5 | Re-run scan | Files now appear under topic folders with per-topic counts. |
| 6 | Option 3 | One duplicate group is shown, nothing is deleted (sha256sum, pipes). |
| 7 | Option 4 | Spinner while `zip` runs in the background; "Backup completed"; run again to show a second file, no overwrite. |
| 8 | Option 5 | CPU, memory, uptime, processes (ps, /proc, background CPU sampling). Optionally show the missing-tool mode: `PAPERFLOW_SIMULATE_MISSING="free uptime" ./scripts/monitor.sh`. |
| 9 | Option 6 | Enter `10` → last 10 log lines with time stamps (>> redirection, tail \| nl). |
| 10 | Option 8 | Type `x` (rejected), `n` (back to menu), then `y` (exit). |
| 11 | Show tests | `bash tests/run_tests.sh` → `Passed: 94  Failed: 0`. |

**Extra commands examiners may ask for**
```bash
ls -l main.sh scripts/          # permissions
cat logs/activity.log           # the log file itself
unzip -l backups/*.zip          # archive contents
cd / && ~/PaperFlow/main.sh     # works from any directory
```
