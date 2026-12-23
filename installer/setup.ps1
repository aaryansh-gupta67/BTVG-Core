[CmdletBinding()]
param()
$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.Windows.Forms
$payloadRoot = Split-Path -Parent $PSScriptRoot
$regPath = "HKCU:\Software\BTVG95\BTVG-Core"
$defaultPath = Join-Path $env:ProgramFiles "BTVG95\BTVG-Core"
if (Test-Path $regPath) {
    $existing = (Get-ItemProperty $regPath -Name InstallLocation -ErrorAction SilentlyContinue).InstallLocation
    if ($existing) { $defaultPath = $existing }
}
$form = New-Object System.Windows.Forms.Form
$form.Text = "BTVG:Core Setup"
$form.StartPosition = "CenterScreen"
$form.Size = New-Object System.Drawing.Size(650,250)
$form.BackColor = [System.Drawing.Color]::FromArgb(8,22,45)
$form.ForeColor = [System.Drawing.Color]::White
$form.Font = New-Object System.Drawing.Font("Segoe UI",10)
$title = New-Object System.Windows.Forms.Label
$title.Text = "Install BTVG:Core"
$title.Font = New-Object System.Drawing.Font("Segoe UI",21,[System.Drawing.FontStyle]::Bold)
$title.ForeColor = [System.Drawing.Color]::FromArgb(88,220,247)
$title.Location = New-Object System.Drawing.Point(24,18)
$title.Size = New-Object System.Drawing.Size(580,42)
$form.Controls.Add($title)
$label = New-Object System.Windows.Forms.Label
$label.Text = "Choose where BTVG:Core is installed. Browse opens at the current installation directory when one exists."
$label.Location = New-Object System.Drawing.Point(27,72)
$label.Size = New-Object System.Drawing.Size(580,42)
$form.Controls.Add($label)
$pathBox = New-Object System.Windows.Forms.TextBox
$pathBox.Location = New-Object System.Drawing.Point(27,122)
$pathBox.Size = New-Object System.Drawing.Size(455,28)
$pathBox.Text = $defaultPath
$form.Controls.Add($pathBox)
$browse = New-Object System.Windows.Forms.Button
$browse.Text = "Browse..."
$browse.Location = New-Object System.Drawing.Point(493,120)
$browse.Size = New-Object System.Drawing.Size(110,31)
$browse.Add_Click({
    $dialog = New-Object System.Windows.Forms.FolderBrowserDialog
    $dialog.Description = "Choose the BTVG:Core installation folder"
    $dialog.SelectedPath = $pathBox.Text
    $dialog.ShowNewFolderButton = $true
    if ($dialog.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) { $pathBox.Text = $dialog.SelectedPath }
})
$form.Controls.Add($browse)
$ok = New-Object System.Windows.Forms.Button
$ok.Text = "Install"
$ok.Location = New-Object System.Drawing.Point(493,174)
$ok.Size = New-Object System.Drawing.Size(110,32)
$ok.DialogResult = [System.Windows.Forms.DialogResult]::OK
$form.AcceptButton = $ok
$form.Controls.Add($ok)
if ($form.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) { Write-Host "Setup cancelled."; exit 1 }
$installPath = [IO.Path]::GetFullPath($pathBox.Text.Trim())
if ([string]::IsNullOrWhiteSpace($installPath)) { throw "An installation folder is required." }
if ([IO.Path]::GetPathRoot($installPath) -eq $installPath) { throw "Choose a subfolder, not the drive root." }
$protectedRoots = @($env:WINDIR,$env:ProgramFiles) | Where-Object { $_ }
if ($protectedRoots | Where-Object { [IO.Path]::GetFullPath($_).TrimEnd("\") -eq $installPath.TrimEnd("\") }) { throw "Choose a dedicated BTVG:Core folder, not a Windows or Program Files root." }
if ($installPath -eq [IO.Path]::GetFullPath($payloadRoot)) { throw "Choose a destination folder different from the extracted setup package." }
New-Item -ItemType Directory -Path $installPath -Force | Out-Null
Write-Host ("Installing BTVG:Core into " + $installPath) -ForegroundColor Cyan
Get-ChildItem -LiteralPath $payloadRoot -Force | Where-Object { $_.Name -notin @("build",".git") } | ForEach-Object {
    Copy-Item -LiteralPath $_.FullName -Destination $installPath -Recurse -Force
}
New-Item -Path $regPath -Force | Out-Null
Set-ItemProperty -Path $regPath -Name InstallLocation -Value $installPath
$installMarker = [ordered]@{ product="BTVG:Core"; publisher="BTVG95"; version="1.0.011"; installLocation=$installPath }
$installMarker | ConvertTo-Json | Set-Content -LiteralPath (Join-Path $installPath "BTVG-Core.install.json") -Encoding UTF8
$cliPath = Join-Path $installPath "CLI"
$userPath = [Environment]::GetEnvironmentVariable("Path","User")
$parts = @($userPath -split ";" | Where-Object { $_ })
if ($parts -notcontains $cliPath) {
    $newPath = (@($parts) + $cliPath) -join ";"
    [Environment]::SetEnvironmentVariable("Path",$newPath,"User")
}
$uninstallCmd = "powershell.exe -NoProfile -ExecutionPolicy Bypass -File """ + (Join-Path $installPath "installer\uninstall.ps1") + """"
New-Item -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\BTVG-Core" -Force | Out-Null
Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\BTVG-Core" -Name DisplayName -Value "BTVG:Core"
Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\BTVG-Core" -Name DisplayVersion -Value "1.0.011"
Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\BTVG-Core" -Name Publisher -Value "BTVG95"
Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\BTVG-Core" -Name InstallLocation -Value $installPath
Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\BTVG-Core" -Name UninstallString -Value $uninstallCmd
Write-Host ""
Write-Host "BTVG:Core setup files copied and user PATH registered." -ForegroundColor Green
Write-Host "Open a new CMD or PowerShell window, then type: bc"
