# Changelog

Each release of coursekit is listed here, newest first.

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
