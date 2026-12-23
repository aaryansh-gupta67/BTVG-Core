[CmdletBinding()]
param([Parameter(ValueFromRemainingArguments = $true)][string[]]$Arguments)
$ErrorActionPreference = "Stop"
$Version = "1.0.011"
$CliRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$RepoRoot = Split-Path -Parent $CliRoot
$InstallerRoot = Join-Path $RepoRoot "installer"
function Show-Help {
    Write-Host ""
    Write-Host "BTVG:Core CLI v$Version" -ForegroundColor Cyan
    @(
        "  bc                         Show this command list"
        "  bc --version               Show BTVG:Core version"
        "  bc rq install-tools        Open the graphical Install Tools wizard"
        "  bc list                   List tools detected on this computer"
        "  bc doctor                 Check the BTVG:Core environment"
        "  bc create                 Create a BTVG:Core project"
        "  bc build <project.cds>    Build a project"
        "  bc run <file>              Run a supported source file"
        "  bc config                 Show BTVG:Core configuration"
        "  bc update                 Check for BTVG:Core updates"
        "  bc uninstall              Open the BTVG:Core uninstaller"
        "  bc help                   Show command help"
    ) | ForEach-Object { Write-Host $_ }
}
if (-not $Arguments -or $Arguments.Count -eq 0) { Show-Help; exit 0 }
$Command = $Arguments[0].ToLowerInvariant()
$Remaining = @()
if ($Arguments.Count -gt 1) { $Remaining = $Arguments[1..($Arguments.Count - 1)] }
switch ($Command) {
    "--version" { Write-Host "BTVG:Core CLI v$Version"; exit 0 }
    "help" { Show-Help; exit 0 }
    "rq" {
        if ($Remaining.Count -ge 1 -and $Remaining[0] -eq "install-tools") {
            & powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File (Join-Path $InstallerRoot "install-tools.ps1")
            exit $LASTEXITCODE
        }
        Show-Help; exit 2
    }
    "list" {
        foreach ($name in @("python","node","npm","git","cmake","ninja","dotnet","java","go","rustc","cargo","arduino-cli","platformio","php","ruby","perl","lua","swift","clang","gdb")) {
            $found = Get-Command $name -ErrorAction SilentlyContinue | Select-Object -First 1
            if ($found) { "{0,-16} {1}" -f $name, $found.Source }
        }
        exit 0
    }
    "doctor" {
        Write-Host "BTVG:Core Doctor v$Version" -ForegroundColor Cyan
        foreach ($name in @("python","node","npm","git","cmake","ninja","dotnet")) {
            $found = Get-Command $name -ErrorAction SilentlyContinue | Select-Object -First 1
            if ($found) { Write-Host ("[OK] {0}: {1}" -f $name,$found.Source) -ForegroundColor Green }
            else { Write-Host ("[--] {0}: not found on PATH" -f $name) -ForegroundColor Yellow }
        }
        exit 0
    }
    "create" {
        & powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File (Join-Path $CliRoot "new-project.ps1")
        exit $LASTEXITCODE
    }
    "build" { Write-Error "A configured compiler and board adapter are required before BTVG:Core can build firmware."; exit 3 }
    "run" {
        if ($Remaining.Count -eq 0) { Write-Error "Usage: bc run <source-file>"; exit 2 }
        $target = Get-Item -LiteralPath $Remaining[0] -ErrorAction Stop
        switch ($target.Extension.ToLowerInvariant()) {
            ".py" { & python $target.FullName; exit $LASTEXITCODE }
            ".js" { & node $target.FullName; exit $LASTEXITCODE }
            default { Write-Error "No run adapter is configured for $($target.Extension)."; exit 3 }
        }
    }
    "config" {
        $key = "HKCU:\Software\BTVG95\BTVG-Core"
        if (Test-Path $key) { Get-ItemProperty $key | Format-List } else { Write-Host "No saved configuration yet." }
        exit 0
    }
    "update" { Write-Host "Update feed is not configured yet."; exit 3 }
    "uninstall" {
        & powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File (Join-Path $InstallerRoot "uninstall.ps1")
        exit $LASTEXITCODE
    }
    default { Show-Help; exit 2 }
}
