$ErrorActionPreference = 'Stop'
$Root = Split-Path -Parent $MyInvocation.MyCommand.Path
$Targets = @(
    (Join-Path $env:USERPROFILE '.agents\skills'),
    (Join-Path $env:USERPROFILE '.claude\skills'),
    (Join-Path $env:USERPROFILE '.copilot\skills'),
    (Join-Path $env:USERPROFILE '.cursor\skills')
)

$Skills = Get-ChildItem -Path $Root -Directory | Where-Object { Test-Path (Join-Path $_.FullName 'SKILL.md') }

foreach ($TargetBase in $Targets) {
    if (-not (Test-Path $TargetBase)) {
        New-Item -ItemType Directory -Path $TargetBase -Force | Out-Null
    }
    foreach ($Skill in $Skills) {
        $Dest = Join-Path $TargetBase $Skill.Name
        if (Test-Path $Dest) {
            Remove-Item $Dest -Force -Recurse
        }
        New-Item -ItemType Junction -Path $Dest -Target $Skill.FullName | Out-Null
        Write-Output "Linked $($Skill.Name) -> $Dest"
    }
}
