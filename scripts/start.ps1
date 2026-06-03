[CmdletBinding()]
param(
    [switch]$Cli,
    [switch]$Desktop,
    [string]$Prompt
)

$ErrorActionPreference = "Stop"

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

$Hermes = Get-Command hermes -ErrorAction SilentlyContinue
if (-not $Hermes) {
    throw "Hermes CLI was not found. Run scripts\install.ps1 first."
}

if ($Desktop -or (-not $Cli)) {
    $Help = Invoke-ProcessCapture -FilePath $Hermes.Source -Arguments @("desktop", "--help") -TimeoutSeconds 20
    if (-not $Help.TimedOut -and $Help.ExitCode -eq 0) {
        Write-Host "Starting Hermes Desktop..."
        & $Hermes.Source desktop
        exit $LASTEXITCODE
    }
    if ($Desktop) {
        if ($Help.TimedOut) {
            throw "Hermes Desktop availability check timed out. Run scripts\doctor.ps1 to inspect the Hermes command on PATH."
        }
        throw "Hermes Desktop command is unavailable in this Hermes install."
    }
    Write-Host "Hermes Desktop is unavailable or slow to answer. Falling back to Hermes CLI."
}

if ($Prompt) {
    & $Hermes.Source chat --skills ask-dongfeng -q $Prompt
} else {
    & $Hermes.Source chat --skills ask-dongfeng
}
