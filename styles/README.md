# Styles

A style is everything about a course's look, in one folder. The documents never change; only the style does.

The kit (`_extensions/coursekit/`, a Quarto extension) gives every format its settings, and the plain style's templates and LaTeX colours. A style changes only what differs: its brand, its Word and PowerPoint templates, its LaTeX colours and logo. It is set by the course, on top of the kit, through a Quarto profile.

| Style | Used |
|---|---|
| `plain/` | **the default**: `quarto render` builds with it, into `_site/`. It holds only its brand (`brand.yml`); its templates and LaTeX colours are the kit's defaults |
| `example-university/` | optional, an invented university's colours and logo: `quarto render --profile example-university`, into `_site-example-university/` |

## What a style folder holds

A style is a folder of files, one for each format's look:

| File | For | How to change it |
|---|---|---|
| `brand.yml` | the website and the HTML slides: colours, fonts, logo | edit the file ([Quarto brand.yml](https://quarto.org/docs/authoring/brand.html)) |
| `reference.docx` | Word: styles, page size, header and footer | open it in Word, change the styles (Home → Styles), the header and footer, save |
| `reference.pptx` | PowerPoint: theme colours and fonts, slide master and layouts | open it in PowerPoint, View → Slide Master, change, save |
| `latex.tex` | the PDF: colours, if they differ from the kit's defaults in `common.tex`, and a logo | a few lines of LaTeX |
| `beamer.tex` | Beamer: colours, if they differ from the kit's defaults in `common-beamer.tex` | a few lines of LaTeX |
| `logo.png`, `emblem.png` | optional: the logo (pages) and a small emblem (slides) | any image (example-university's were drawn by its `make_logo.py`, which needs Pillow: `pip install pillow`) |

The plain style has only `brand.yml`: its templates, and its PDF and Beamer colours, are the kit's defaults.

*Shared by every style, in the kit* (`_extensions/coursekit/`):

- `_extension.yml`: every format's settings (fonts, page, slide size and level, figure placement);
- `common.tex`: the PDF's default colours (named `ink`, `heading`, `link`), title layout and heading numbers;
- `common-beamer.tex`: Beamer's default colours (`ink`, `heading`, `accent`, `link`), titles, bullets and section slides;
- `common.css`: the website's and HTML slides' font, title layout and heading numbers;
- `reference.docx`, `reference.pptx`: the default (plain) Word and PowerPoint templates;
- `include-code.lua`, `slides-check.lua`, `print-links.lua`, `table-cells.lua`: code from real files; the slide check; links to the course's pages as text outside the web; table cells set alike.

*Also shared, outside the kit:* `styles/matplotlibrc`, a Matplotlib settings file that gives figures the documents' font (Calibri, or Carlito); a figure script loads it with `matplotlib.rc_file("styles/matplotlibrc")`.

*The fonts are the same in every style:*

- text:
  - Calibri in Word and PowerPoint;
  - Carlito, its free metric twin, in LaTeX;
  - on the website, Calibri from the reader's own computer, falling back to Carlito, then any sans-serif. Nothing is downloaded.
- code (DEC-0040):
  - Consolas in Word, PowerPoint and on the website (from the reader's computer);
  - Inconsolata, its free stand-in, in LaTeX.

Why each choice was made is recorded, as decisions, in coursekit's development repository.

## Adding a style, such as a university's

A new style starts as a copy of the example university's, then takes on its
own colours, logo and templates:

1. Copy `styles/example-university/` to `styles/<name>/`.
2. Colours and logo:
   - replace `logo.png` and `emblem.png`;
   - change the colours in `brand.yml`, `latex.tex` and `beamer.tex` (see "Changing a colour" below).
3. The Word and PowerPoint templates:
   - either edit the copied ones in Word and PowerPoint;
   - or make new ones from the colours, then adjust them by hand if needed:

     ```powershell
     powershell -File styles/new_style_templates.ps1 <project folder> <name> `
         "<text>" "<headings>" "<accent>" "<links>" logo.png emblem.png -Second "<second>"
     ```

   - if the university has its own Word and PowerPoint templates, start from those instead. Pandoc uses their styles (Title, Heading 1, …) and their slide layouts.
4. The profile: copy `_quarto-example-university.yml` to `_quarto-<name>.yml`, and change the folder names in it and in `latex.tex`'s `\graphicspath` line.
5. Build and check: `quarto render --profile <name>`, then look at each format's output in `_site-<name>/`.

## What every style template must have

The target for editing a template by hand, and for `styles/new_style_templates.ps1`. It was written from the script's settings. The two styles' themes and list levels were checked against it; their other entries were not checked one by one (unverified).

*`reference.docx` (Word):*

- theme (Design): Calibri for headings and text; colours as in "Changing a colour" below (DEC-0036);
- styles:
  - Normal and Body Text: Calibri 11 pt, in the text colour;
  - Title: 22 pt, bold, centred, in the heading colour;
  - Subtitle: 13 pt, regular, centred;
  - Heading 1 to 4: bold, in the heading colour;
  - Hyperlink: the link colour;
  - Verbatim Char: Consolas;
  - Image Caption: 10 pt, upright (not italic), centred;
  - Bibliography: a hanging indent of 18 pt;
  - Block marker: 9 pt, grey, kept with the next paragraph (a session's 15-minute blocks);
  - Table (a table style): tables centred, a rule under the header row, paragraphs kept with the next (so short tables don't split);
- page: A4, 25 mm margins, a page number at the foot; the logo at the top right, if the style has one.

*`reference.pptx` (PowerPoint):*

- theme (Design → Variants): Calibri for headings and text; colours as in "Changing a colour";
- slide master:
  - titles left-aligned, bold, in the heading colour;
  - body: 10 pt before each paragraph;
  - lists (DEC-0041): level 1 •; level 2 "o" (Courier New); level 3 a small square (Wingdings); all at level 1's size;
  - the emblem at the bottom right, if the style has one;
- title slide layout: title centred and bold, subtitle in the text colour just below it;
- section layout: the title as written (not in capitals), 44 pt, bold, in the middle of the slide.

## Changing a colour

A colour lives in up to five places. Change it in each:

| Place | Where the colour is | Plain style |
|---|---|---|
| `brand.yml` | `color: palette` | yes |
| `latex.tex` | `\definecolor{ink}`, `{heading}`, `{link}` | no file: the kit's defaults in `common.tex` |
| `beamer.tex` | `\definecolor{ink}`, `{heading}`, `{accent}`, `{link}` | no file: the kit's defaults in `common-beamer.tex` |
| `reference.docx` | in Word: the styles' font colours (Normal, Title, Heading 1 to 4, Hyperlink), and the theme (Design → Colors → Customize) | the kit's |
| `reference.pptx` | in PowerPoint: the theme (Design → Variants → Colors → Customize), and the slide master's title colours | the kit's |

The theme's colours follow one rule in every style (DEC-0036): text, "Text 2" (headings), links, accent 1 (the style's accent), accent 2 (its second colour, or its link colour), then the website's green, red, yellow and orange.

Changing the plain style's PDF or Beamer colours, or its templates, changes the kit's defaults (in `_extensions/coursekit/`): every style that does not set its own follows them.

## Two Quarto behaviours to know

Two things Quarto does can surprise you when working on a style:

- A profile adds to lists rather than replacing them. `include-in-header` in `_quarto-<style>.yml` is added after the kit's, so the kit's files are always loaded first and a style's own file comes after. A style therefore only redefines what differs; other settings (a template, a logo) replace the kit's.
- A document must be listed under `project: render` in `_quarto.yml`. Rendered on its own, an unlisted document cannot find the kit, and Quarto stops: "Unable to read the extension 'coursekit'". Add each new document to the list.

## Accepted differences

The six formats agree in content: the same text, order and numbers, with nothing lost. Their look matches too, except in the places below. Each was accepted because matching it would need code, a font installed on every reader's computer, or the loss of a useful feature (the rules: DEC-0024, DEC-0026, DEC-0044). Check this list before reporting a difference as a fault, and add to it when a step accepts a new one.

The last column names the decision behind each difference. Decisions are short records, numbered DEC-0001 onwards, kept in coursekit's development repository; each gives the reasoning in full and the options that were tried.

| Element | The difference | Why accepted | Decision |
|---|---|---|---|
| Interface | Each medium keeps its own aids: the website's sidebar, contents list, search and "Other formats" links; the HTML slides' menu button and progress bar. The PDF, Word, Beamer and PowerPoint have none. | Useful features are not removed for a uniform look | DEC-0026, DEC-0044 |
| Slide titles | A little more space under them in Beamer and PowerPoint than on the HTML slides | Minor | DEC-0026 |
| Headings | Word and the PDF use the same sizes (18, 16, 14 pt, under a 22 pt title), in the web page's proportions; the PDF leaves a little more space around them | Minor | DEC-0026, DEC-0050, DEC-0073 |
| Subtitle (university style) | Navy in Word and the PDF, ink on the web | Minor | DEC-0026 |
| Links | Underlined on the web page and in PowerPoint, not elsewhere | The underline helps readers on screen; PowerPoint always underlines | DEC-0042, DEC-0044 |
| Inline code | A light grey background on the web page only | It marks code on screen | DEC-0040, DEC-0044 |
| Code font | Consolas in Word, PowerPoint and on the web; Inconsolata, a little wider, in the PDF and Beamer | Consolas is not free; Inconsolata is its free stand-in | DEC-0040 |
| Lists | A bullet inside a numbered item is "•" in the PDF, "o" elsewhere | LaTeX counts only bulleted levels; matching needs code | DEC-0041 |
| Lists in Word | A slightly wider indent; two lists in a row run together | Minor | DEC-0042 |
| Maths typeface | Latin Modern in the PDF, Beamer and on the web; Cambria Math in Word and PowerPoint | Matching needs a font installed everywhere, or the loss of LaTeX's look | DEC-0043 |
| Maths in PowerPoint | No space around × inside an aligned derivation; long inline equations wrap at a different point; a displayed equation sits close under the text above it | PowerPoint's own equation layout | DEC-0043 (spacing under equations: seen in step 3's review images) |
| Words inside maths (`\text`) | MathJax's serif on the web, the text font elsewhere | The web page and HTML slides use two MathJax versions; configuring both needs script code | DEC-0045 |
| Equation numbers | At the right margin in the PDF, Beamer and HTML; just after the equation in Word and PowerPoint | Right-aligning them in Office needs code (about a day for Word, more for PowerPoint) | DEC-0045 |
| References | The whole "Equation 1" is a link on the web, the HTML slides and in Word; only the number in the PDF and Beamer; no link in PowerPoint | References stay links where a format allows | DEC-0044, DEC-0045 |
| Numbering across files | Only the notes number exercises, equations and figures; slides name them in words | Slides and notes are separate documents and would each count from 1; a rule for authors, checked by the build | DEC-0053, ISSUE-0018 |
| Figure captions in Word | Left-aligned; centred in the other five formats | Quarto writes "left" into each Word caption; no setting changes it | DEC-0047 |
| Figure captions in PowerPoint | At the text's size, not a little smaller | PowerPoint puts the caption in the slide's main text area, which sets the body text's size | DEC-0047 |
| Table captions in Word | Left-aligned, as for figures | Quarto writes the alignment into each caption | DEC-0048 |
| Columns of captioned tables in Word | Every cell is centred, so a right-aligned column of numbers is not; uncaptioned tables keep their alignment | Quarto's table around a numbered float writes "center" into each cell after the column's own alignment (its code calls it "likely a bug"); no setting changes it | DEC-0049 |
| Table rules in Word | Only the rule under the header; the PDF, Beamer and the HTML pages also draw rules above and below | Word's figure captions sit in a one-cell table of the same style, so rules above and below would frame every figure | DEC-0048 |
| Tables in PowerPoint | Office's built-in table style: a filled header, shaded rows, full width, smaller text | Pandoc always picks that style; changing it means writing the template's XML by hand, which PowerPoint's own tools cannot do | DEC-0048 |
| Code on slides in PowerPoint | A little larger than on the HTML slides and in Beamer, indented, and with no grey background | Pandoc draws code at the slide's text size, in the body's text area; nothing in Quarto or Pandoc sets its size or background | DEC-0052 |
| Long lines of code | Wrapped at a space and marked ↪ in the PDF and Beamer; wrapped anywhere in Word; the web page's column is wider | Each format's own way of wrapping | DEC-0052 |
| Exercises in the PDF | The title, in brackets after the number, is in regular weight and followed by a full stop; bold and without the stop elsewhere | LaTeX's theorem style sets both; changing it means redefining the style (code) | DEC-0053 |
| Line spacing on the web page | Lines are set further apart than in the PDF and Word | The web's usual reading spacing; minor | DEC-0053 |
| Page breaks after a lead-in | A line introducing a list or an equation ("A bulleted list:") can end a page in the PDF and Word, with its list or equation on the next | Keeping them together needs code in LaTeX | DEC-0053 |
| Title and section slides | The title's and section titles' size and height differ a little between the HTML slides, Beamer and PowerPoint | Each slide format's own title layout, matched only broadly (step 0) | DEC-0026, DEC-0053 |
| Citations | Links to the reference list on the web page and the HTML slides; plain text in the PDF, Word and the slide formats | References stay links where a format allows | DEC-0044, DEC-0055 |
| Slide columns in PowerPoint | Always two equal columns, whatever widths are asked for | Pandoc puts columns in the layout's two equal content areas | DEC-0056 |
| Download links on the web page | Read "PDF (coursekit)" and "MS Word (coursekit)" | Quarto always adds the name of the extension a format comes from | DEC-0059 |
| Reference list in PowerPoint | No hanging indent | PowerPoint's text area sets the indent; nothing in Quarto or Pandoc changes it | DEC-0055 |
| Images without a caption in PowerPoint | Centred, and drawn larger than the width asked for; left-aligned at that width elsewhere | PowerPoint fits a lone picture to its layout | DEC-0047 |
