# Getting started with your course

This course is written in Markdown and built with [Quarto](https://quarto.org)
and the coursekit extension, which it carries in `_extensions/`: in
`_extensions/coursekit/`, or in `_extensions/greenwich-george/coursekit/` if
the course was made with `quarto use template`, which files an extension
under its owner's name. Each document becomes a web page, a PDF and a Word file, and each lecture's slides
become HTML slides, a PDF and a PowerPoint file, all from the same source. The
writing guide, `docs/writing-guide.md` in coursekit, explains every part in
detail. This page gets you going.

## Building it

You need Quarto 1.11 or later (the version this kit was tested with), and
TinyTeX for the PDF and Beamer files (`quarto install tinytex`). Then, in this folder:

```bash
$ quarto render
```

The website and every document are written to `_site/`. While you write,
`quarto preview` shows the website and rebuilds a page each time you save it;
stop it before a full `quarto render`, which it would otherwise get in the way
of.

If the course was made with `quarto use template`, it has no `.gitignore`
and no `.github/` workflow: that route leaves out files whose names start with
a dot. Copies are kept in `scripts/repo/`; put them back with

```bash
$ cp scripts/repo/gitignore .gitignore
$ mkdir -p .github/workflows && cp scripts/repo/publish.yml .github/workflows/
```

and `python scripts/plan.py check` reminds you if you haven't.

## Making it your own

The course starts with an example: one day, one lecture called "Welcome", and
one cited source. Replace them in this order, building as you go:

1. In `course.yml`, set the module's code, title and outcomes, and plan your
   first day and its sessions. The writing guide's table of the plan's fields
   says what each one means.
2. Run `python scripts/plan.py` to write the day pages, timetable and other
   tables from the plan, and `python scripts/plan.py new D1-L1` (with your own
   session IDs) to start each new session's documents.
3. Remove the example session once nothing links to it: delete its folder,
   `week1/day1-start/d1-l1-welcome/`, and its entry in `course.yml`; then
   update the link on `index.qmd`, and run `plan.py` again. The sidebar's
   weeks, days and sessions come from the plan, so they need no editing: a
   second week is a day whose `folder` starts with `week2/`. If your own first lecture is also `D1-L1`, give it a new
   `folder` in the plan before running `plan.py new`, so that it doesn't land
   in the example's folder; or keep the example's folder and rewrite its
   files.
4. Replace the example source. Delete `references/laurillard2012/` (and its
   citation in the old lecture, which you removed in step 3), then add your
   own sources as `references/README.md` explains, and run
   `python scripts/references.py bib`.
5. If your copy came with coursekit's own README, LICENSE, CHANGELOG,
   ROADMAP, CONTRIBUTING or CITATION.cff, replace them with your course's own
   (or delete them): they describe coursekit, not your course. Keep the
   `LICENSE` in the kit's own folder in `_extensions/`: the kit's licence asks
   that its notice stay with the kit, wherever it is copied.
6. Rename the day folder if you like (`week1/day1-start/`): change the day's
   `folder` in `course.yml`, move the sessions' folders into the new one, run
   `plan.py`, and delete the old folder. `plan.py check` points out an old day
   page left behind.

## Checking it

These checks come with the course. Run the first three whenever you change
the plan or a session; the rest after a build:

```bash
$ python scripts/plan.py check        # the plan adds up, and its tables are current
$ python scripts/check_blocks.py      # each session's block markers match the plan
$ python scripts/references.py check  # every cited source is proven
$ quarto render
$ python scripts/make_pack.py         # the code download and the handover pack
$ python scripts/check_pages.py       # every page offers its downloads
```

Before you give the course to students, run the plan check in its release
mode, `python scripts/plan.py check --release`. While a course is being
written, outlines and placeholders are allowed, and the check only counts
them; the release mode fails on every session still marked as an outline and
every placeholder left. Its last lines give the course's state: sessions
planned, written in full and left as outlines, and placeholders left.

Each problem they report says what to do about it. The helpers need Python
with a few packages, ideally in a virtual environment inside the course
folder: `python -m venv .venv`, then `.venv/Scripts/python -m pip install -r
requirements.txt` on Windows (in PowerShell or Git Bash), or
`.venv/bin/python …` on macOS and Linux. Run the helpers with the same
Python.

## Publishing it

The course's `.github/workflows/publish.yml` runs these checks, builds the
course and publishes its website on GitHub Pages, every time you push. The
writing guide's "Publishing your course" explains how to switch it on.
