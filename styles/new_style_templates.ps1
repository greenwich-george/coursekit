# Make a style's Word and PowerPoint templates, by editing Pandoc's defaults
# in Word and PowerPoint themselves (through Office's automation interface),
# as a person would in the Styles pane and the slide master. Windows, Office.
#
# Use it to start a new style from a set of colours (and optionally a logo);
# then adjust the saved templates by hand in Word and PowerPoint if needed.
# The templates (styles/<style>/reference.docx, reference.pptx) are the source
# of the style: this script is only a quick way to make a first version.
#
#   powershell -File scripts/new_style_templates.ps1 <project folder> <style> `
#       <text colour> <heading colour> <accent colour> <link colour> `
#       [<logo> <emblem>] [-Second <second colour>]
#   e.g. ... C:\...\my-course example-university "#212529" "#1F3A5F" `
#            "#1F3A5F" "#1F5FA8" logo.png emblem.png -Second "#C99700"
#
# What it sets, to match the other formats:
#   Both: the theme (Design in Word and PowerPoint): Calibri for headings and
#     text; colours text, heading ("Text 2"), links, and the accents: the
#     style's accent, its second colour (the link colour if none is given),
#     then the website's green, red, yellow and orange (decision DEC-0036).
#   Word: Calibri (Carlito elsewhere matches it), text and heading colours,
#     11 pt text, bold headings, a centred title and regular subtitle,
#     centred upright 10 pt captions,
#     A4 with 25 mm margins, a page number at the foot, the logo at the top
#     right of every page.
#   PowerPoint: bold left-aligned titles, Word's bullets for nested lists at
#     full size, 10 pt between paragraphs in
#     the body, a centred title slide with an ink subtitle just below the
#     title, section titles not
#     in capitals, the emblem at the bottom right of every slide.
param($Project, $Style, $Ink, $Heading, $Accent, $Link, $Logo = "", $Emblem = "", $Second = "")

function RGBInt($hex) {  # "#1F3A5F" -> Office colour (R + G*256 + B*65536)
  $h = $hex.TrimStart('#')
  [Convert]::ToInt32($h.Substring(0,2),16) + 256 * [Convert]::ToInt32($h.Substring(2,2),16) + 65536 * [Convert]::ToInt32($h.Substring(4,2),16)
}
$dir = Join-Path $Project "styles\$Style"
if (-not $Second) { $Second = $Link }

# the theme, the same in Word and PowerPoint (msoThemeColorSchemeIndex:
# 1 text, 3 "Text 2", 5-10 accents 1-6, 11 links)
function Set-Theme($theme) {
  $theme.ThemeFontScheme.MajorFont.Item(1).Name = "Calibri"
  $theme.ThemeFontScheme.MinorFont.Item(1).Name = "Calibri"
  $cs = $theme.ThemeColorScheme
  $cs.Colors(1).RGB = RGBInt $Ink
  $cs.Colors(3).RGB = RGBInt $Heading
  $accents = $Accent, $Second, "#198754", "#DC3545", "#FFC107", "#FD7E14"
  for ($i = 0; $i -lt 6; $i++) { $cs.Colors(5 + $i).RGB = RGBInt $accents[$i] }
  $cs.Colors(11).RGB = RGBInt $Link
}

# ---------------------------------------------------------------- Word
$docx = Join-Path $dir "reference.docx"
$base = Join-Path $Project "templates\pandoc-default.docx"
if (Test-Path $base) { Copy-Item $base $docx -Force }
else { & quarto pandoc -o $docx --print-default-data-file reference.docx }   # Pandoc's own default
$w = New-Object -ComObject Word.Application
$w.DisplayAlerts = 0   # no dialogs: an invisible one would hang the script
try {
  $d = $w.Documents.Open($docx)
  Set-Theme $d.DocumentTheme
  foreach ($name in "Normal", "Body Text", "First Paragraph", "Compact", "Title", "Subtitle",
                    "Heading 1", "Heading 2", "Heading 3", "Heading 4") {
    try { $s = $d.Styles.Item($name) } catch { continue }
    $s.Font.Name = "Calibri"
    $s.Font.Color = RGBInt $Ink
  }
  $d.Styles.Item("Normal").Font.Size = 11
  $d.Styles.Item("Body Text").Font.Size = 11
  foreach ($name in "Title", "Heading 1", "Heading 2", "Heading 3", "Heading 4") {
    $s = $d.Styles.Item($name); $s.Font.Bold = $true; $s.Font.Color = RGBInt $Heading
  }
  $t = $d.Styles.Item("Title"); $t.Font.Size = 22; $t.ParagraphFormat.Alignment = 1   # centred
  $st = $d.Styles.Item("Subtitle"); $st.Font.Size = 13; $st.Font.Bold = $false
  $st.Font.Spacing = 0; $st.ParagraphFormat.Alignment = 1
  $d.Styles.Item("Hyperlink").Font.Color = RGBInt $Link
  # captions of figures and tables: centred, upright, 10 pt, as the others
  $c = $d.Styles.Item("Image Caption"); $c.Font.Italic = $false; $c.Font.Size = 10
  $c.ParagraphFormat.Alignment = 1
  # block markers (a session's 15-minute blocks): small and grey, kept with what follows
  $m = $d.Styles.Add("Block marker", 1); $m.BaseStyle = "Normal"; $m.Font.Size = 9; $m.Font.Color = 5592405
  $m.ParagraphFormat.SpaceAfter = 6; $m.ParagraphFormat.KeepWithNext = -1
  # the reference list with a hanging indent, as the PDF and the web page
  $b = $d.Styles.Item("Bibliography"); $b.ParagraphFormat.LeftIndent = 18; $b.ParagraphFormat.FirstLineIndent = -18
  # tables centred on the page, as the PDF and the web page
  $d.Styles.Item("Table").Table.Alignment = 1
  # a table's rows kept together, so a short table never splits after its header
  $d.Styles.Item("Table").ParagraphFormat.KeepWithNext = -1
  # A4, 25 mm margins, a page number at the foot, as the PDF
  $d.PageSetup.PaperSize = 7
  foreach ($m in "TopMargin", "BottomMargin", "LeftMargin", "RightMargin") { $d.PageSetup.$m = 70.87 }
  $null = $d.Sections.Item(1).Footers.Item(1).PageNumbers.Add(1, $true)
  if ($Logo) {  # the logo at the top right of every page, as the PDF
    $hr = $d.Sections.Item(1).Headers.Item(1).Range
    $pic = $hr.InlineShapes.AddPicture((Join-Path $dir $Logo))
    $pic.LockAspectRatio = -1; $pic.Height = 25.5
    $hr.ParagraphFormat.Alignment = 2
  }
  $d.Save(); $d.Close()
} finally { $w.Quit() }

# ---------------------------------------------------------------- PowerPoint
$pptx = Join-Path $dir "reference.pptx"
$base = Join-Path $Project "templates\pandoc-default.pptx"
if (Test-Path $base) { Copy-Item $base $pptx -Force }
else { & quarto pandoc -o $pptx --print-default-data-file reference.pptx }   # Pandoc's own default
$p = New-Object -ComObject PowerPoint.Application
$p.DisplayAlerts = 1   # ppAlertsNone: no dialogs
try {
  $pres = $p.Presentations.Open($pptx, $false, $false, $false)
  $m = $pres.SlideMaster
  Set-Theme $m.Theme
  foreach ($sh in $m.Shapes) {
    if ($sh.Type -ne 14) { continue }    # placeholders only
    switch ($sh.PlaceholderFormat.Type) {
      1 { $r = $sh.TextFrame.TextRange       # title: left, bold, heading colour
          $r.ParagraphFormat.Alignment = 1; $r.Font.Bold = -1; $r.Font.Color.RGB = RGBInt $Heading }
      2 { $sh.TextFrame2.AutoSize = 2         # body: shrink on overflow, which PowerPoint
                                            # applies only when editing (decision DEC-0024, in tracking/decisions/)
          $pf = $sh.TextFrame.TextRange.ParagraphFormat
          $pf.LineRuleBefore = 0                # 10 points, not 10 lines (the default unit)
          $pf.SpaceBefore = 10 }
    }
  }
  # nested lists: Word's bullets ("o", then a small square) and no smaller
  # text, as the other formats (decision DEC-0041, in tracking/decisions/). TextStyles 3 is the body's.
  $levels = $m.TextStyles.Item(3).Levels
  $b = $levels.Item(2).ParagraphFormat.Bullet; $b.Font.Name = "Courier New"; $b.Character = 111
  $b = $levels.Item(3).ParagraphFormat.Bullet; $b.Font.Name = "Wingdings"; $b.Character = 167
  foreach ($i in 2, 3) { $levels.Item($i).Font.Size = $levels.Item(1).Font.Size }
  # the title slide: title centred, subtitle in ink (Pandoc's is grey), just
  # below the title (Pandoc's sits far below)
  $layout = $pres.SlideMaster.CustomLayouts.Item(1)
  $title = $null; $subtitle = $null
  foreach ($sh in $layout.Shapes) {
    if ($sh.Type -ne 14) { continue }
    if ($sh.PlaceholderFormat.Type -eq 3) { $title = $sh }
    if ($sh.PlaceholderFormat.Type -eq 4) { $subtitle = $sh }
  }
  $title.TextFrame.TextRange.ParagraphFormat.Alignment = 2
  $title.TextFrame.VerticalAnchor = 4                       # text at the bottom of its box
  $subtitle.TextFrame.TextRange.Font.Color.RGB = RGBInt $Ink
  $subtitle.TextFrame.VerticalAnchor = 1                    # text at the top of its box
  $subtitle.Top = $title.Top + $title.Height + 4
  # section slides: the title as written (not in capitals), large, in the
  # middle of the slide, as the HTML slides and Beamer
  $H = $pres.PageSetup.SlideHeight
  foreach ($sh in $pres.SlideMaster.CustomLayouts.Item(3).Shapes) {
    if ($sh.Type -eq 14 -and $sh.PlaceholderFormat.Type -eq 1) {
      $sh.TextFrame2.TextRange.Font.Allcaps = 0
      $r = $sh.TextFrame.TextRange
      $r.Font.Color.RGB = RGBInt $Heading; $r.Font.Size = 44; $r.Font.Bold = -1
      $sh.TextFrame.VerticalAnchor = 3     # middle
      $sh.Top = ($H - $sh.Height) / 2
    }
  }
  if ($Emblem) {  # the emblem at the bottom right of every slide, as Beamer
    $W = $pres.PageSetup.SlideWidth; $H = $pres.PageSetup.SlideHeight
    $pic = $m.Shapes.AddPicture((Join-Path $dir $Emblem), 0, -1, 0, 0)
    $pic.LockAspectRatio = -1; $pic.Height = $H * 0.075
    $pic.Left = $W - $pic.Width - 12; $pic.Top = $H - $pic.Height - 10
  }
  $pres.Saved = 0   # a theme change alone does not count as unsaved
  $pres.Save(); $pres.Close()
} finally { $p.Quit() }
"made $docx and $pptx"
