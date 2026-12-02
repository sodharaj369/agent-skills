param(
    [Parameter(Mandatory = $true)]
    [string]$Name,
    [string]$Category = 'General',
    [string]$Description = 'Describe what this skill does and when an AI coding agent should activate it.'
)

$ErrorActionPreference = 'Stop'
$CleanName = $Name.ToLower().Trim() -replace '[^a-z0-9\-]', '-'
$Root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$SkillDir = Join-Path (Join-Path $Root 'skills') $CleanName
$RefDir = Join-Path $SkillDir 'references'
$Utf8NoBom = New-Object System.Text.UTF8Encoding $false

if (Test-Path $SkillDir) {
    Write-Error "Skill '$CleanName' already exists at $SkillDir"
    exit 1
}

New-Item -ItemType Directory -Path $RefDir -Force | Out-Null

$SkillContent = @"
---
name: $CleanName
category: $Category
description: >-
  $Description
---

# $CleanName

Clear instructions for any coding agent (Claude Code, VS Code Copilot, Cursor, Codex, Gemini CLI).

## When to Use
- State clear trigger conditions here.

## Workflow
1. Step one.
2. Step two.
3. Verify output before finishing.
"@

[System.IO.File]::WriteAllText((Join-Path $SkillDir 'SKILL.md'), $SkillContent, $Utf8NoBom)
Write-Output "Scaffolded new skill at: $SkillDir"
& (Join-Path $PSScriptRoot 'sync-catalog.ps1')
