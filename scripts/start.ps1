[CmdletBinding()]
param(
    [switch]$Cli,
    [switch]$Desktop,
    [string]$Prompt
)

$ErrorActionPreference = "Stop"

if (-not (Get-Command hermes -ErrorAction SilentlyContinue)) {
    throw "Hermes CLI was not found. Run scripts\install.ps1 first."
}

if ($Desktop -or (-not $Cli)) {
    $Help = hermes desktop --help 2>$null
    if ($LASTEXITCODE -eq 0) {
        Write-Host "Starting Hermes Desktop..."
        hermes desktop
        exit $LASTEXITCODE
    }
    if ($Desktop) {
        throw "Hermes Desktop command is unavailable in this Hermes install."
    }
}

if ($Prompt) {
    hermes chat --skills ask-dongfeng -q $Prompt
} else {
    hermes chat --skills ask-dongfeng
}

