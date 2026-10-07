# Format RELIV FYP DOCX per IIUI DSE handbook (streamlined Word automation)
param(
    [string]$InputDoc = (Join-Path $PSScriptRoot "RELIV_FYP_REPORT.docx"),
    [string]$OutputDoc = (Join-Path $PSScriptRoot "Reliv_AI driven Health Assistant_FYP_Final_Doc.docx"),
    [string]$ProjectTitle = "Reliv - AI Driven Health Assistant"
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path $InputDoc)) { throw "Missing input: $InputDoc" }

Copy-Item -Force $InputDoc $OutputDoc

$word = New-Object -ComObject Word.Application
$word.Visible = $false
$word.DisplayAlerts = 0
$word.ScreenUpdating = $false

$wdAlignCenter = 1
$wdAlignRight = 2
$wdAlignJustify = 3
$wdLineSpace1pt5 = 1
$wdSectionBreakNextPage = 2
$wdHeaderFooterPrimary = 1
$wdHeaderFooterFirstPage = 2
$wdFieldPage = 33
$wdCollapseEnd = 0
$wdFormatXMLDocument = 12

function Style-Font {
    param($Font, [int]$Size = 12, [switch]$Bold, [switch]$Italic)
    $Font.Name = "Times New Roman"
    $Font.Size = $Size
    $Font.Bold = [bool]$Bold
    $Font.Italic = [bool]$Italic
}

function Style-Range {
    param($Range, [int]$Size = 12, [switch]$Bold, [switch]$Italic, [int]$Align = $wdAlignJustify)
    Style-Font $Range.Font -Size $Size -Bold:$Bold -Italic:$Italic
    $Range.ParagraphFormat.Alignment = $Align
    $Range.ParagraphFormat.LineSpacingRule = $wdLineSpace1pt5
    $Range.ParagraphFormat.LineSpacing = 18
    $Range.ParagraphFormat.SpaceBefore = 6
    $Range.ParagraphFormat.SpaceAfter = 6
}

function Style-HeaderFooter {
    param($Range, [int]$Align)
    $Range.Font.Name = "Arial"
    $Range.Font.Size = 10
    $Range.Font.Italic = $true
    $Range.Font.Bold = $false
    $Range.ParagraphFormat.Alignment = $Align
    $Range.ParagraphFormat.Borders(3).LineStyle = 1
    $Range.ParagraphFormat.Borders(3).LineWidth = 4
}

function Find-Paragraph {
    param([string]$Text)
    $find = $doc.Content.Find
    $find.ClearFormatting()
    $find.Text = $Text
    $find.Forward = $true
    $find.Wrap = 0
    if ($find.Execute()) { return $find.Parent } else { return $null }
}

function Make-ChapterTitlePage {
    param([string]$FindText, [string]$Num, [string]$Name)
    $p = Find-Paragraph $FindText
    if (-not $p) { return }

    $rng = $p.Range
    $rng.InsertBreak($wdSectionBreakNextPage)
    $rng.Text = "Chapter $Num`r"
    Style-Range $rng -Size 16 -Bold -Align $wdAlignCenter
    $rng.ParagraphFormat.SpaceBefore = 220
    $rng.InsertParagraphAfter()
    $p2 = $rng.Paragraphs(2).Range
    $p2.Text = "$Name`r"
    Style-Range $p2 -Size 16 -Bold -Align $wdAlignCenter
    $p2.Collapse($wdCollapseEnd)
    $p2.InsertBreak($wdSectionBreakNextPage)
}

try {
    Write-Host "Formatting $OutputDoc ..."
    $doc = $word.Documents.Open((Resolve-Path $OutputDoc).Path, $false, $false)

    foreach ($sec in $doc.Sections) {
        $ps = $sec.PageSetup
        $ps.TopMargin = 72; $ps.BottomMargin = 72; $ps.RightMargin = 72; $ps.LeftMargin = 90
    }

    foreach ($n in @("Normal", "Body Text", "First Paragraph")) {
        $s = $doc.Styles.Item($n)
        Style-Font $s.Font
        $s.ParagraphFormat.Alignment = $wdAlignJustify
        $s.ParagraphFormat.LineSpacingRule = $wdLineSpace1pt5
        $s.ParagraphFormat.LineSpacing = 18
        $s.ParagraphFormat.SpaceBefore = 6
        $s.ParagraphFormat.SpaceAfter = 6
        $s.ParagraphFormat.KeepWithNext = $false
    }
    foreach ($pair in @(@("Heading 1", 16), @("Heading 2", 14), @("Heading 3", 12))) {
        $s = $doc.Styles.Item($pair[0])
        Style-Font $s.Font -Size $pair[1] -Bold
        $s.ParagraphFormat.Alignment = 0
        $s.ParagraphFormat.KeepWithNext = $true
        $s.ParagraphFormat.KeepTogether = $true
    }
    foreach ($n in @("Caption", "Image Caption")) {
        $s = $doc.Styles.Item($n)
        Style-Font $s.Font -Size 10 -Italic
        $s.ParagraphFormat.Alignment = $wdAlignCenter
    }
    Style-Font $doc.Styles.Item("Table Caption").Font -Size 10 -Italic

    # Title page key lines
    foreach ($item in @(
        @{ T = "Reliv"; S = 20; B = $true; I = $false; A = $wdAlignCenter },
        @{ T = "Developed by"; S = 13; B = $false; I = $true; A = $wdAlignCenter },
        @{ T = "Supervised by"; S = 13; B = $false; I = $true; A = $wdAlignCenter },
        @{ T = "Department of Software Engineering"; S = 17; B = $false; I = $false; A = $wdAlignCenter }
    )) {
        $p = Find-Paragraph $item.T
        if ($p) { Style-Range $p.Range -Size $item.S -Bold:($item.B) -Italic:($item.I) -Align $item.A }
    }

    # Chapter dedicated title pages
    $chapters = @(
        @{ F = "Chapter 1: Introduction"; N = "1"; T = "Introduction" },
        @{ F = "Chapter 2: Problem Analysis"; N = "2"; T = "Problem Analysis" },
        @{ F = "Chapter 3: System Analysis"; N = "3"; T = "System Analysis" },
        @{ F = "Chapter 4: System Design"; N = "4"; T = "System Design" },
        @{ F = "Chapter 5: Implementation"; N = "5"; T = "Implementation" },
        @{ F = "Chapter 6: Testing"; N = "6"; T = "Testing" },
        @{ F = "Chapter 7: Conclusion"; N = "7"; T = "Conclusion" }
    )
    [array]::Reverse($chapters)
    foreach ($ch in $chapters) { Make-ChapterTitlePage $ch.F $ch.N $ch.T }

    # Headers / footers
    $chapterOneSeen = $false
    $secNum = 0
    foreach ($sec in $doc.Sections) {
        $secNum++
        $lead = ($sec.Range.Paragraphs(1).Range.Text -replace "`r|`n", "").Trim()

        if ($lead -match "^Chapter \d+$") {
            $sec.Headers($wdHeaderFooterPrimary).LinkToPrevious = $false
            $sec.Footers($wdHeaderFooterPrimary).LinkToPrevious = $false
            $sec.PageSetup.DifferentFirstPageHeaderFooter = $true
            $sec.Headers($wdHeaderFooterPrimary).Range.Text = ""
            $sec.Footers($wdHeaderFooterPrimary).Range.Text = ""
            $sec.Headers($wdHeaderFooterFirstPage).Range.Text = ""
            $sec.Footers($wdHeaderFooterFirstPage).Range.Text = ""
            continue
        }

        if ($lead -match "^Chapter (\d+)$" -and $sec.Range.Paragraphs.Count -gt 2) {
            continue
        }

        if ($sec.Range.Text -match "1\.1 Introduction" -or ($lead -match "Introduction|Problem Analysis|System Analysis|System Design|Implementation|Testing|Conclusion" -and $chapterOneSeen)) {
            if (-not $chapterOneSeen) {
                $chapterOneSeen = $true
                $sec.Footers($wdHeaderFooterPrimary).PageNumbers.RestartNumberingAtSection = $true
                $sec.Footers($wdHeaderFooterPrimary).PageNumbers.StartingNumber = 1
            }
            $chNum = "Chapter"
            $chTitle = $lead
            if ($sec.Range.Text -match "Chapter (\d+)") { $chNum = "Chapter $($Matches[1])" }
            $hdr = $sec.Headers($wdHeaderFooterPrimary).Range
            $hdr.Text = "$chNum`t$chTitle"
            Style-HeaderFooter $hdr 0
            $hdr.ParagraphFormat.TabStops.Add(468, 2)
            $ftr = $sec.Footers($wdHeaderFooterPrimary).Range
            $ftr.Text = "$ProjectTitle`t"
            Style-HeaderFooter $ftr 0
            $ftr.ParagraphFormat.TabStops.Add(468, 2)
            $ftr.Collapse($wdCollapseEnd)
            $ftr.Fields.Add($ftr, $wdFieldPage) | Out-Null
            $sec.Headers($wdHeaderFooterPrimary).LinkToPrevious = $false
            $sec.Footers($wdHeaderFooterPrimary).LinkToPrevious = $false
            continue
        }

        if (-not $chapterOneSeen) {
            if ($secNum -eq 1) {
                $sec.Headers($wdHeaderFooterPrimary).Range.Text = ""
                $sec.Footers($wdHeaderFooterPrimary).Range.Text = ""
            } else {
                $hdr = $sec.Headers($wdHeaderFooterPrimary).Range
                $hdr.Text = $ProjectTitle
                Style-HeaderFooter $hdr $wdAlignRight
                $ftr = $sec.Footers($wdHeaderFooterPrimary).Range
                $ftr.Text = ""
                Style-HeaderFooter $ftr $wdAlignRight
                $ftr.Fields.Add($ftr, $wdFieldPage) | Out-Null
                if ($secNum -eq 2) {
                    $sec.Footers($wdHeaderFooterPrimary).PageNumbers.RestartNumberingAtSection = $true
                    $sec.Footers($wdHeaderFooterPrimary).PageNumbers.StartingNumber = 1
                    $sec.Footers($wdHeaderFooterPrimary).PageNumbers.NumberStyle = 1
                }
                $sec.Headers($wdHeaderFooterPrimary).LinkToPrevious = $false
                $sec.Footers($wdHeaderFooterPrimary).LinkToPrevious = $false
            }
        }
    }

    $doc.Fields.Update()
    foreach ($toc in $doc.TablesOfContents) { $toc.Update() }

    $doc.Save()
    $doc.Close($false)
    $size = [math]::Round((Get-Item $OutputDoc).Length / 1MB, 2)
    Write-Host "SUCCESS: $OutputDoc ($size MB)"
} finally {
    $word.ScreenUpdating = $true
    $word.Quit()
    [System.Runtime.InteropServices.Marshal]::ReleaseComObject($word) | Out-Null
}
