param(
    [string]$Repo = 'sodharaj369/agent-skills',
    [string]$Branch = 'main'
)

$ErrorActionPreference = 'Stop'
$Root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$SkillsRoot = Join-Path $Root 'skills'
$Utf8NoBom = New-Object System.Text.UTF8Encoding $false

function Parse-SkillFrontmatter {
    param([string]$SkillMdPath)

    $raw = [System.IO.File]::ReadAllText($SkillMdPath, [System.Text.Encoding]::UTF8)
    $name = Split-Path -Parent $SkillMdPath | Split-Path -Leaf
    $desc = ''
    $category = 'General'

    if ($raw -match '(?s)^---\r?\n(.*?)\r?\n---') {
        $fm = $matches[1]
        if ($fm -match '(?m)^name:\s*(.+)$') {
            $name = $matches[1].Trim().Trim('"', "'")
        }
        if ($fm -match '(?m)^category:\s*(.+)$') {
            $category = $matches[1].Trim().Trim('"', "'")
        } elseif ($name -match 'design|ui|css|theme') {
            $category = 'UI & Design'
        }
        if ($fm -match '(?m)^description:\s*>?-?\r?\n((?:[ \t]+[^\r\n]*(?:\r?\n|$))+)') {
            $lines = $matches[1] -split '\r?\n' | ForEach-Object { $_.Trim() } | Where-Object { $_ -ne '' }
            $desc = ($lines -join ' ')
        } elseif ($fm -match '(?m)^description:\s*(.+)$') {
            $desc = $matches[1].Trim().Trim('"', "'")
        }
    }

    return [PSCustomObject]@{
        name        = $name
        category    = $category
        description = $desc
    }
}

$SkillDirs = if (Test-Path $SkillsRoot) {
    Get-ChildItem -Path $SkillsRoot -Directory |
        Where-Object { Test-Path (Join-Path $_.FullName 'SKILL.md') } |
        Sort-Object Name
} else { @() }

$CatalogSkills = @()
$TableRows = @()

foreach ($Dir in $SkillDirs) {
    $Meta = Parse-SkillFrontmatter (Join-Path $Dir.FullName 'SKILL.md')
    $RelFiles = Get-ChildItem -Path $Dir.FullName -Recurse -File | Sort-Object FullName | ForEach-Object {
        if ($_.FullName -match '[\\/]__pycache__[\\/]|\.pyc($Root.Length + 1).Replace('\', '/')
    }

    $CatalogSkills += [ordered]@{
        name        = $Meta.name
        path        = "skills/$($Dir.Name)"
        category    = $Meta.category
        description = $Meta.description
        files       = @($RelFiles)
    }

    $Summaries = @{
        'editorial-explainer-reel' = 'Create vertical explainers with timed captions, local audio mixing and video checks.'
        'nexgen-design' = 'Apply an optional dark and ivory editorial theme with scroll transitions.'
        'qa-bug-investigator' = 'Investigate defects using reproduction steps, API traces, logs and database evidence.'
        'qa-release-readiness' = 'Assess release evidence, identify blockers and recommend GO, NO-GO or HOLD.'
        'qa-requirement-review' = 'Find ambiguous requirements and turn confirmed rules into testable acceptance criteria.'
        'qa-test-suite' = 'Turn requirements into prioritized test cases, trace coverage and validate BrowserStack CSV exports.'
        'reel-editing-pipeline' = 'Edit raw footage into short videos with captions, voiceover and previews.'
        'supersen-review' = 'Review code changes, trace callers and rank findings by severity.'
    }
    $ShortDesc = $Summaries[$Meta.name]
    if (!$ShortDesc) { $ShortDesc = $Meta.description }
    $SafeDesc = $ShortDesc.Replace('|', '\|')
    $TableRows += "| [``$($Meta.name)``](./skills/$($Dir.Name)/SKILL.md) | $($Meta.category) | $SafeDesc | ``npx skills add $Repo --skill $($Meta.name)`` |"
}

$CatalogObj = [ordered]@{
    version = (Get-Content (Join-Path $Root 'VERSION') -Raw).Trim()
    repo   = $Repo
    branch = $Branch
    skills = @($CatalogSkills)
}

$CatalogJson = ($CatalogObj | ConvertTo-Json -Depth 6) + "`n"
[System.IO.File]::WriteAllText((Join-Path $Root 'skills-catalog.json'), $CatalogJson, $Utf8NoBom)

$ReadmePath = Join-Path $Root 'README.md'
if (Test-Path $ReadmePath) {
    $ReadmeRaw = [System.IO.File]::ReadAllText($ReadmePath, [System.Text.Encoding]::UTF8)
    $TableBlock = @(
        '<!-- CATALOG:START -->',
        '| Skill | Category | Summary | Install Command |',
        '| :--- | :--- | :--- | :--- |'
    ) + $TableRows + @('<!-- CATALOG:END -->')
    $NewSection = ($TableBlock -join "`n")

    if ($ReadmeRaw -match '(?s)<!-- CATALOG:START -->.*?<!-- CATALOG:END -->') {
        $UpdatedReadme = [System.Text.RegularExpressions.Regex]::Replace(
            $ReadmeRaw,
            '(?s)<!-- CATALOG:START -->.*?<!-- CATALOG:END -->',
            $NewSection
        )
        [System.IO.File]::WriteAllText($ReadmePath, $UpdatedReadme, $Utf8NoBom)
    }
}

Write-Output ("Synced skills-catalog.json and README.md with " + $CatalogSkills.Count + " skill(s).")
) { return }
        $_.FullName.Substring($Root.Length + 1).Replace('\', '/')
    }

    $CatalogSkills += [ordered]@{
        name        = $Meta.name
        path        = "skills/$($Dir.Name)"
        category    = $Meta.category
        description = $Meta.description
        files       = @($RelFiles)
    }

    $Summaries = @{
        'editorial-explainer-reel' = 'Create vertical explainers with timed captions, local audio mixing and video checks.'
        'nexgen-design' = 'Apply an optional dark and ivory editorial theme with scroll transitions.'
        'qa-test-suite' = 'Turn requirements into prioritized test cases, trace coverage and validate BrowserStack CSV exports.'
        'reel-editing-pipeline' = 'Edit raw footage into short videos with captions, voiceover and previews.'
        'supersen-review' = 'Review code changes, trace callers and rank findings by severity.'
    }
    $ShortDesc = $Summaries[$Meta.name]
    if (!$ShortDesc) { $ShortDesc = $Meta.description }
    $SafeDesc = $ShortDesc.Replace('|', '\|')
    $TableRows += "| [``$($Meta.name)``](./skills/$($Dir.Name)/SKILL.md) | $($Meta.category) | $SafeDesc | ``npx skills add $Repo --skill $($Meta.name)`` |"
}

$CatalogObj = [ordered]@{
    version = (Get-Content (Join-Path $Root 'VERSION') -Raw).Trim()
    repo   = $Repo
    branch = $Branch
    skills = @($CatalogSkills)
}

$CatalogJson = ($CatalogObj | ConvertTo-Json -Depth 6) + "`n"
[System.IO.File]::WriteAllText((Join-Path $Root 'skills-catalog.json'), $CatalogJson, $Utf8NoBom)

$ReadmePath = Join-Path $Root 'README.md'
if (Test-Path $ReadmePath) {
    $ReadmeRaw = [System.IO.File]::ReadAllText($ReadmePath, [System.Text.Encoding]::UTF8)
    $TableBlock = @(
        '<!-- CATALOG:START -->',
        '| Skill | Category | Summary | Install Command |',
        '| :--- | :--- | :--- | :--- |'
    ) + $TableRows + @('<!-- CATALOG:END -->')
    $NewSection = ($TableBlock -join "`n")

    if ($ReadmeRaw -match '(?s)<!-- CATALOG:START -->.*?<!-- CATALOG:END -->') {
        $UpdatedReadme = [System.Text.RegularExpressions.Regex]::Replace(
            $ReadmeRaw,
            '(?s)<!-- CATALOG:START -->.*?<!-- CATALOG:END -->',
            $NewSection
        )
        [System.IO.File]::WriteAllText($ReadmePath, $UpdatedReadme, $Utf8NoBom)
    }
}

Write-Output ("Synced skills-catalog.json and README.md with " + $CatalogSkills.Count + " skill(s).")
