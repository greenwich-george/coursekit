# Changelog

Each release of coursekit is listed here, newest first.

## 0.2.0

The website is simpler and works on phones, the formats agree on heading
sizes, and the plan and reference checks are stricter.

- The website reads like a book: no top bar, the sidebar is the course's table
  of contents with its title and the search at the top, and the breadcrumbs
  stay. On a phone that leaves one row at the top, with only the current page
  in the breadcrumbs.
- A session may have a `short` title in `course.yml`, used for the sidebar and
  the breadcrumbs.
- On phones, wide tables and long equations scroll in their own box instead of
  making the page wider than the screen, and reference links (DOIs) wrap. A
  phone shows no per-page downloads; the Downloads page lists every file.
- On the web, a page's sections sit one level below its title, as in the PDF
  and Word; every page writes its sections as `#`. In the PDF and Word,
  first-level sections are 18 pt under a 22 pt title, the web's proportion.
- Page types (Overview, Document, Lecture, …) are no longer shown as tags; the
  checks still use them.
- `references.py check` requires what each kind of source needs, and with
  `--online` compares every field with the registry, unless a record excuses
  one on purpose (`differs_from_registry`).
- `plan.py check` checks the plan against its contract first: a missing field
  or a value of the wrong kind is named, with where it is, instead of a crash.
- A course made with `quarto use template` gets copies of `.gitignore` and the
  workflow in `scripts/repo/`, and `plan.py check` says how to put them back.
- The writing guide says who does what (lecturer, module lead, maintainer) and
  how a course is handed over; the handover pack's read-me says the same and
  names the coursekit version.
- The docs name the kit's folder on both routes (`_extensions/coursekit/`, or
  `_extensions/greenwich-george/coursekit/` from `quarto use template`).
- The plan's charts change only when the plan does.

## 0.1.0

The first public release. A course is written once in Markdown and built by
Quarto into a web page, HTML slides, a PDF, Beamer slides, Word and
PowerPoint, which agree in content and look alike. It includes:

- the kit, a Quarto extension, with a plain default look and a way to add a
  university's;
- a starter course, with a plan in `course.yml` from which helper scripts
  write the timetable, each session's blocks and the day pages, start new
  sessions, and check timing and alignment, with an Excel workbook as an
  alternative way to edit the plan (custom fields included, and every export
  proven to import back unchanged); the sidebar's weeks, days and sessions
  also come from the plan, for a course of any number of weeks;
- a release check, `plan.py check --release`, which fails on sessions still
  left as outlines and on placeholders not yet written;
- code shown in the documents straight from the files students run, by
  marked part (`snippet="name"`) so that it survives edits;
- page types (overview, document, lecture), each page's downloads, and a
  downloads page with a handover pack;
- references that must be proven: every cited source has a link, a filed
  copy and checked claims;
- checks that every page offers its downloads and every image has a
  description;
- a GitHub workflow that checks the course, builds it and publishes its
  website, with a quicker preview for pull requests.
