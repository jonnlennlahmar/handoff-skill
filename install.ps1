#!/usr/bin/env pwsh
<#
.SYNOPSIS
    Install the handoff skill into one or more agent harnesses (Windows / PowerShell 7+).
.DESCRIPTION
    Portable, no soma, no symlinks: copies the skill folder into each harness's skills
    directory. With no -Target, installs into every detected harness.
    Targets: claude | codex | pi | grok | agents
    ('agents' is the shared dir scanned by Codex + Pi; it is opt-in to avoid double-load.)
.EXAMPLE
    ./install.ps1
.EXAMPLE
    ./install.ps1 -Target claude,pi
.EXAMPLE
    ./install.ps1 -List
#>
[CmdletBinding()]
param(
    [ValidateSet('claude', 'codex', 'pi', 'grok', 'agents')]
    [string[]]$Target,
    [switch]$List
)

$ErrorActionPreference = 'Stop'
$Src = Split-Path -Parent $MyInvocation.MyCommand.Path
$SkillName = 'handoff'
$Items = @('SKILL.md', 'references', 'workflows', 'scripts')
$AutoTargets = @('claude', 'codex', 'pi', 'grok')   # 'agents' is opt-in

$DestMap = @{
    claude = Join-Path $HOME ".claude/skills/$SkillName"
    codex  = Join-Path $HOME ".codex/skills/$SkillName"
    pi     = Join-Path $HOME ".pi/agent/skills/$SkillName"
    grok   = Join-Path $HOME ".grok/skills/$SkillName"
    agents = Join-Path $HOME ".agents/skills/$SkillName"
}
$HomeMap = @{
    claude = Join-Path $HOME ".claude"
    codex  = Join-Path $HOME ".codex"
    pi     = Join-Path $HOME ".pi"
    grok   = Join-Path $HOME ".grok"
    agents = Join-Path $HOME ".agents"
}

if (-not $Target -or $Target.Count -eq 0) {
    $Target = $AutoTargets | Where-Object { Test-Path $HomeMap[$_] }
}
if (-not $Target -or $Target.Count -eq 0) {
    Write-Error "No harnesses detected and no -Target given. Use -Target claude,codex,pi,grok,agents."
}

foreach ($item in $Items) {
    if (-not (Test-Path (Join-Path $Src $item))) {
        Write-Error "missing source item: $(Join-Path $Src $item)"
    }
}

foreach ($t in $Target) {
    $dest = $DestMap[$t]
    if ($List) { Write-Host "$t -> $dest"; continue }
    New-Item -ItemType Directory -Force -Path $dest | Out-Null
    foreach ($item in $Items) {
        $targetPath = Join-Path $dest $item
        if (Test-Path $targetPath) { Remove-Item -Recurse -Force $targetPath }
        Copy-Item -Recurse -Force (Join-Path $Src $item) $targetPath
    }
    Write-Host "installed $t -> $dest"
}
