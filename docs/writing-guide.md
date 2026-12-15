# Writing course materials with coursekit

This guide is for anyone writing a course with the kit: lecturers, teaching
assistants, and the agents that help them. It explains how a course is laid
out, how to plan it, and how to write each kind of document so that it comes
out the same on the web, as slides, as a PDF, and in Word and PowerPoint. The
sample course, published at
<https://greenwich-george.github.io/coursekit-sample/>, shows every part of it
in use, and is the best place to look when something here is unclear.

## How a course is put together

A course is a folder of `.qmd` files: Markdown, with a short header saying
which formats each file becomes. Notes, workbooks and briefs become a web
page, a PDF and a Word file; slides become HTML slides, Beamer and PowerPoint.
A lecture's notes and its slides are separate files, side by side in the
session's folder.

```yaml
format:                         # notes, workbooks and briefs
  coursekit-html: default
  coursekit-pdf: default
  coursekit-docx: default
```

```yaml
format:                         # slides
  coursekit-revealjs: default
  coursekit-beamer: default
  coursekit-pptx: default
```

`quarto render` builds every file into `_site/`. The build needs only Quarto,
and LaTeX for the PDF and Beamer files. It never runs Python: anything a
helper script makes, such as a figure or a table from the plan, is made
beforehand and committed, so the build always works from what is in the
folder.

Files and folders whose names start with `_` are left out of the build. They
are pieces that other pages include, such as a session's `_blocks.qmd`.

A new course starts from coursekit's starter course, a complete small course
with its own copy of the kit: coursekit's README says how to make your copy,
and the copy's `getting-started.md` gives the first steps.

## Who does what

A course usually has three kinds of work, which may be one person or several.
Each needs only part of this guide.

- A lecturer writes and revises sessions: a session's `.qmd` files, its code
  in `materials/` and its figures. "Writing a document", "Writing slides" and
  "Checking a course" cover that work, and `plan.py new` starts a new session.
- A module lead owns the plan, `course.yml`: outcomes, days, sessions,
  assessment and timings. They add sources to `references/`, decide when the
  course is ready (`plan.py check --release`), and publish it, as "Planning the
  course", "Sources and their copies" and "Publishing your course" describe.
- A maintainer keeps the tools working: the kit in `_extensions/`, the Python
  requirements and the workflow. To update to a newer coursekit, they copy the
  new kit's folder over the old one, build, and run the checks, with
  coursekit's README and CHANGELOG as their guide.

A course is handed over in two ways. The review and handover pack, on the
downloads page, is the teaching handover: every document as Word, PowerPoint
and PDF, to read and teach from. Its files are exports, and a change made in
them doesn't reach the course. The course's repository, at a tagged release, is
the maintenance handover: the sources, the plan, the kit and the instructions
to build and check it. Change the course there.

## Planning the course

Most authors start by planning the week: the outcomes, the days, the
sessions, and the 15-minute blocks inside each session. In coursekit that
plan is one file, `course.yml`, and everything else follows from it. A
session's entry looks like this:

```yaml
- id: D1-L1
  title: "Root finding: bisection and Newton's method"
  start: "09:30"
  end: "10:30"
  outcomes: [MLO1]
  blocks:
  - learning: "Acquisition: engage"
    do: Meet problems that come down to finding a root
    have: Two root-finding problems from your own field
```

The session's ID says what kind it is: `D1-L1` is day 1's first lecture,
`D1-B1` a lab, `D1-CS1` a case study and `D1-IN` an introduction. Each block
lasts 15 minutes unless it says `blocks: 2`, and carries one of the six
learning types of the ABC learning design: acquisition, discussion, practice,
collaboration, investigation or production. You never type a block's number
or time; they are worked out from the session's start.

A page can quote any single value from the plan, and Quarto fills it in as it
builds: `{{< meta course.hand-in >}}` prints the hand-in rule. Tables and
lists are different, because Quarto cannot loop over the plan, so the helper
`scripts/plan.py` writes them as small files that the pages include: each
session's blocks, the day pages, the timetable, the session and outcomes
maps, the Downloads table, the sidebar's sessions, the learning-type charts,
and the glossary. Run it after changing the plan, and commit what it writes:

```bash
$ python scripts/plan.py
```

Never edit those files by hand; each says at its top that the plan wrote it.
The helper does more than write:

```bash
$ python scripts/plan.py check     # does the plan add up, and is everything current?
$ python scripts/plan.py new D2-L1 # start a session's documents from the plan
$ python scripts/plan.py report    # outcome coverage, and each day's load
$ python scripts/plan.py export    # the plan as an Excel workbook (import reads it back)
```

The check fails if a session's blocks don't fill its time, if two sessions
overlap, if an outcome is developed nowhere or assessed by no criterion, if
the brief's marking table disagrees with the plan, or if any written file is
out of date. A new session starts with `plan.py new`: it writes the session's
documents with their headers, a section for each block, and a *To write* note
in each, which the check counts until they are gone.

If you plan in Excel, `plan.py export` gives you the plan as a workbook, with
a sheet for each part and a drop-down for the learning types, and
`plan.py import` turns your edited workbook back into `course.yml`. Once a
course has a workbook, the check makes sure it still matches the plan; run
`export` again after changing `course.yml`.

### The plan's fields

`course.yml` has one key, `course`, holding the module's details and its
days. The fields a session needs depend on what the course shows: the first
group below is used by every course, the second only by a course with a
module design page, as the sample has. `plan.py check` checks the fields before anything
else: it names each required field that is missing and each value of the wrong
kind, with where it is (`days, entry 3 (day 3), session D3-L1: missing 'end'`).
Fields not in the table are free to add; the Excel workbook keeps them too.

| Field | What it holds |
|---|---|
| `code`, `title` | The module's code and title. The code also names the course's downloads (`ex7001-…`). |
| `outcomes` | The module's learning outcomes, each an `id` (MLO1) and its `text`. `programme-outcomes` works the same way, for the programme. |
| `criteria` | The assessment's marking criteria: each a `name`, a `weight` (the weights add up to 100) and the `outcomes` it assesses. |
| `documents` | The module's own documents (handbook, guide, reading list), each a `title`, its `page`, and its download's `file` name, in the order the downloads page lists them. |
| `days` | Each day: its number (`day`), `title`, `folder`, `question` (its subtitle), `goal` (what students can do by its end) and its `sessions`. |
| `id`, `folder`, `title` | A session's ID (it gives the kind: `D1-L1` a lecture, `D1-B1` a lab, `D1-CS1` a case study, `D1-IN` an introduction), its folder in the day's folder, and its title. |
| `short` | Optional. A short title for the sidebar and the breadcrumbs, such as `Root finding` for "Root finding: bisection and Newton's method": a long title crowds them on a phone. The page's heading, the day page and the timetable keep the full title. |
| `start`, `end` | Its times, `"HH:MM"`, in quotes. |
| `timetable` | Its short label in the timetable, such as `"Lecture: bisection and Newton's method"`. |
| `summary`, `achieve`, `evidence` | One line on what it covers, what students can do by its end, and what they leave with. |
| `outcomes` | The module outcomes it develops. |
| `blocks` | Its 15-minute blocks, in order: each a `learning` type and phase (`"Practice: apply"`), what students `do`, and what they will `have`; `blocks: 2` makes one twice as long. |
| `status` | Optional. `outline` marks a session planned but not yet written: the day page and the downloads say so. |
| `browser`, `notes` | Optional. `browser: true` notes on the day page that it runs Python in the browser; `notes` names a module document that serves as its notes, as the handbook does for the sample's introduction. |
| `prerequisite`, `risk`, `teaching`, `assessment`, `themes` | For the module design's tables: what a session assumes, what is most likely to spoil it, its kind of teaching and assessment, and the curriculum themes it touches (named in the top-level `themes`). |
| `glossary`, `notation` | Optional terms and symbols, each with the session that `introduced` it; the check confirms they appear there. |
| `hand-in`, `when`, `team` and others | Any value a page quotes with `{{< meta course.… >}}`. Add your own freely. |

## Writing a document

Headings start with `#`, on every page, overview pages included. In notes
they are numbered; on the web they sit one level below the page's title (the
kit shifts them, so a section is never as large as the title), as they do in
the PDF and Word. On slides, `#` makes a section slide and `##` a slide.
Ordinary Markdown does the rest: paragraphs, *italic*, **bold**, `inline
code`, links, and bulleted, numbered and nested lists.

### Maths

Maths goes between dollar signs, in LaTeX's notation: `$…$` inside a sentence,
`$$…$$` on a line of its own. A label after the closing `$$` numbers the
equation, and `@` with the label refers to it:

```markdown
The power in the wind is

$$
P = \frac{1}{2} \rho A v^3
$$ {#eq-wind-power}

so a turbine captures a fraction of @eq-wind-power.
```

Every format shows the equation numbered (1) and the reference as
"Equation 1". Two habits keep the maths identical everywhere. Write fractions
with `\frac`, never `\tfrac` or `\dfrac`, which Word and PowerPoint flatten to
"1/2". And write vectors and matrices with `\boldsymbol{F}` rather than
`\mathbf{F}`: Word and PowerPoint always set bold maths in italic, so
`\boldsymbol` is the only form that looks the same in every format.

### Figures and tables

A figure is an image with a caption and a label. Give the file without its
extension, so that each format takes the version it suits best, a sharp PDF
for LaTeX and a PNG for the rest:

```markdown
![The power curve of the example turbine.](figures/power_curve){#fig-power-curve width=70%}

As @fig-power-curve shows, the power levels off above the rated speed.
```

A plotted figure comes from a small Python script beside it, which saves both
files. Run the script after changing it, and commit the images with it; the
build never runs it. To give the figure the documents' font, start the script
as the sample's do:

```python
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib import font_manager

have = {f.name for f in font_manager.fontManager.ttflist}
font = next((f for f in ("Calibri", "Carlito") if f in have), "sans-serif")
plt.rcParams.update({"font.family": font, "font.size": 10})
```

A figure shown on a slide needs larger text than in the notes, because a slide
shrinks it: the sample draws a second version, with `-slides` in its name, at
about one and a half times the notes' font size (15 point rather than 10).

A table is written in Markdown, with its caption and label on a line after
it, starting with a colon. The colons in the second line align each column:

```markdown
| Turbine | Rotor diameter / m | Rated power / kW |
|:--------|-------------------:|-----------------:|
| Example |                  8 |               16 |

: Three turbines, from the example to a large offshore one. {#tbl-turbines}
```

Every format numbers figures and tables and resolves references to them,
"Figure 1" and "Table 1". Word centres the cells of a captioned table
whatever you ask; that is one of the accepted differences.

### Code and commands

A code block is fenced with three backticks and the language's name. Code
that students run should come from its real file, so that the page and the
file can never drift apart. A session's code, tests and data live in a
`materials/` folder inside the session's own folder, and students download all
of the course's code as one zip, which `make_pack.py` makes. Name the file in
the text:

````markdown
These are lines 3 to 8 of `materials/power.py`:

```{.python include="materials/power.py" lines="3-8"}
```
````

Commands typed at a terminal go in a `bash` block (or `powershell` for
Windows), each after a `$` prompt and a space; a line without the prompt is what the
command prints. Where a command differs between systems, give each its own
block, and name the system in the sentence before it. Pseudocode goes in a
plain block, in ASCII (`<-`, `<=`, `eps`), because the PDF's code font has no
Greek letters or arrows.

### Exercises

An exercise is a block with a label starting `exr-` and a title, and its
solution follows in a block of its own:

```markdown
::: {#exr-power-12}
## Power at a higher speed

Find the power of the example turbine at 12 m/s.
:::

::: {.solution}
About 21.3 kW.
:::
```

The notes number it, "Exercise 1 (Power at a higher speed)", and
`@exr-power-12` refers to it.

### Citations

Cite a source by its key: `@laurillard2012` gives "Laurillard (2012)",
`[@laurillard2012]` gives "(Laurillard 2012)", `[@laurillard2012, p. 96]` adds
a page, and `[@laurillard2012; @youngperovic2016]` cites two. The reference
list appears wherever you put this:

```markdown
# References {.unnumbered}

::: {#refs}
:::
```

One trap: `@a [@b]` reads as a single citation of both sources. Write
`@a and [@b]` instead.

Always cite with a key, on slides as in the notes: the check can only see
citations written as `@key`. Each key must have a verified record, as the
next section explains.

## Sources and their copies

A course cites only sources it can prove, so that no reference is invented,
misremembered or stretched. Each source has a folder, `references/<key>/`,
holding its record (`source.json`), a note of what the course cites it for
and where (`notes.md`), and a copy of the source itself in `files/`, which
git never stores. A source may be cited only once it has a link where anyone
can find and download it, a copy has been filed, and every claim made from it
has been checked against that copy. Avoid sources that are hard to obtain, and
print-only books.

Adding a source takes five steps:

1. Find it in the publisher's registry, by its title and authors: Crossref's
   search (<https://search.crossref.org/>) gives its DOI. Never type a DOI or
   page number from memory.
2. Make its record: `python scripts/references.py add 10.1371/journal.pbio.1002128`
   (or `add --isbn …` for a book), with `--key` if you want a different key.
   The record's details come from the registry; check that the title and
   authors it prints are the work you meant, since registries also hold
   reviews and comments about an article, under DOIs of their own. If the source is free to
   read, set its `access` to `open` in `source.json`; otherwise `paywalled`.
3. Download a copy from its link, or from your library, and file it:
   `python scripts/references.py file <key> <path or URL>`. The record notes
   its checksum, size and origin, so that anyone can fetch the same copy.
4. Cite it in your document (`[@key]`), and check what you claim against the
   copy. Then add a row to the source's `notes.md`: the document, what the
   citation supports, where in the source (section, page), and "yes", with
   the date and the copy you checked against.
5. Run `python scripts/references.py bib`, which writes `references.bib` and
   the reading list, and `python scripts/references.py check`, which fails if
   any step is missing. `check --online` also confirms that every link still
   works.

The full contract, with every field of `source.json`, is the course's own
`references/README.md`.

### Blocks inside a document

Each part of a session's notes or workbook opens with a small marker naming
its block, so that readers can follow the plan:

```markdown
::: {.block custom-style="Block marker"}
**Q3 · Practice: apply · 10:00** · Work out how many steps reach a tolerance
:::
```

`scripts/check_blocks.py` checks that every marker still matches the plan,
and that each deck's "This session" slide lists every block.

## Writing slides

Slides come out the same in three quite different programs, and PowerPoint is
the least forgiving of them. These rules keep the three in step, and the
build warns when one is broken:

- A table on a slide has no caption or number, and no maths: PowerPoint drops
  captions and can't open a file with maths in a table. Write symbols as
  text, such as *P* and *ρ*.
- Put nothing after a table on the same slide, or PowerPoint moves it to a
  slide of its own. Text before the table is fine, but a table alone on its
  slide is safest.
- Use at most two columns, as the slide's whole content. PowerPoint drops a
  third, makes the two equally wide, and moves any text above or below them
  to slides of their own.
- Keep code to nine lines of 45 characters, since PowerPoint draws it at the
  size of the text.
- Leave numbers to the notes. On a slide an exercise, equation or figure has
  no label, so name an exercise by its title and refer to an equation or
  figure in words.
- Keep each slide short enough to fit: PowerPoint doesn't shrink text that
  overflows.

Two columns are written like this:

```markdown
:::: {.columns}
::: {.column width="50%"}
Text, a list, or an image.
:::
::: {.column width="50%"}
![](figures/power_curve)
:::
::::
```

## Pages and their downloads

Every page says what it is in its header (`categories`), which the checks
use; the website doesn't show it, since a page's Downloads box shows which
pages have files. An *Overview* (the home page, a week, a day, the downloads
page) is for finding your way, and exists only on the web. A
*Document*, *Lab* or *Case study* has numbered sections and a Downloads box
in its margin, listing its PDF and Word files, and the course's code if it
uses any. A *Lecture* also lists its slides there, as web slides, PDF and
PowerPoint. A phone shows no margin, so there the downloads page, in the
sidebar, is the way to every file. `plan.py new` writes these headers for you; to see one by hand,
look at any of the sample's pages. After a build, `scripts/check_pages.py`
checks every page against its type and every download link.

## Things for one format only

The teaching content must be the same in every format, but an extra that only
one format can use may appear there alone:

```markdown
::: {.content-visible when-format="html"}
...
:::
```

The commonest is Python that runs in the browser. Add the `quarto-live`
extension to the course once (`quarto add r-wasm/quarto-live`), turn it on in
the document's header, and write the cell as `{.python .pyodide}`:

```yaml
format:
  coursekit-html:
    ojs-engine: true
    filters: [live]
```

````markdown
```{.python .pyodide include="materials/roots.py" autorun="true"}
```
````

The web page shows an editor with a *Run Code* button, and the PDF and Word
files show the same code. Always write `{.python .pyodide}`, never
`{pyodide}`, which would make the build run Python. Cells on a page share one
Python session, so give `autorun="true"` to cells that only load code.
Python takes about ten seconds to start in a browser.

## Checking a course

Each course comes with its checks, in `scripts/`. Run the first three
whenever you change the plan or a session, and the rest after a build:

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

Each problem they report says what to do about it. A course with code or
saved outputs may add checks of its own; the sample, for instance, also runs
its labs' tests and confirms that every output a document shows still comes
from its code (see its README).

## Accessibility

Several formats of the same material are themselves an accessibility feature:
a reader who can't use one can take another, with the same content and the
same numbers. Some of the rest is checked for you, and some only a person can
check.

What is checked or measured:

- Every image on the website has a description: `check_pages.py` fails on
  one without (write `fig-alt="..."`, or a caption).
- The plain style's colours pass WCAG AA on white: text 15.4:1, headings
  4.8:1, links 4.5:1. A style of your own should be measured too; the
  example university's gold accent, at 2.7:1, is fine for decoration but not
  for text.
- Every live cell has a printed equivalent: the PDF and Word versions show
  the same code, and the same code is in the course's code download, to run
  on any computer.

Before you teach a course, check by hand, on a few representative pages:

1. The keyboard alone reaches every link, menu, tab and *Run Code* button,
   in a sensible order, and shows where it is.
2. A screen reader (Narrator on Windows, VoiceOver on a Mac) reads the
   headings, the equations and the figures' descriptions in order.
3. At 200% zoom the web page still reads without scrolling sideways.
4. Each lab's exercises can be done without the browser's live cells, from
   the code download.

Known limits: the PDFs that LaTeX makes are not tagged (they carry no
structure for a screen reader), so a screen reader gets less from them than
from the web page or the Word file. The live cells' code editor has not yet
been tried with a screen reader, and may well be harder to use than the rest
of the page. For both, point readers to the web page, the Word file or the
code download.

## Publishing your course

A course comes with a GitHub workflow, `.github/workflows/publish.yml`, which
checks the course, builds it, and can publish its website on GitHub Pages.
It runs on every push to the branch called `main` (and when you start it by
hand), so make sure that is your branch's name. Setting it up takes a few
minutes.

First, put the course under git, on a `main` branch, and give its repository
a front page: GitHub shows its `README.md`, so write a few lines saying what
the course is (in place of coursekit's own, if your copy came with it).

```bash
$ git init -b main
$ git add .
$ git commit -m "The course's first version"
```

The course's `.gitignore` keeps the build, the Python environment and the
filed copies of sources out of git. Then:

1. Make a GitHub repository for the course, and push the course to it. On
   every push, the workflow runs the checks and builds the course; the built
   website can be downloaded from the run's page, under *Artifacts*, so you
   can look at it before anything is published. A pull request gets a quicker
   run, the checks and the website alone, so a colleague's change can be
   previewed before it is merged.
2. To publish, open the repository's *Settings*. Under *Pages*, set the source
   to *GitHub Actions*. Under *Secrets and variables*, *Actions*, *Variables*,
   add a variable `PAGES` with the value `true`.
3. Run the workflow again, so that it publishes: in the *Actions* tab, choose
   the workflow and *Run workflow* (or push any change). The site appears at
   `https://<user>.github.io/<repository>/`.
4. From then on, every push to `main` checks, builds and republishes it.
   Publishing a release on GitHub also attaches the course's handover pack to
   that release.

With the GitHub command-line tool, steps 1 to 3 are:

```bash
$ gh repo create <user>/<repository> --public --source . --push
$ gh api -X POST repos/<user>/<repository>/pages -f build_type=workflow
$ gh variable set PAGES --body true
$ gh workflow run publish.yml
```

A GitHub Pages site is public, whatever the repository's own visibility, and
on a free account Pages needs a public repository, as above. So read through
the course before publishing it, for names, personal details and anything
else that should not be on the open web. A private repository still runs the
checks and builds, and keeps the website as a download.

## Style

Write for a person reading carefully, not for a search engine. Open every
section with a sentence that says what it is about, before any table or list.
Explain in short paragraphs; keep lists for things that really are a list,
such as steps or rules. Use bold sparingly, for a term at the point where it
is defined, or a warning that must not be missed, and not as a label at the
start of every bullet.

Files and folders are named in lower case, with hyphens between words
(`module-design.qmd`, `writing-guide.md`). Only the names that tools look
for are in capitals: `README.md`, `AGENTS.md` and `CLAUDE.md`, and the
tracking tool's own files.

## Differences you will see

A few small differences between the formats are expected, such as Word
setting an equation's number beside it rather than at the margin. They are
listed, with their reasons, in [the styles guide](../styles/README.md#accepted-differences).
