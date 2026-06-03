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

function Invoke-ProcessCapture {
    param(
        [Parameter(Mandatory = $true)][string]$FilePath,
        [string[]]$Arguments = @(),
        [int]$TimeoutSeconds = 20
    )

    $ProcessInfo = [System.Diagnostics.ProcessStartInfo]::new()
    $ProcessInfo.FileName = $FilePath
    $ProcessInfo.Arguments = (($Arguments | ForEach-Object {
        if ($_ -match '[\s"]') {
            '"' + ($_ -replace '"', '\"') + '"'
        } else {
            $_
        }
    }) -join " ")
    $ProcessInfo.RedirectStandardOutput = $true
    $ProcessInfo.RedirectStandardError = $true
    $ProcessInfo.UseShellExecute = $false
    $ProcessInfo.CreateNoWindow = $true

    $Process = [System.Diagnostics.Process]::Start($ProcessInfo)
    if (-not $Process.WaitForExit($TimeoutSeconds * 1000)) {
        try {
            $Process.Kill($true)
        } catch {
            try { $Process.Kill() } catch {}
        }
        return [pscustomobject]@{
            TimedOut = $true
            ExitCode = $null
            Stdout = ""
            Stderr = "Timed out after $TimeoutSeconds seconds."
        }
    }

    return [pscustomobject]@{
        TimedOut = $false
        ExitCode = $Process.ExitCode
        Stdout = $Process.StandardOutput.ReadToEnd()
        Stderr = $Process.StandardError.ReadToEnd()
    }
}

if ($env:HERMES_HOME) {
    $HermesHome = $env:HERMES_HOME
} elseif (Test-Path (Join-Path $env:USERPROFILE ".hermes")) {
    $HermesHome = Join-Path $env:USERPROFILE ".hermes"
} else {
    $HermesHome = Join-Path $env:LOCALAPPDATA "hermes"
}
$SkillHome = Join-Path $HermesHome "skills\software-development\ask-dongfeng"

Write-Host "Ask DongFeng Agent doctor"
Write-Host "OS: Windows $([Environment]::OSVersion.VersionString)"
Write-Host "HERMES_HOME: $HermesHome"

$Hermes = Get-Command hermes -ErrorAction SilentlyContinue
if ($Hermes) {
    Pass "Hermes CLI found at $($Hermes.Source)"
    $ExpectedHermesRoot = Join-Path $env:LOCALAPPDATA "hermes"
    if ($Hermes.Source -notlike "$ExpectedHermesRoot*") {
        Warn "Hermes is outside the usual native Windows Hermes root: $ExpectedHermesRoot"
        Warn "This can indicate a PATH conflict, for example an older Python Scripts hermes.exe."
    }

    $Version = Invoke-ProcessCapture -FilePath $Hermes.Source -Arguments @("--version") -TimeoutSeconds 20
    if ($Version.TimedOut) {
        Fail "hermes --version timed out. The Hermes command on PATH may be broken or conflicting."
    } elseif ($Version.ExitCode -ne 0) {
        Fail "hermes --version exited with code $($Version.ExitCode)."
        if ($Version.Stderr) { Write-Host $Version.Stderr }
    } else {
        Write-Host $Version.Stdout
        if (($Version.Stdout + $Version.Stderr) -match "Hermes Agent") {
            Pass "Hermes version output looks like NousResearch Hermes Agent."
        } else {
            Warn "Hermes version output did not include 'Hermes Agent'. Verify this is the expected Hermes CLI."
        }
    }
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
    $Skills = Invoke-ProcessCapture -FilePath $Hermes.Source -Arguments @("skills", "list", "--source", "local", "--enabled-only") -TimeoutSeconds 30
    $SkillsOutput = $Skills.Stdout + $Skills.Stderr
    if ($Skills.TimedOut) {
        Fail "hermes skills list timed out."
    } elseif ($Skills.ExitCode -ne 0) {
        Fail "hermes skills list exited with code $($Skills.ExitCode)."
        Write-Host $SkillsOutput
    } elseif ($SkillsOutput -match "ask-dongfeng") {
        Pass "Hermes lists ask-dongfeng as an enabled local skill."
        if (-not (Test-Path $SkillHome)) {
            Warn "Hermes can list ask-dongfeng, but the expected skill directory was not found."
            Warn "This usually means Hermes is using a different home/profile than this script inferred."
        }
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
