param(
    [switch]$List,
    [string[]]$Skill = @(),
    [switch]$All,
    [ValidateSet('all', 'claude', 'copilot', 'cursor', 'agents', 'project')]
    [string]$Tool = 'all',
    [string]$TargetDir = $PWD.Path,
    [string]$Repo = 'sodharaj369/agent-skills',
    [string]$Branch = 'main'
)

$ErrorActionPreference = 'Stop'
$ScriptPath = $MyInvocation.MyCommand.Path
$LocalRoot = if ($ScriptPath) { Split-Path -Parent $ScriptPath } else { $null }
$CatalogUrl = "https://raw.githubusercontent.com/$Repo/$Branch/skills-catalog.json"

function Get-SkillCatalog {
    if ($LocalRoot -and (Test-Path (Join-Path $LocalRoot 'skills-catalog.json'))) {
        return (Get-Content (Join-Path $LocalRoot 'skills-catalog.json') -Raw | ConvertFrom-Json)
    }
    if ($LocalRoot -and (Test-Path (Join-Path $LocalRoot 'skills'))) {
        $localDirs = Get-ChildItem -Path (Join-Path $LocalRoot 'skills') -Directory |
            Where-Object { Test-Path (Join-Path $_.FullName 'SKILL.md') }
        if ($localDirs.Count -gt 0) {
            return [PSCustomObject]@{
                repo   = $Repo
                branch = $Branch
                skills = @($localDirs | ForEach-Object {
                    [PSCustomObject]@{
                        name        = $_.Name
                        path        = "skills/$($_.Name)"
                        category    = 'General'
                        description = 'Local skill directory'
                        files       = @()
                    }
                })
            }
        }
    }
    Write-Host "Fetching catalog from $Repo ($Branch)..." -ForegroundColor Cyan
    return (Invoke-RestMethod -Uri $CatalogUrl)
}

function Get-InstallTargetBases {
    param([string]$SelectedTool, [string]$ProjectRoot)
    switch ($SelectedTool) {
        'agents'  { return @((Join-Path $env:USERPROFILE '.agents\skills')) }
        'claude'  { return @((Join-Path $env:USERPROFILE '.claude\skills')) }
        'copilot' { return @((Join-Path $env:USERPROFILE '.copilot\skills')) }
        'cursor'  { return @((Join-Path $env:USERPROFILE '.cursor\skills')) }
        'project' {
            return @(
                (Join-Path $ProjectRoot '.agents\skills'),
                (Join-Path $ProjectRoot '.claude\skills'),
                (Join-Path $ProjectRoot '.github\skills')
            )
        }
        default {
            return @(
                (Join-Path $env:USERPROFILE '.agents\skills'),
                (Join-Path $env:USERPROFILE '.claude\skills'),
                (Join-Path $env:USERPROFILE '.copilot\skills'),
                (Join-Path $env:USERPROFILE '.cursor\skills')
            )
        }
    }
}

$Catalog = Get-SkillCatalog
$Available = @($Catalog.skills)

if ($Available.Count -eq 0) {
    Write-Warning "No skills found in catalog."
    exit 1
}

if ($List) {
    Write-Host ""
    Write-Host "Available Agent Skills ($Repo):" -ForegroundColor Yellow
    Write-Host "--------------------------------------------------"
    for ($i = 0; $i -lt $Available.Count; $i++) {
        $s = $Available[$i]
        Write-Host ("[{0}] {1} ({2})" -f ($i + 1), $s.name, $s.category) -ForegroundColor Green
        Write-Host ("    {0}" -f $s.description) -ForegroundColor Gray
    }
    Write-Host ""
    Write-Host "Install via npx:  npx skills add $Repo --skill <name>" -ForegroundColor Cyan
    Write-Host "Install locally:  .\install.ps1 -Skill <name> [-Tool all|claude|copilot|cursor|project]" -ForegroundColor Cyan
    exit 0
}

$RequestedNames = @()
foreach ($item in $Skill) {
    foreach ($part in ($item -split ',')) {
        $trimmed = $part.Trim()
        if ($trimmed) { $RequestedNames += $trimmed }
    }
}

$ChosenSkills = @()
if ($All) {
    $ChosenSkills = $Available
} elseif ($RequestedNames.Count -gt 0) {
    foreach ($req in $RequestedNames) {
        $match = $Available | Where-Object { $_.name -eq $req } | Select-Object -First 1
        if (-not $match) {
            Write-Error "Skill '$req' not found. Run with -List to see available skills."
            exit 1
        }
        $ChosenSkills += $match
    }
} else {
    Write-Host ""
    Write-Host "Available Agent Skills ($Repo):" -ForegroundColor Yellow
    for ($i = 0; $i -lt $Available.Count; $i++) {
        $s = $Available[$i]
        Write-Host ("  [{0}] {1} ({2})" -f ($i + 1), $s.name, $s.category) -ForegroundColor Green
        Write-Host ("      {0}" -f $s.description) -ForegroundColor Gray
    }
    Write-Host ""
    $pick = Read-Host "Enter skill number(s) or name(s) separated by comma, or 'all' (default: all)"
    if ([string]::IsNullOrWhiteSpace($pick) -or $pick.Trim().ToLower() -eq 'all') {
        $ChosenSkills = $Available
    } else {
        foreach ($token in ($pick -split ',')) {
            $t = $token.Trim()
            if ($t -match '^\d+$') {
                $idx = [int]$t - 1
                if ($idx -ge 0 -and $idx -lt $Available.Count) {
                    $ChosenSkills += $Available[$idx]
                }
            } else {
                $match = $Available | Where-Object { $_.name -eq $t } | Select-Object -First 1
                if ($match) { $ChosenSkills += $match }
            }
        }
    }

    if ($ChosenSkills.Count -eq 0) {
        Write-Error "No valid skills selected."
        exit 1
    }

    $toolPick = Read-Host "Target tool [all | claude | copilot | cursor | project] (default: all)"
    if (-not [string]::IsNullOrWhiteSpace($toolPick)) {
        $Tool = $toolPick.Trim().ToLower()
    }
}

$TargetBases = Get-InstallTargetBases -SelectedTool $Tool -ProjectRoot $TargetDir

foreach ($Selected in $ChosenSkills) {
    $SkillName = $Selected.name
    $SkillRelRoot = if ($Selected.path) { $Selected.path.Trim('/') } else { "skills/$SkillName" }
    $LocalSkillDir = if ($LocalRoot) { Join-Path $LocalRoot ($SkillRelRoot.Replace('/', '\')) } else { $null }
    $UseLocal = ($LocalSkillDir -and (Test-Path (Join-Path $LocalSkillDir 'SKILL.md')))

    foreach ($Base in $TargetBases) {
        if (-not (Test-Path $Base)) {
            New-Item -ItemType Directory -Path $Base -Force | Out-Null
        }
        $Dest = Join-Path $Base $SkillName
        if (Test-Path $Dest) {
            Remove-Item $Dest -Force -Recurse
        }

        if ($UseLocal -and $Tool -ne 'project') {
            New-Item -ItemType Junction -Path $Dest -Target $LocalSkillDir | Out-Null
            Write-Output "Linked $SkillName -> $Dest"
        } elseif ($UseLocal) {
            Copy-Item -Path $LocalSkillDir -Destination $Dest -Recurse -Force
            Write-Output "Copied $SkillName -> $Dest"
        } else {
            $Files = @($Selected.files)
            if ($Files.Count -eq 0) {
                Write-Warning "No file list in catalog for '$SkillName'. Skipping remote download."
                continue
            }
            New-Item -ItemType Directory -Path $Dest -Force | Out-Null
            foreach ($RelFile in $Files) {
                $NormalizedRel = $RelFile.TrimStart('/')
                $Prefix = "$SkillRelRoot/"
                $SubPath = if ($NormalizedRel.StartsWith($Prefix)) { $NormalizedRel.Substring($Prefix.Length) } else { $NormalizedRel }
                $DestFile = Join-Path $Dest ($SubPath.Replace('/', '\'))
                $DestParent = Split-Path -Parent $DestFile
                if (-not (Test-Path $DestParent)) {
                    New-Item -ItemType Directory -Path $DestParent -Force | Out-Null
                }
                $RawUrl = "https://raw.githubusercontent.com/$Repo/$Branch/$NormalizedRel"
                Invoke-WebRequest -Uri $RawUrl -OutFile $DestFile -UseBasicParsing
            }
            Write-Output "Downloaded $SkillName -> $Dest"
        }
    }
}
