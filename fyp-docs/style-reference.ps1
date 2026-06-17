# Apply IIUI DSE handbook typography to Pandoc reference.docx (Times New Roman, spacing)
param(
    [Parameter(Mandatory = $true)]
    [string]$ReferenceDoc
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path $ReferenceDoc)) {
    throw "Reference doc not found: $ReferenceDoc"
}

try {
    $word = New-Object -ComObject Word.Application
} catch {
    Write-Warning "Microsoft Word not available; skipping reference.docx styling."
    exit 0
}

$word.Visible = $false
$word.DisplayAlerts = 0

try {
    $doc = $word.Documents.Open((Resolve-Path $ReferenceDoc).Path, $false, $true)

    function Set-StyleFont {
        param(
            [string]$Name,
            [int]$Size = 12,
            [switch]$Bold
        )
        try {
            $style = $doc.Styles.Item($Name)
            $style.Font.Name = "Times New Roman"
            $style.Font.Size = $Size
            if ($Bold) { $style.Font.Bold = $true }
            $style.ParagraphFormat.Alignment = 3 # wdAlignParagraphJustify
            if ($Name -eq "Normal" -or $Name -eq "Body Text") {
                $style.ParagraphFormat.LineSpacingRule = 5 # wdLineSpace1pt5
                $style.ParagraphFormat.LineSpacing = 18
            }
        } catch {
            # Style may not exist in this Pandoc template
        }
    }

    Set-StyleFont -Name "Normal"
    Set-StyleFont -Name "Body Text"
    Set-StyleFont -Name "First Paragraph"
    Set-StyleFont -Name "Compact"
    Set-StyleFont -Name "Block Text"
    Set-StyleFont -Name "Title" -Size 20 -Bold
    Set-StyleFont -Name "Subtitle" -Size 14
    Set-StyleFont -Name "Author" -Size 12
    Set-StyleFont -Name "Date" -Size 12
    Set-StyleFont -Name "Abstract Title" -Size 14 -Bold
    Set-StyleFont -Name "Abstract" -Size 12
    Set-StyleFont -Name "Heading 1" -Size 14 -Bold
    Set-StyleFont -Name "Heading 2" -Size 13 -Bold
    Set-StyleFont -Name "Heading 3" -Size 12 -Bold
    Set-StyleFont -Name "Caption" -Size 10
    Set-StyleFont -Name "Table Caption" -Size 10
    Set-StyleFont -Name "Image Caption" -Size 10
    Set-StyleFont -Name "TOC Heading" -Size 14 -Bold

    $doc.Save()
    $doc.Close()
    Write-Host "Styled reference.docx with Times New Roman."
} finally {
    $word.Quit()
    [System.Runtime.InteropServices.Marshal]::ReleaseComObject($word) | Out-Null
}
