# Sample input files

`sample_papers/` contains four small DUMMY PDF files for demonstrations and screenshots.
They are plain test files (a PDF header and one text line), not real papers.
Two of them (`Neural_Networks_Survey.pdf` and `Neural_Networks_Survey_copy.pdf`) have identical
content so the duplicate detector has something to find.

Use them like this (from the project folder):

```bash
cp samples/sample_papers/*.pdf papers/inbox/
./main.sh
```

PaperFlow needs no configuration file: all folders are created automatically on first run.
