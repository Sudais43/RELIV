param(
    [switch]$SkipMermaid
)

# Build single RELIV FYP DOCX (IIUI DSE handbook order)
# Usage: powershell -ExecutionPolicy Bypass -File build-docx.ps1 [-SkipMermaid]

$ErrorActionPreference = "Stop"
$Root = $PSScriptRoot
$BuildDir = Join-Path $Root "build"
$DiagramDir = Join-Path $BuildDir "diagrams"
$CombinedMd = Join-Path $BuildDir "RELIV_FYP_REPORT_combined.md"
$OutputDocx = Join-Path $Root "RELIV_FYP_REPORT.docx"

New-Item -ItemType Directory -Force -Path $BuildDir | Out-Null
New-Item -ItemType Directory -Force -Path $DiagramDir | Out-Null

$PandocCmd = Get-Command pandoc -ErrorAction SilentlyContinue
if ($PandocCmd) {
    $Pandoc = $PandocCmd.Source
} else {
    $Pandoc = Join-Path ${env:ProgramFiles} "Pandoc\pandoc.exe"
}
if (-not (Test-Path $Pandoc)) {
    throw "Pandoc not found. Install: winget install JohnMacFarlane.Pandoc"
}

function Render-MermaidDiagrams {
    param(
        [string]$Content,
        [string]$OutDiagramDir,
        [bool]$SkipMermaidRender = $false
    )

    $fence = [char]96 # backtick
    $open = "$fence$fence$fence" + "mermaid"
    $close = "$fence$fence$fence"
    $pattern = "(?s)" + [regex]::Escape($open) + "\s*\r?\n(.*?)\r?\n" + [regex]::Escape($close)

    $npxCmd = Get-Command npx -ErrorAction SilentlyContinue
    if (-not $npxCmd) {
        Write-Warning "npx not found; Mermaid blocks will stay as code in DOCX."
        return $Content
    }

    $regexMatches = [regex]::Matches($Content, $pattern)
    if ($regexMatches.Count -eq 0) {
        return $Content
    }

    if ($SkipMermaidRender) {
        Write-Host "Embedding $($regexMatches.Count) cached Mermaid diagram(s)..."
    } else {
        Write-Host "Rendering $($regexMatches.Count) Mermaid diagram(s) via npx..."
    }
    $idx = 0
    foreach ($m in $regexMatches) {
        $idx++
        $name = ("diagram_{0:D2}" -f $idx)
        $mmdFile = Join-Path $OutDiagramDir ($name + ".mmd")
        $pngFile = Join-Path $OutDiagramDir ($name + ".png")
        [System.IO.File]::WriteAllText($mmdFile, $m.Groups[1].Value.Trim())

        if (-not $SkipMermaidRender) {
            & $npxCmd.Source --yes "@mermaid-js/mermaid-cli" -i $mmdFile -o $pngFile -b white -w 1200
        } elseif (-not (Test-Path $pngFile)) {
            Write-Warning "Missing cached PNG: $pngFile (run without -SkipMermaid once)."
        }

        if (Test-Path $pngFile) {
            $rel = "build/diagrams/" + $name + ".png"
            $caption = "*Figure $idx. Diagram exported from Mermaid source.*"
            $replacement = "`n`n![Figure $idx - System diagram]($rel)`n`n$caption`n"
            $Content = $Content.Replace($m.Value, $replacement)
        }
    }
    return $Content
}

$sources = @(
    "00-front-matter.md",
    "chapters\00-preliminary-pages.md",
    "chapters\chapter-01-introduction.md",
    "chapters\chapter-02-problem-analysis.md",
    "chapters\chapter-03-system-analysis.md",
    "chapters\chapter-04-system-design.md",
    "chapters\chapter-05-implementation.md",
    "chapters\chapter-06-testing.md",
    "chapters\chapter-07-conclusion.md",
    "appendices\appendix-a-data-dictionary.md",
    "appendices\appendix-b-references.md"
)

$sb = New-Object System.Text.StringBuilder
[void]$sb.AppendLine("---")
[void]$sb.AppendLine("title: Reliv FYP Report")
[void]$sb.AppendLine("author: [Student Name]")
[void]$sb.AppendLine("---")
[void]$sb.AppendLine("")

foreach ($rel in $sources) {
    $file = Join-Path $Root $rel
    if (-not (Test-Path $file)) {
        throw "Missing: $file"
    }
    Write-Host "Adding: $rel"
    [void]$sb.AppendLine([System.IO.File]::ReadAllText($file))
    [void]$sb.AppendLine("")
    [void]$sb.AppendLine("\newpage")
    [void]$sb.AppendLine("")
}

$body = $sb.ToString()
if ($SkipMermaid) {
    Write-Host "Using cached Mermaid PNGs (-SkipMermaid)."
}
$body = Render-MermaidDiagrams -Content $body -OutDiagramDir $DiagramDir -SkipMermaidRender:$SkipMermaid
[System.IO.File]::WriteAllText($CombinedMd, $body, [System.Text.UTF8Encoding]::new($false))

$RefDoc = Join-Path $Root "reference.docx"
if (-not (Test-Path $RefDoc)) {
    Write-Host "Creating reference.docx from Pandoc defaults..."
    $refTmp = Join-Path $BuildDir "reference.docx"
    cmd /c "`"$Pandoc`" --print-default-data-file reference.docx > `"$refTmp`""
    if (-not (Test-Path $refTmp)) {
        throw "Failed to create reference.docx template."
    }
    Move-Item -Force $refTmp $RefDoc
}

$ApplyWordStyles = $env:RELIV_APPLY_WORD_STYLES -eq "1"
$StyleScript = Join-Path $Root "style-reference.ps1"
if ($ApplyWordStyles -and (Test-Path $StyleScript)) {
    Write-Host "Applying IIUI handbook styles to reference.docx (Word required)..."
    & powershell -ExecutionPolicy Bypass -File $StyleScript -ReferenceDoc $RefDoc
} else {
    Write-Host "Using reference.docx as-is (set RELIV_APPLY_WORD_STYLES=1 to auto-style via Word)."
}

Write-Host "Running Pandoc..."
& $Pandoc $CombinedMd -o $OutputDocx --from markdown+smart --toc --toc-depth=3 --number-sections --reference-doc=$RefDoc --resource-path="$Root;$BuildDir"

if (-not (Test-Path $OutputDocx)) {
    throw "DOCX generation failed."
}

$sizeMB = [math]::Round((Get-Item $OutputDocx).Length / 1MB, 2)
Write-Host ""
Write-Host "SUCCESS: $OutputDocx ($sizeMB MB)"
Write-Host "Combined markdown: $CombinedMd"
