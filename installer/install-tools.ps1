[CmdletBinding()]
param()
$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$manifest = Get-Content -LiteralPath (Join-Path $root "tools.json") -Raw | ConvertFrom-Json
$regPath = "HKCU:\Software\BTVG95\BTVG-Core"
$toolRoot = Join-Path $env:ProgramFiles "BTVG95\Tools"
if (Test-Path $regPath) {
    $saved = (Get-ItemProperty $regPath -Name ToolsLocation -ErrorAction SilentlyContinue).ToolsLocation
    if ($saved) { $toolRoot = $saved }
}

$form = New-Object System.Windows.Forms.Form
$form.Text = "BTVG:Core - Install Tools"
$form.StartPosition = "CenterScreen"
$form.Size = New-Object System.Drawing.Size(760,690)
$form.MinimumSize = New-Object System.Drawing.Size(760,690)
$form.BackColor = [System.Drawing.Color]::FromArgb(8,22,45)
$form.ForeColor = [System.Drawing.Color]::White
$form.Font = New-Object System.Drawing.Font("Segoe UI",10)

$title = New-Object System.Windows.Forms.Label
$title.Text = "Install Tools"
$title.Font = New-Object System.Drawing.Font("Segoe UI",22,[System.Drawing.FontStyle]::Bold)
$title.ForeColor = [System.Drawing.Color]::FromArgb(88,220,247)
$title.Location = New-Object System.Drawing.Point(24,18)
$title.Size = New-Object System.Drawing.Size(680,42)
$form.Controls.Add($title)

$subtitle = New-Object System.Windows.Forms.Label
$subtitle.Text = "Select the development tools to install. Checked tools are installed; unchecked tools are skipped."
$subtitle.Location = New-Object System.Drawing.Point(27,66)
$subtitle.Size = New-Object System.Drawing.Size(690,38)
$form.Controls.Add($subtitle)

$list = New-Object System.Windows.Forms.ListView
$list.Location = New-Object System.Drawing.Point(27,112)
$list.Size = New-Object System.Drawing.Size(690,390)
$list.BackColor = [System.Drawing.Color]::FromArgb(14,35,66)
$list.ForeColor = [System.Drawing.Color]::White
$list.BorderStyle = "FixedSingle"
$list.View = [System.Windows.Forms.View]::Details
$list.ShowGroups = $true
$list.CheckBoxes = $true
$list.FullRowSelect = $true
$list.HideSelection = $false
$list.HeaderStyle = [System.Windows.Forms.ColumnHeaderStyle]::None
[void]$list.Columns.Add("Tool",650)
$groupObjects = @{}
$categories = @("Programming Languages","Embedded Development","Web Development","Build Systems & Developer Tools")
foreach ($category in $categories) {
    $group = New-Object System.Windows.Forms.ListViewGroup
    $group.Header = $category
    [void]$list.Groups.Add($group)
    $groupObjects[$category] = $group
}
foreach ($tool in $manifest.tools) {
    $item = New-Object System.Windows.Forms.ListViewItem($tool.name)
    $item.Checked = [bool]$tool.defaultSelected
    $item.Group = $groupObjects[$tool.category]
    [void]$list.Items.Add($item)
}
$form.Controls.Add($list)

$pathLabel = New-Object System.Windows.Forms.Label
$pathLabel.Text = "Development tools folder (package installers may use vendor defaults)"
$pathLabel.Location = New-Object System.Drawing.Point(27,516)
$pathLabel.Size = New-Object System.Drawing.Size(680,22)
$form.Controls.Add($pathLabel)

$pathBox = New-Object System.Windows.Forms.TextBox
$pathBox.Location = New-Object System.Drawing.Point(27,542)
$pathBox.Size = New-Object System.Drawing.Size(560,27)
$pathBox.Text = $toolRoot
$form.Controls.Add($pathBox)

$browse = New-Object System.Windows.Forms.Button
$browse.Text = "Browse..."
$browse.Location = New-Object System.Drawing.Point(597,540)
$browse.Size = New-Object System.Drawing.Size(120,30)
$browse.Add_Click({
    $dialog = New-Object System.Windows.Forms.FolderBrowserDialog
    $dialog.Description = "Choose the BTVG:Core development tools folder"
    $dialog.SelectedPath = $pathBox.Text
    $dialog.ShowNewFolderButton = $true
    if ($dialog.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) { $pathBox.Text = $dialog.SelectedPath }
})
$form.Controls.Add($browse)

$selectAll = New-Object System.Windows.Forms.Button
$selectAll.Text = "Select All"
$selectAll.Location = New-Object System.Drawing.Point(27,610)
$selectAll.Size = New-Object System.Drawing.Size(100,30)
$selectAll.Add_Click({ foreach ($item in $list.Items) { $item.Checked = $true } })
$form.Controls.Add($selectAll)

$clear = New-Object System.Windows.Forms.Button
$clear.Text = "Clear All"
$clear.Location = New-Object System.Drawing.Point(135,610)
$clear.Size = New-Object System.Drawing.Size(100,30)
$clear.Add_Click({ foreach ($item in $list.Items) { $item.Checked = $false } })
$form.Controls.Add($clear)

$install = New-Object System.Windows.Forms.Button
$install.Text = "Install Selected"
$install.Location = New-Object System.Drawing.Point(572,610)
$install.Size = New-Object System.Drawing.Size(145,30)
$install.BackColor = [System.Drawing.Color]::FromArgb(75,205,235)
$install.ForeColor = [System.Drawing.Color]::FromArgb(5,20,40)
$install.DialogResult = [System.Windows.Forms.DialogResult]::OK
$form.AcceptButton = $install
$form.Controls.Add($install)

if ($form.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) { Write-Host "Install Tools cancelled."; exit 1 }
$selectedNames = @()
foreach ($item in $list.Items) { if ($item.Checked) { $selectedNames += [string]$item.Text } }
if (-not $selectedNames) { Write-Host "No tools selected. Nothing was installed."; exit 0 }

$toolRoot = $pathBox.Text.Trim()
if ([string]::IsNullOrWhiteSpace($toolRoot)) { throw "Choose a tools installation directory." }
New-Item -ItemType Directory -Path $toolRoot -Force | Out-Null
New-Item -Path $regPath -Force | Out-Null
Set-ItemProperty -Path $regPath -Name ToolsLocation -Value $toolRoot

$report = New-Object System.Collections.Generic.List[string]
$report.Add("BTVG:Core v$($manifest.version) - Install Tools report")
$report.Add("Selected tools folder: $toolRoot")
$report.Add("")
$owned = @()
$installedIds = @{}
$commandMap = @{
    "Python"="python"; "C"="cl"; "C++"="cl"; "Arduino CLI"="arduino-cli"
    "Node.js"="node"; "Git"="git"; "CMake"="cmake"; "PlatformIO"="pio"
    "Go"="go"; "Java"="java"; "Rust"="rustc"; "Perl"="perl"; "Ruby"="ruby"
    "PHP"="php"; "Dart"="dart"; "R"="R"; "Ninja"="ninja"; "LLVM / Clang"="clang"
    "GDB debugger"="gdb"; "C#"="dotnet"; ".NET SDK"="dotnet"
}
$winget = Get-Command winget.exe -ErrorAction SilentlyContinue
foreach ($name in $selectedNames) {
    $tool = $manifest.tools | Where-Object { $_.name -eq $name } | Select-Object -First 1
    Write-Host ""
    Write-Host ("==== " + $tool.name + " ====") -ForegroundColor Cyan
    $status = "NOT INSTALLED"
    $location = "Not installed"
    try {
        switch ($tool.manager) {
            "winget" {
                if (-not $winget) { throw "winget is unavailable. Install or update Windows App Installer, then retry." }
                if (-not $installedIds.ContainsKey($tool.packageId)) {
                    Write-Host ("Checking whether " + $tool.packageId + " is already installed...")
                    $existing = & winget.exe list --id $tool.packageId --exact --source winget 2>&1
                    $wasInstalled = (($existing | Out-String) -match [regex]::Escape($tool.packageId))
                    if ($wasInstalled) {
                        $installedIds[$tool.packageId] = "existing"
                    } else {
                        Write-Host ("Installing " + $tool.packageId + " with Windows Package Manager...")
                        if ($tool.packageId -eq "Microsoft.VisualStudio.2022.BuildTools") {
                            & winget.exe install --id $tool.packageId --exact --source winget --override "--wait --quiet --add Microsoft.VisualStudio.Workload.VCTools --includeRecommended" --accept-source-agreements --accept-package-agreements
                        } else {
                            & winget.exe install --id $tool.packageId --exact --source winget --accept-source-agreements --accept-package-agreements
                        }
                        if ($LASTEXITCODE -ne 0) { throw ("winget returned exit code " + $LASTEXITCODE) }
                        $installedIds[$tool.packageId] = "new"
                        $owned += [pscustomobject]@{ name=$tool.name; manager="winget"; packageId=$tool.packageId }
                        $env:Path = [Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [Environment]::GetEnvironmentVariable("Path","User")
                    }
                }
                if ($installedIds[$tool.packageId] -eq "existing") {
                    $status = "ALREADY INSTALLED - NOT MANAGED"
                    $location = "Detected by winget. BTVG:Core will not remove this pre-existing package."
                } else {
                    $status = "INSTALLED / PACKAGE MANAGER"
                    $location = "Managed by winget; executable location is resolved through PATH or the package's vendor default."
                }
                $commandName = $commandMap[$tool.name]
                if ($commandName) {
                    $detectedCommand = Get-Command $commandName -ErrorAction SilentlyContinue | Select-Object -First 1
                    if ($detectedCommand) { $location = $detectedCommand.Source }
                }
            }
            "npm" {
                if (-not (Get-Command npm -ErrorAction SilentlyContinue)) { throw "Node.js/npm is required. Select Node.js and run this wizard again." }
                $existing = & npm list --global --depth=0 $tool.packageId 2>$null
                if ($LASTEXITCODE -eq 0) {
                    $status = "ALREADY INSTALLED - NOT MANAGED"
                    $location = (& npm root --global 2>$null | Select-Object -First 1)
                } else {
                    Write-Host ("Installing npm package " + $tool.packageId + "...")
                    & npm install --global $tool.packageId
                    if ($LASTEXITCODE -ne 0) { throw ("npm returned exit code " + $LASTEXITCODE) }
                    $status = "INSTALLED"
                    $location = (& npm root --global 2>$null | Select-Object -First 1)
                    $owned += [pscustomobject]@{ name=$tool.name; manager="npm"; packageId=$tool.packageId }
                }
            }
            "pip" {
                if (-not (Get-Command python -ErrorAction SilentlyContinue)) { throw "Python is required. Select Python and run this wizard again." }
                $newCount = 0
                foreach ($pkg in ($tool.packageId -split " ")) {
                    & python -m pip show $pkg *> $null
                    if ($LASTEXITCODE -eq 0) {
                        Write-Host ($pkg + " is already installed; leaving it unmanaged.")
                    } else {
                        Write-Host ("Installing Python package " + $pkg + "...")
                        & python -m pip install --upgrade $pkg
                        if ($LASTEXITCODE -ne 0) { throw ("pip failed for " + $pkg) }
                        $owned += [pscustomobject]@{ name=$tool.name; manager="pip"; packageId=$pkg }
                        $newCount++
                    }
                }
                $status = if ($newCount -gt 0) { "INSTALLED" } else { "ALREADY INSTALLED - NOT MANAGED" }
                $location = (& python -m site --user-site | Select-Object -First 1)
            }
            "bundled" {
                if (-not (Get-Command node -ErrorAction SilentlyContinue)) { throw "Node.js was not detected; npm and JavaScript runtime are bundled with Node.js." }
                $status = "AVAILABLE"
                $location = (Get-Command node).Source
            }
            ".NET" {
                if (-not (Get-Command dotnet -ErrorAction SilentlyContinue)) { throw ".NET SDK is not installed. Select .NET SDK and run the wizard again." }
                $status = "AVAILABLE"
                $location = (Get-Command dotnet).Source
            }
            default { throw "No verified unattended installer adapter is configured for this tool yet. No files were changed for it." }
        }
    } catch {
        Write-Host ("FAILED / NEEDS SETUP: " + $_.Exception.Message) -ForegroundColor Yellow
        $status = "FAILED / NEEDS SETUP"
        $location = $_.Exception.Message
    }
    $report.Add(("{0} : {1}" -f $tool.name,$status))
    $report.Add(("  Location/details: {0}" -f $location))
}
$inventory = Join-Path $env:ProgramData "BTVG95\BTVG-Core\managed-tools.json"
New-Item -ItemType Directory -Path (Split-Path $inventory -Parent) -Force | Out-Null
$owned | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $inventory -Encoding UTF8
$reportPath = Join-Path $env:TEMP "BTVG-Core-install-report.txt"
$report | Set-Content -LiteralPath $reportPath -Encoding UTF8
Write-Host ""
Write-Host "Installation session finished. Opening Command Prompt with the location report..." -ForegroundColor Green
Start-Process -FilePath "cmd.exe" -ArgumentList @("/k",("type """ + $reportPath + """"))
