#Requires -Version 5.1
$ErrorActionPreference = 'Stop'
$profileFile = Join-Path $PSScriptRoot 'profile.ps1'
$tokens = $null; $errors = $null
$ast = [System.Management.Automation.Language.Parser]::ParseFile($profileFile, [ref]$tokens, [ref]$errors)
if ($errors) { throw ($errors | Out-String) }
$functions = $ast.FindAll({ param($node) $node -is [System.Management.Automation.Language.FunctionDefinitionAst] }, $false)
foreach ($node in $functions) { . ([scriptblock]::Create($node.Extent.Text)) }
$script:calls = @()
$script:worldJson = @'
{
  "spaces": [
    {
      "id": "s-focused",
      "active": true,
      "tabs": [
        {
          "id": "tab-1",
          "active": true,
          "terminals": [
            { "terminal": "t99", "pane": "p99" }
          ]
        }
      ]
    },
    {
      "id": "s-caller",
      "active": false,
      "tabs": [
        {
          "id": "tab-2",
          "active": false,
          "terminals": [
            { "terminal": "t42", "pane": "p12" }
          ]
        }
      ]
    }
  ]
}
'@
function global:hc { $script:calls += ,@(@('hc') + @($args)) }
function global:herdr-app {
    if ($args.Count -eq 1 -and $args[0] -eq 'ls') {
        $global:LASTEXITCODE = 0
        Write-Output $script:worldJson
        return
    }
    $script:calls += ,@(@('herdr-app') + @($args))
}
function Assert-Call([scriptblock]$Action, [string[]]$Expected) {
    $script:calls = @()
    & $Action
    if ($script:calls.Count -ne 1) { throw "Expected one Herdr call, got $($script:calls.Count)" }
    if (($script:calls[0] | ConvertTo-Json -Compress) -cne ($Expected | ConvertTo-Json -Compress)) {
        throw "Unexpected arguments: $($script:calls[0] -join ' | ')"
    }
}
Assert-Call { tn 'my project' } @('hc', 'run', '--name', 'my project')
Assert-Call { ta 'my project' } @('hc', 'attach', 'my project')
Assert-Call { tls } @('hc', 'ls')
Assert-Call { tk 'my project' } @('hc', 'kill', 'my project')
$script:calls = @()
tkill -WhatIf
if ($script:calls.Count) { throw 'tkill -WhatIf stopped the server.' }
Assert-Call { tkill -Confirm:$false } @('hc', 'server', 'stop')
$script:calls = @()
try { tren old new; throw 'Expected unsupported rename to fail.' } catch {
    if ($_.Exception.Message -notmatch 'does not support.*renam') { throw }
}
if ($script:calls.Count) { throw 'tren unexpectedly invoked Herdr.' }
$oldTerminalId = $env:HC_TERMINAL_ID
try {
    # Caller t42 is in unfocused s-caller / p12; shortcuts must target s-caller and p12 explicitly.
    $env:HC_TERMINAL_ID = 't42'
    Assert-Call { tnw } @('herdr-app', 'do', 'tab.new', '--space', 's-caller', '--folder', (Get-Location).Path)
    Assert-Call { th } @('herdr-app', 'do', 'pane.split', '--direction', 'right', '--pane', 'p12')
    Assert-Call { tv } @('herdr-app', 'do', 'pane.split', '--direction', 'down', '--pane', 'p12')
    # Unknown caller terminal must fail instead of falling back to focused pane/space.
    $env:HC_TERMINAL_ID = 't-missing'
    foreach ($name in @('tnw', 'th', 'tv')) {
        $script:calls = @()
        try { & $name; throw 'Expected missing-caller failure.' } catch {
            if ($_.Exception.Message -notmatch 'Could not find caller terminal') { throw }
        }
        if ($script:calls.Count) { throw "$name fell back to focused pane/space." }
    }
    $env:HC_TERMINAL_ID = $null
    foreach ($name in @('tnw', 'th', 'tv')) {
        $script:calls = @()
        try { & $name; throw 'Expected outside-Herdr guard.' } catch {
            if ($_.Exception.Message -notmatch 'inside Herdr') { throw }
        }
        if ($script:calls.Count) { throw "$name targeted Herdr from outside." }
    }
} finally {
    $env:HC_TERMINAL_ID = $oldTerminalId
}
$engine = (Get-Process -Id $PID).Path
$exitBody = (Get-Command tkp -CommandType Function -ErrorAction Stop).Definition
& $engine -NoProfile -Command "$exitBody; exit 99"
if ($LASTEXITCODE -ne 0) { throw 'tkp did not exit the child normally.' }
Write-Host 'All Herdr App/core alias tests passed.'
