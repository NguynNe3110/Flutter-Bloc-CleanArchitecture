param([switch]$SkipCodegen)

$ErrorActionPreference = 'Stop'
$taskRepoRoot = Split-Path -Parent $PSScriptRoot

function Invoke-SetupStep {
    param([string]$Executable, [string[]]$Arguments)
    Get-Command -Name $Executable -CommandType Application -ErrorAction Stop | Out-Null
    $taskPreviousErrorPreference = $ErrorActionPreference
    try {
        # Dart can write build-hook progress to stderr even on success.
        # Windows PowerShell otherwise turns that progress into a terminating error.
        $ErrorActionPreference = 'Continue'
        & $Executable @Arguments 2>&1 | ForEach-Object { Write-Host $_.ToString() }
        $taskExitCode = $LASTEXITCODE
    }
    finally {
        $ErrorActionPreference = $taskPreviousErrorPreference
    }
    if ($taskExitCode -ne 0) {
        throw "$Executable $($Arguments -join ' ') failed with exit code $taskExitCode."
    }
}

Push-Location $taskRepoRoot
try {
    New-Item -ItemType Directory -Path 'env' -Force | Out-Null
    foreach ($taskFlavor in @('develop', 'qa', 'staging', 'production')) {
        $taskEnvPath = Join-Path 'env' "$taskFlavor.env"
        if (-not (Test-Path -LiteralPath $taskEnvPath)) {
            $taskTemplate = [IO.File]::ReadAllText((Join-Path $taskRepoRoot '.env.example'))
            [IO.File]::WriteAllText((Join-Path $taskRepoRoot $taskEnvPath),
                $taskTemplate.Replace('FLAVOR=develop', "FLAVOR=$taskFlavor"))
        }
    }

    Invoke-SetupStep -Executable 'flutter' -Arguments @('pub', 'get')
    Invoke-SetupStep -Executable 'dart' -Arguments @('run', 'melos', 'bootstrap')
    if (-not $SkipCodegen) {
        Invoke-SetupStep -Executable 'dart' -Arguments @('run', 'melos', 'run', 'l10n', '--no-select')
        # Generate dependencies before their consumers, including the data DI graph.
        foreach ($taskModule in @('shared', 'domain', 'data', 'app')) {
            Invoke-SetupStep -Executable 'dart' -Arguments @('run', 'melos', 'run', "force_build_$taskModule", '--no-select')
        }
    }
}
finally {
    Pop-Location
}
