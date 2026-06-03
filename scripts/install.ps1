[CmdletBinding()]
param(
    [switch]$SkipHermes,
    [switch]$SkipShims
)

$ErrorActionPreference = "Stop"

function Write-Step {
    param([string]$Message)
    Write-Host "==> $Message"
}

function Sync-GitHubRepo {
    param(
        [Parameter(Mandatory = $true)][string]$Repo,
        [Parameter(Mandatory = $true)][string]$TargetDir,
        [Parameter(Mandatory = $true)][string]$ArchiveName
    )

    $Git = Get-Command git -ErrorAction SilentlyContinue
    if ($Git) {
        if (Test-Path (Join-Path $TargetDir ".git")) {
            git -C $TargetDir pull --ff-only 2>&1 | Write-Host
        } elseif (Test-Path $TargetDir) {
            throw "Target exists but is not a Git repo: $TargetDir. Move it aside or set a different target directory."
        } else {
            New-Item -ItemType Directory -Force (Split-Path $TargetDir -Parent) | Out-Null
            git clone "https://github.com/$Repo.git" $TargetDir 2>&1 | Write-Host
        }
        return
    }

    if (Test-Path $TargetDir) {
        throw "Target exists and git is unavailable, so refusing to overwrite: $TargetDir"
    }

    $TempRoot = Join-Path ([System.IO.Path]::GetTempPath()) ("ask-dongfeng-agent-" + [guid]::NewGuid().ToString("N"))
    $ZipPath = Join-Path $TempRoot "repo.zip"
    New-Item -ItemType Directory -Force $TempRoot | Out-Null
    try {
        Invoke-WebRequest -Uri "https://github.com/$Repo/archive/refs/heads/main.zip" -OutFile $ZipPath
        Expand-Archive -LiteralPath $ZipPath -DestinationPath $TempRoot -Force
        New-Item -ItemType Directory -Force (Split-Path $TargetDir -Parent) | Out-Null
        Move-Item -LiteralPath (Join-Path $TempRoot "$ArchiveName-main") -Destination $TargetDir
    } finally {
        Remove-Item -LiteralPath $TempRoot -Recurse -Force -ErrorAction SilentlyContinue
    }
}

if ($env:HERMES_HOME) {
    $HermesHome = $env:HERMES_HOME
} elseif (Test-Path (Join-Path $env:USERPROFILE ".hermes")) {
    $HermesHome = Join-Path $env:USERPROFILE ".hermes"
} else {
    $HermesHome = Join-Path $env:LOCALAPPDATA "hermes"
}
$AgentDir = if ($env:ASK_DONGFENG_AGENT_DIR) { $env:ASK_DONGFENG_AGENT_DIR } else { Join-Path $HermesHome "ask-dongfeng-agent" }
$AskDir = if ($env:ASK_DONGFENG_DIR) { $env:ASK_DONGFENG_DIR } else { Join-Path $HermesHome "ask-dongfeng" }
$SkillHome = Join-Path $HermesHome "skills\software-development\ask-dongfeng"
$BinDir = Join-Path $env:LOCALAPPDATA "Microsoft\WindowsApps"

if (-not (Get-Command hermes -ErrorAction SilentlyContinue)) {
    if ($SkipHermes) {
        throw "Hermes is missing and -SkipHermes was set."
    }
    Write-Step "Installing Hermes Agent with the official Windows installer"
    iex (irm https://raw.githubusercontent.com/NousResearch/hermes-agent/main/scripts/install.ps1)
} else {
    Write-Step "Hermes detected: $((Get-Command hermes).Source)"
}

$RepoRoot = $null
if ($PSScriptRoot) {
    $CandidateRoot = Resolve-Path (Join-Path $PSScriptRoot "..") -ErrorAction SilentlyContinue
    if ($CandidateRoot -and (Test-Path (Join-Path $CandidateRoot.Path "scripts\doctor.ps1")) -and (Test-Path (Join-Path $CandidateRoot.Path "scripts\start.ps1"))) {
        $RepoRoot = $CandidateRoot.Path
    }
}

if (-not $RepoRoot) {
    Write-Step "Bootstrapping Ask DongFeng Agent repo: $AgentDir"
    Sync-GitHubRepo -Repo "fengluisobel/ask-dongfeng-agent" -TargetDir $AgentDir -ArchiveName "ask-dongfeng-agent"
    $RepoRoot = $AgentDir
}

if (Test-Path (Join-Path $AskDir ".git")) {
    Write-Step "Updating Ask DongFeng skill repo: $AskDir"
    if (Get-Command git -ErrorAction SilentlyContinue) {
        git -C $AskDir pull --ff-only 2>&1 | Write-Host
    } else {
        throw "Ask DongFeng repo exists but git is unavailable: $AskDir"
    }
} else {
    Write-Step "Cloning Ask DongFeng skill repo: $AskDir"
    Sync-GitHubRepo -Repo "fengluisobel/ask-dongfeng" -TargetDir $AskDir -ArchiveName "ask-dongfeng"
}

Write-Step "Installing Ask DongFeng skill to: $SkillHome"
New-Item -ItemType Directory -Force $SkillHome | Out-Null
Copy-Item -Recurse -Force (Join-Path $AskDir "SKILL.md") $SkillHome
Copy-Item -Recurse -Force (Join-Path $AskDir "references") $SkillHome
Copy-Item -Recurse -Force (Join-Path $AskDir "scripts") $SkillHome
Copy-Item -Recurse -Force (Join-Path $AskDir "agents") $SkillHome

if (-not $SkipShims) {
    Write-Step "Installing command shims to: $BinDir"
    New-Item -ItemType Directory -Force $BinDir | Out-Null

    $DoctorShim = @"
@echo off
powershell -NoProfile -ExecutionPolicy Bypass -File "$RepoRoot\scripts\doctor.ps1" %*
"@
    $StartShim = @"
@echo off
powershell -NoProfile -ExecutionPolicy Bypass -File "$RepoRoot\scripts\start.ps1" %*
"@
    Set-Content -Path (Join-Path $BinDir "ask-dongfeng-agent-doctor.cmd") -Value $DoctorShim -Encoding ASCII
    Set-Content -Path (Join-Path $BinDir "ask-dongfeng-agent-start.cmd") -Value $StartShim -Encoding ASCII
}

& (Join-Path $RepoRoot "scripts\doctor.ps1")

Write-Host ""
Write-Host "Ask DongFeng Agent installed."
Write-Host "Start GUI or CLI with:"
Write-Host "  ask-dongfeng-agent-start"
