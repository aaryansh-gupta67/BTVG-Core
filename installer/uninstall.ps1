[CmdletBinding()]
param()
$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

$form = New-Object Windows.Forms.Form
$form.Text = "BTVG:Core Uninstaller"
$form.StartPosition = "CenterScreen"
$form.Size = New-Object Drawing.Size(570,300)
$form.BackColor = [Drawing.Color]::FromArgb(8,22,45)
$form.ForeColor = [Drawing.Color]::White
$form.Font = New-Object Drawing.Font("Segoe UI",10)

$title = New-Object Windows.Forms.Label
$title.Text = "Uninstall BTVG:Core"
$title.Font = New-Object Drawing.Font("Segoe UI",18,[Drawing.FontStyle]::Bold)
$title.ForeColor = [Drawing.Color]::FromArgb(88,220,247)
$title.Location = New-Object Drawing.Point(22,18)
$title.Size = New-Object Drawing.Size(500,36)
$form.Controls.Add($title)

$core = New-Object Windows.Forms.CheckBox
$core.Text = "Remove BTVG:Core"
$core.Checked = $true
$core.Enabled = $false
$core.Location = New-Object Drawing.Point(28,78)
$core.Size = New-Object Drawing.Size(490,28)
$form.Controls.Add($core)

$tools = New-Object Windows.Forms.CheckBox
$tools.Text = "Remove tools installed by BTVG:Core"
$tools.Checked = $true
$tools.Enabled = $false
$tools.Location = New-Object Drawing.Point(28,116)
$tools.Size = New-Object Drawing.Size(490,28)
$form.Controls.Add($tools)

$data = New-Object Windows.Forms.CheckBox
$data.Text = "Remove user projects and personal data"
$data.Checked = $false
$data.Location = New-Object Drawing.Point(28,154)
$data.Size = New-Object Drawing.Size(490,28)
$form.Controls.Add($data)

$ok = New-Object Windows.Forms.Button
$ok.Text = "Uninstall"
$ok.Location = New-Object Drawing.Point(370,210)
$ok.Size = New-Object Drawing.Size(145,32)
$ok.DialogResult = [Windows.Forms.DialogResult]::OK
$form.AcceptButton = $ok
$form.Controls.Add($ok)

$cancel = New-Object Windows.Forms.Button
$cancel.Text = "Cancel"
$cancel.Location = New-Object Drawing.Point(260,210)
$cancel.Size = New-Object Drawing.Size(95,32)
$cancel.DialogResult = [Windows.Forms.DialogResult]::Cancel
$form.CancelButton = $cancel
$form.Controls.Add($cancel)

if ($form.ShowDialog() -ne [Windows.Forms.DialogResult]::OK) { Write-Host "Uninstall cancelled."; exit 1 }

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
    foreach ($item in $owned) {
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
if ($data.Checked) {
    $localData = Join-Path $env:LOCALAPPDATA "BTVG95\BTVG-Core"
    if (Test-Path $localData) { Remove-Item -LiteralPath $localData -Recurse -Force }
    $documentsProjects = Join-Path ([Environment]::GetFolderPath("MyDocuments")) "BTVG-Core-Projects"
    if (Test-Path $documentsProjects) { Remove-Item -LiteralPath $documentsProjects -Recurse -Force }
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
    $resolved = (Resolve-Path $installPath).Path
    $allowed = [IO.Path]::GetFullPath($resolved).TrimEnd('\')
    $leaf = Split-Path $allowed -Leaf
    $cliMarker = Join-Path $allowed "CLI\bc.ps1"
    if ($leaf -eq "BTVG-Core" -and (Test-Path $cliMarker)) {
        $cleanup = "timeout /t 2 /nobreak >nul & rmdir /s /q """ + $allowed + """"
        Start-Process -FilePath "cmd.exe" -ArgumentList @("/c",$cleanup) -WindowStyle Hidden
    } else {
        Write-Warning "The registered folder does not contain the BTVG:Core CLI marker. Its contents were left in place for safety: $allowed"
    }
}
Write-Host "BTVG:Core removal routine completed. Independently installed tools and personal files were preserved." -ForegroundColor Green
