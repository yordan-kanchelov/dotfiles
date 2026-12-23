#Requires -Version 5.1
[CmdletBinding(SupportsShouldProcess)]
param([switch]$AssumeInstalled, [switch]$OutputJson)
$ErrorActionPreference = 'Stop'
$herdrAppCmd = Get-Command herdr-app.exe -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
if ($herdrAppCmd) {
    $herdrApp = $herdrAppCmd.Source
} elseif ($AssumeInstalled) {
    $herdrApp = Join-Path $env:LOCALAPPDATA 'Programs\herdr-app\herdr-app.exe'
} else {
    throw 'herdr-app.exe is not installed.'
}
$startup = Join-Path $env:APPDATA 'Microsoft\Windows\Start Menu\Programs\Startup'
$shortcutPath = Join-Path $startup 'Herdr.lnk'
$shell = New-Object -ComObject WScript.Shell
$shortcut = $shell.CreateShortcut($shortcutPath)
$planned = @()
$changed = $false
if ($shortcut.TargetPath -ne $herdrApp -or $shortcut.Arguments -ne '' -or $shortcut.WorkingDirectory -ne $env:USERPROFILE) {
    $planned += 'Start Herdr App at Windows sign-in'
    if ($PSCmdlet.ShouldProcess($shortcutPath, 'Configure Herdr App autostart')) {
        New-Item -ItemType Directory -Path $startup -Force | Out-Null
        $shortcut.TargetPath = $herdrApp
        $shortcut.Arguments = ''
        $shortcut.WorkingDirectory = $env:USERPROFILE
        $shortcut.Description = 'Open Herdr App at sign-in'
        $shortcut.Save()
        $changed = $true
    }
}
$result = [pscustomobject]@{ changed = $changed; planned = $planned; shortcut = $shortcutPath }
if ($OutputJson) { $result | ConvertTo-Json -Compress } else { $result }
