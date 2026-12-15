# coursekit

coursekit lets you write course materials once, in Markdown, and build them
with [Quarto](https://quarto.org) into six formats that read and look the
same: a web page and HTML slides for your course's website, a PDF and Beamer
slides, and Word and PowerPoint files that a colleague can edit without any
of these tools.

This repository is a complete small course to start from. It comes with the
kit itself (in `_extensions/`), a plan for the course in one file
(`course.yml`), helper scripts that write the timetable and other tables from
that plan and check that everything adds up, and a workflow that publishes
the course's website on GitHub Pages. To see what a finished course looks
like, visit the sample course:
<https://greenwich-george.github.io/coursekit-sample/>.

## Start a course

The easiest way is GitHub's *Use this template* button, at the top of this
page: it makes a new repository for your course with everything in it. Or,
with Quarto:

```bash
$ quarto use template greenwich-george/coursekit
```

That route leaves out `.gitignore`, the `.github/` workflow folder, this README
and the LICENSE. The course keeps copies of the first two in `scripts/repo/`,
and `python scripts/plan.py check` gives the commands to put them back. Then
follow
[getting-started.md](getting-started.md), which takes you through building the
course, making it your own, checking it and publishing it.

You need Quarto, and TinyTeX for the PDF and Beamer files
(`quarto install tinytex`). The helper scripts need Python 3.11 or newer,
with the packages in `requirements.txt`; the build itself never does.

## Learn more

- [The writing guide](docs/writing-guide.md): planning a course, and writing
  its notes, slides, workbooks and other documents.
- [Styles](styles/README.md): giving the outputs a university's look.
- [ROADMAP.md](ROADMAP.md): what is planned next, and what is knowingly
  unfinished; [CHANGELOG.md](CHANGELOG.md): what each release changed.

## Licence

MIT: see [LICENSE](LICENSE). A copy of it is inside the kit's own folder,
`_extensions/coursekit/` here (`_extensions/greenwich-george/coursekit/` in a
course made with `quarto use template`), so that the notice stays with the kit
in every course made from it: keep it there. The kit's Word and PowerPoint templates began as
Pandoc's default reference documents, edited for coursekit's look. If you use
coursekit in teaching or research, [CITATION.cff](CITATION.cff) says how to
cite it.
