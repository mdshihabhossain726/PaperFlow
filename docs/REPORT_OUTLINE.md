# Project Report Outline — PaperFlow

**Cover page:** university name, department (CSE), course title and code (Operating Systems Lab), project title, group members with IDs, supervisor, submission date.

1. **Abstract** (150–200 words) – problem, approach, result.
2. **Acknowledgement** and **Table of contents / list of figures**
3. **Chapter 1 – Introduction**
   1.1 Background  1.2 Problem statement  1.3 Objectives  1.4 Scope and limitations
4. **Chapter 2 – Literature / Technology Review**
   2.1 Linux and the shell  2.2 Bash scripting  2.3 Linux file system and `/proc`  2.4 Existing tools (file managers, `rsync`, `fdupes`) and why a custom script was built
5. **Chapter 3 – System Analysis and Design**
   3.1 Requirements (functional and non-functional)  3.2 System architecture (menu → feature scripts → common helpers)  3.3 Directory structure  3.4 Flowcharts for the menu, organizer, duplicate detector and backup  3.5 Log format and exit-status design
6. **Chapter 4 – Implementation**
   4.1 Development environment (WSL 2, Ubuntu, Bash, Git)  4.2 `common.sh`  4.3 Each feature script with key code excerpts  4.4 Safety measures (quoting, validation, no overwrite, no automatic deletion)
7. **Chapter 5 – Operating Systems Concepts Applied** (table from `docs/OS_CONCEPTS.md` with code evidence)
8. **Chapter 6 – Testing and Results**
   6.1 Test plan  6.2 Test cases and expected results  6.3 Actual results (output of `tests/run_tests.sh`, screenshots from your own WSL 2 run)  6.4 Problems found and fixed
9. **Chapter 7 – User Manual** (installation, running, menu walkthrough with screenshots)
10. **Chapter 8 – Conclusion and Future Work**
11. **References** (Bash manual, `man` pages, Ubuntu/WSL documentation, textbook chapters on processes, file systems and I/O)
12. **Appendices** – A: full source code, B: test output, C: individual contribution table
