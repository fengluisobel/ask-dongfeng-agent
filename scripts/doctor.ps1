[CmdletBinding()]
param(
    [switch]$CheckOnly
)

$ErrorActionPreference = "Continue"
$Failures = 0

function Pass {
    param([string]$Message)
    Write-Host "PASS: $Message"
}

function Warn {
    param([string]$Message)
    Write-Host "WARN: $Message"
}

function Fail {
    param([string]$Message)
    Write-Host "FAIL: $Message" -ForegroundColor Red
    $script:Failures += 1
}

$HermesHome = if ($env:HERMES_HOME) { $env:HERMES_HOME } else { Join-Path $env:LOCALAPPDATA "hermes" }
$SkillHome = Join-Path $HermesHome "skills\software-development\ask-dongfeng"

Write-Host "Ask DongFeng Agent doctor"
Write-Host "OS: Windows $([Environment]::OSVersion.VersionString)"
Write-Host "HERMES_HOME: $HermesHome"

$Hermes = Get-Command hermes -ErrorAction SilentlyContinue
if ($Hermes) {
    Pass "Hermes CLI found at $($Hermes.Source)"
    hermes --version
} else {
    Fail "Hermes CLI was not found on PATH."
}

if (Test-Path $SkillHome) {
    Pass "Ask DongFeng skill directory exists: $SkillHome"
} else {
    Fail "Ask DongFeng skill directory missing: $SkillHome"
}

if (Test-Path (Join-Path $SkillHome "SKILL.md")) {
    Pass "SKILL.md exists."
} else {
    Fail "SKILL.md missing."
}

if ($Hermes) {
    $SkillsOutput = hermes skills list --source local --enabled-only 2>$null
    if ($SkillsOutput -match "ask-dongfeng") {
        Pass "Hermes lists ask-dongfeng as an enabled local skill."
    } else {
        Fail "Hermes did not list ask-dongfeng as an enabled local skill."
        Write-Host $SkillsOutput
    }
}

if (Get-Command python -ErrorAction SilentlyContinue) {
    Pass "python found."
} elseif (Get-Command py -ErrorAction SilentlyContinue) {
    Pass "py launcher found."
} else {
    Warn "Python not found. Validators may not run."
}

if ($CheckOnly) {
    Pass "Check-only mode completed."
}

if ($Failures -gt 0) {
    Write-Host ""
    Write-Host "Doctor found $Failures failure(s)." -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "Doctor passed."

