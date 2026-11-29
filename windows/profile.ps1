$dotfilesRoot = Split-Path -Parent $PSScriptRoot
$env:STARSHIP_CONFIG = Join-Path $dotfilesRoot '.config\starship.toml'
$env:EDITOR = 'nvim'
$env:VISUAL = 'nvim'

if (-not $env:YAZI_FILE_ONE) {
    $gitCommand = Get-Command git -ErrorAction SilentlyContinue
    if ($gitCommand) {
        $gitRoot = Split-Path -Parent (Split-Path -Parent $gitCommand.Source)
        $fileExe = Join-Path $gitRoot 'usr\bin\file.exe'
        if (Test-Path -LiteralPath $fileExe) { $env:YAZI_FILE_ONE = $fileExe }
    }
}

if (Get-Command fnm -ErrorAction SilentlyContinue) {
    fnm env --use-on-cd --shell powershell | Out-String | Invoke-Expression
}
$interactiveTerminal = -not [Console]::IsOutputRedirected -and $env:TERM -ne 'dumb'
if ($interactiveTerminal -and (Get-Module -ListAvailable PSReadLine)) {
    Import-Module PSReadLine
    Set-PSReadLineOption -EditMode Vi
    if ((Get-Module PSReadLine).Version -ge [version]'2.2') {
        Set-PSReadLineOption -PredictionSource History
    }
}
if (Get-Command zoxide -ErrorAction SilentlyContinue) {
    zoxide init powershell | Out-String | Invoke-Expression
}
if ($interactiveTerminal -and (Get-Command starship -ErrorAction SilentlyContinue)) {
    starship init powershell | Out-String | Invoke-Expression
}

function global:tn {
    param([Parameter(Mandatory, Position = 0)][ValidateNotNullOrEmpty()][string]$Name)
    & hc run --name $Name
}

function global:ta {
    param([Parameter(Mandatory, Position = 0)][ValidateNotNullOrEmpty()][string]$Name)
    & hc attach $Name
}
function global:tls { & hc ls }
function global:tk {
    param([Parameter(Mandatory, Position = 0)][ValidateNotNullOrEmpty()][string]$Name)
    & hc kill $Name
}
function global:tkill {
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'High')]
    param()
    if ($PSCmdlet.ShouldProcess('Current herdr-core server and its terminals', 'Stop')) {
        & hc server stop
    }
}
function global:tren {
    throw 'herdr-core does not support renaming live terminals. Start a new terminal with tn <new-name>.'
}
function global:Resolve-HerdrAppCaller {
    param([Parameter(Mandatory)][string]$CommandName)
    if (-not $env:HC_TERMINAL_ID) {
        throw "Run $CommandName inside Herdr App/core to target your current terminal."
    }
    $raw = (& herdr-app ls | Out-String)
    if ($LASTEXITCODE -ne 0 -or -not $raw.Trim()) {
        throw "Could not inspect the open Herdr App window for $CommandName."
    }
    $world = $raw | ConvertFrom-Json
    foreach ($space in @($world.spaces)) {
        foreach ($tab in @($space.tabs)) {
            foreach ($entry in @($tab.terminals)) {
                if ($entry.terminal -ceq $env:HC_TERMINAL_ID) {
                    return [pscustomobject]@{ Space = [string]$space.id; Pane = [string]$entry.pane }
                }
            }
        }
    }
    throw "Could not find caller terminal $($env:HC_TERMINAL_ID) in the open Herdr App window."
}
function global:tnw {
    $caller = Resolve-HerdrAppCaller 'tnw'
    & herdr-app do tab.new --space $caller.Space --folder (Get-Location).Path
}
function global:th {
    $caller = Resolve-HerdrAppCaller 'th'
    & herdr-app do pane.split --direction right --pane $caller.Pane
}
function global:tv {
    $caller = Resolve-HerdrAppCaller 'tv'
    & herdr-app do pane.split --direction down --pane $caller.Pane
}
function global:tkp { exit }

function global:lg { & lazygit @args }
function global:vim { & nvim @args }
function global:l { & eza -l -b --all --header --git --icons --group-directories-first @args }
function global:fvim {
    $selected = & fzf --preview 'bat --color=always -- {}'
    if ($selected) { & nvim -- $selected }
}
function global:y {
    $cwdFile = [IO.Path]::GetTempFileName()
    try {
        & yazi @args --cwd-file $cwdFile
        $nextDirectory = [IO.File]::ReadAllText($cwdFile).TrimEnd("`r", "`n", [char]0)
        if ($nextDirectory -and (Test-Path -LiteralPath $nextDirectory -PathType Container)) {
            Set-Location -LiteralPath $nextDirectory
        }
    } finally {
        Remove-Item -LiteralPath $cwdFile -Force -ErrorAction SilentlyContinue
    }
}
function global:reload { . $PROFILE.CurrentUserAllHosts }
