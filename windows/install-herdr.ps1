#Requires -Version 5.1
[CmdletBinding(SupportsShouldProcess)]
param(
    [ValidateSet('claude', 'codex')][string[]]$Targets = @('claude', 'codex'),
    [switch]$AssumeInstalled,
    [switch]$OutputJson
)
$ErrorActionPreference = 'Stop'
if (-not $AssumeInstalled) {
    $hasHerdr = [bool](Get-Command herdr-core.exe -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1)
    if (-not $hasHerdr) {
        $hasHerdr = [bool](Get-Command herdr-app.exe -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1)
    }
    if (-not $hasHerdr) {
        $hcCmd = Get-Command hc.exe -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($hcCmd) {
            try {
                $ver = (& $hcCmd.Source --version 2>&1 | Out-String).Trim()
                $hasHerdr = ($LASTEXITCODE -eq 0) -and ($ver -match '^hc\s+\d')
            } catch {
                $hasHerdr = $false
            }
        }
    }
    if (-not $hasHerdr) { throw 'Herdr App/core (herdr-core.exe, hc.exe, or herdr-app.exe) is not installed.' }
}
$repoRoot = Split-Path -Parent $PSScriptRoot
$skillsSource = Join-Path $repoRoot 'agent-setup\universal\skills'
$bundled = [ordered]@{ 'herdr-core' = @('SKILL.md', 'LICENSE'); 'herdr-agents' = @('SKILL.md') }
foreach ($skill in $bundled.Keys) {
    foreach ($file in $bundled[$skill]) {
        if (-not (Test-Path -LiteralPath (Join-Path (Join-Path $skillsSource $skill) $file))) {
            throw "Missing bundled $skill skill file: $file"
        }
    }
}
$changed = $false
$planned = @()
$profiles = @{ claude = $env:CLAUDE_CONFIG_DIR; codex = $env:CODEX_HOME }
foreach ($target in $Targets) {
    $profileDirectory = $profiles[$target]
    if (-not $profileDirectory) { $profileDirectory = Join-Path $env:USERPROFILE ".$target" }
    $skillsDirectory = Join-Path $profileDirectory 'skills'
    if ((Test-Path -LiteralPath $skillsDirectory) -and (Get-Item -LiteralPath $skillsDirectory).LinkType) {
        $planned += "Make $target skills a local directory"
        if ($PSCmdlet.ShouldProcess($skillsDirectory, 'Replace directory link with a local copy')) {
            $temporary = Join-Path $profileDirectory ('.dotfiles-skills-' + [guid]::NewGuid().ToString('N'))
            New-Item -ItemType Directory -Path $temporary | Out-Null
            $stagedSkills = Join-Path $temporary 'skills'
            Copy-Item -LiteralPath $skillsDirectory -Destination $stagedSkills -Recurse
            [IO.Directory]::Delete($skillsDirectory)
            Move-Item -LiteralPath $stagedSkills -Destination $skillsDirectory
            Remove-Item -LiteralPath $temporary
            $changed = $true
        }
    }
    foreach ($skill in $bundled.Keys) {
        $sourceDir = Join-Path $skillsSource $skill
        $sourceFiles = $bundled[$skill]
        $destinationDir = Join-Path $skillsDirectory $skill
        $destDirItem = Get-Item -LiteralPath $destinationDir -Force -ErrorAction SilentlyContinue
        $needsCopy = [bool]($destDirItem -and $destDirItem.LinkType)
        if (-not $needsCopy) {
            foreach ($file in $sourceFiles) {
                $sourcePath = Join-Path $sourceDir $file
                $destPath = Join-Path $destinationDir $file
                $destItem = Get-Item -LiteralPath $destPath -Force -ErrorAction SilentlyContinue
                if (-not $destItem -or $destItem.LinkType) {
                    $needsCopy = $true
                    break
                }
                $expected = [IO.File]::ReadAllBytes($sourcePath)
                $current = [IO.File]::ReadAllBytes($destPath)
                if ($expected.Length -ne $current.Length -or [Linq.Enumerable]::SequenceEqual($expected, $current) -eq $false) {
                    $needsCopy = $true
                    break
                }
            }
        }
        if ($needsCopy) {
            $planned += "Install $target $skill skill"
            if ($PSCmdlet.ShouldProcess($destinationDir, "Install bundled $skill skill")) {
                if ($destDirItem -and $destDirItem.LinkType) {
                    [IO.Directory]::Delete($destinationDir)
                }
                New-Item -ItemType Directory -Path $destinationDir -Force | Out-Null
                foreach ($file in $sourceFiles) {
                    $destPath = Join-Path $destinationDir $file
                    $destItem = Get-Item -LiteralPath $destPath -Force -ErrorAction SilentlyContinue
                    if ($destItem -and $destItem.LinkType) {
                        Remove-Item -LiteralPath $destPath -Force
                    }
                    Copy-Item -LiteralPath (Join-Path $sourceDir $file) -Destination $destPath -Force
                }
                $changed = $true
            }
        }
    }
}
$result = [pscustomobject]@{ changed = $changed; check_mode = [bool]$WhatIfPreference; planned = $planned }
if ($OutputJson) { $result | ConvertTo-Json -Compress } else { $result }
