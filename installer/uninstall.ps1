[CmdletBinding()]
param()
$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

$form = New-Object System.Windows.Forms.Form
$form.Text = "BTVG:Core Uninstaller"
$form.StartPosition = "CenterScreen"
$form.Size = New-Object System.Drawing.Size(570,300)
$form.BackColor = [System.Drawing.Color]::FromArgb(8,22,45)
$form.ForeColor = [System.Drawing.Color]::White
$form.Font = New-Object System.Drawing.Font("Segoe UI",10)

$title = New-Object System.Windows.Forms.Label
$title.Text = "Uninstall BTVG:Core"
$title.Font = New-Object System.Drawing.Font("Segoe UI",18,[System.Drawing.FontStyle]::Bold)
$title.ForeColor = [System.Drawing.Color]::FromArgb(88,220,247)
$title.Location = New-Object System.Drawing.Point(22,18)
$title.Size = New-Object System.Drawing.Size(500,36)
$form.Controls.Add($title)

$core = New-Object System.Windows.Forms.CheckBox
$core.Text = "Remove BTVG:Core"
$core.Checked = $true
$core.Enabled = $false
$core.Location = New-Object System.Drawing.Point(28,78)
$core.Size = New-Object System.Drawing.Size(490,28)
$form.Controls.Add($core)

$tools = New-Object System.Windows.Forms.CheckBox
$tools.Text = "Remove tools installed by BTVG:Core"
$tools.Checked = $true
$tools.Enabled = $false
$tools.Location = New-Object System.Drawing.Point(28,116)
$tools.Size = New-Object System.Drawing.Size(490,28)
$form.Controls.Add($tools)

$data = New-Object System.Windows.Forms.CheckBox
$data.Text = "Remove user projects and personal data"
$data.Checked = $false
$data.Location = New-Object System.Drawing.Point(28,154)
$data.Size = New-Object System.Drawing.Size(490,28)
$form.Controls.Add($data)

$ok = New-Object System.Windows.Forms.Button
$ok.Text = "Uninstall"
$ok.Location = New-Object System.Drawing.Point(370,210)
$ok.Size = New-Object System.Drawing.Size(145,32)
$ok.DialogResult = [System.Windows.Forms.DialogResult]::OK
$form.AcceptButton = $ok
$form.Controls.Add($ok)

$cancel = New-Object System.Windows.Forms.Button
$cancel.Text = "Cancel"
$cancel.Location = New-Object System.Drawing.Point(260,210)
$cancel.Size = New-Object System.Drawing.Size(95,32)
$cancel.DialogResult = [System.Windows.Forms.DialogResult]::Cancel
$form.CancelButton = $cancel
$form.Controls.Add($cancel)

if ($form.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) { Write-Host "Uninstall cancelled."; exit 1 }

$regPath = "HKCU:\Software\BTVG95\BTVG-Core"
$uninstallRegPath = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\BTVG-Core"
$installPath = $null
if (Test-Path $regPath) {
    $reg = Get-ItemProperty $regPath
    $installPath = $reg.InstallLocation
}
$inventoryPath = Join-Path $env:ProgramData "BTVG95\BTVG-Core\managed-tools.json"
if (Test-Path $inventoryPath) {
    $owned = @(Get-Content $inventoryPath -Raw | ConvertFrom-Json)
    foreach ($manager in @("npm","pip","winget")) {
        foreach ($item in ($owned | Where-Object { $_.manager -eq $manager })) {
            Write-Host ("Removing BTVG-managed " + $item.name + "...")
            switch ($item.manager) {
                "winget" {
                    if (Get-Command winget.exe -ErrorAction SilentlyContinue) {
                        & winget.exe uninstall --id $item.packageId --exact --source winget
                    } else { Write-Warning ("winget unavailable; could not remove " + $item.packageId) }
                }
                "npm" {
                    if (Get-Command npm -ErrorAction SilentlyContinue) { & npm uninstall --global $item.packageId }
                }
                "pip" {
                    if (Get-Command python -ErrorAction SilentlyContinue) { & python -m pip uninstall -y $item.packageId }
                }
            }
        }
    }
}
if ($data.Checked) {
    $localData = Join-Path $env:LOCALAPPDATA "BTVG95\BTVG-Core"
    if (Test-Path $localData) { Remove-Item -LiteralPath $localData -Recurse -Force }
    $projectsKey = "HKCU:\Software\BTVG95\BTVG-Core\Projects"
    if (Test-Path $projectsKey) {
        $projectEntries = Get-ItemProperty -Path $projectsKey
        foreach ($property in $projectEntries.PSObject.Properties) {
            if ($property.Name -notlike "PS*") {
                $projectFolder = [string]$property.Value
                if ($projectFolder -and (Test-Path (Join-Path $projectFolder "*.cds")) -and (Test-Path (Join-Path $projectFolder "firmware"))) {
                    Remove-Item -LiteralPath $projectFolder -Recurse -Force
                }
            }
        }
        Remove-Item -Path $projectsKey -Recurse -Force
    }
}
if (Test-Path $regPath) { Remove-Item -Path $regPath -Recurse -Force }
if (Test-Path $uninstallRegPath) { Remove-Item -Path $uninstallRegPath -Recurse -Force }
$cliPath = if ($installPath) { Join-Path $installPath "CLI" } else { $null }
if ($cliPath) {
    $userPath = [Environment]::GetEnvironmentVariable("Path","User")
    $remaining = @($userPath -split ";" | Where-Object { $_ -and $_.TrimEnd("\") -ne $cliPath.TrimEnd("\") })
    [Environment]::SetEnvironmentVariable("Path",($remaining -join ";"),"User")
}
if (Test-Path $inventoryPath) { Remove-Item -LiteralPath $inventoryPath -Force }
if ($installPath -and (Test-Path $installPath)) {
    $markerPath = Join-Path $installPath "BTVG-Core.install.json"
    $isBtvGInstall = $false
    if (Test-Path $markerPath) {
        try {
            $marker = Get-Content -LiteralPath $markerPath -Raw | ConvertFrom-Json
            $isBtvGInstall = ($marker.product -eq "BTVG:Core" -and $marker.publisher -eq "BTVG95")
        } catch { $isBtvGInstall = $false }
    }
    if ($isBtvGInstall) {
        $cleanupScript = Join-Path $env:TEMP "BTVG-Core-cleanup.cmd"
        $lines = @(
            "@echo off"
            "timeout /t 2 /nobreak >nul"
            ('if exist "' + (Join-Path $installPath "CLI") + '" rmdir /s /q "' + (Join-Path $installPath "CLI") + '"')
            ('if exist "' + (Join-Path $installPath "installer") + '" rmdir /s /q "' + (Join-Path $installPath "installer") + '"')
            ('if exist "' + (Join-Path $installPath "assets") + '" rmdir /s /q "' + (Join-Path $installPath "assets") + '"')
            ('if exist "' + (Join-Path $installPath "docs") + '" rmdir /s /q "' + (Join-Path $installPath "docs") + '"')
            ('if exist "' + (Join-Path $installPath "BTVG-Core.exe") + '" del /q "' + (Join-Path $installPath "BTVG-Core.exe") + '"')
            ('if exist "' + $markerPath + '" del /q "' + $markerPath + '"')
            ('rmdir "' + $installPath + '" 2>nul')
            'del "%~f0"'
        )
        $lines | Set-Content -LiteralPath $cleanupScript -Encoding ASCII
        Start-Process -FilePath "cmd.exe" -ArgumentList @("/c",('"' + $cleanupScript + '"')) -WindowStyle Hidden
    } else {
        Write-Warning "The BTVG:Core install marker is missing or invalid. Application files were left in place for safety: $installPath"
    }
}
Write-Host "BTVG:Core removal routine completed. Independently installed tools and personal files were preserved." -ForegroundColor Green
