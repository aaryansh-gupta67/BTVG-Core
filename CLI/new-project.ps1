$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.Windows.Forms
function Get-Folder([string]$Description, [string]$InitialPath) {
    $dialog = New-Object System.Windows.Forms.FolderBrowserDialog
    $dialog.Description = $Description
    $dialog.SelectedPath = $InitialPath
    $dialog.ShowNewFolderButton = $true
    if ($dialog.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) { return $dialog.SelectedPath }
    return $null
}
$name = Read-Host "Project / sketch name"
if ([string]::IsNullOrWhiteSpace($name)) { throw "A project name is required." }
if ($name -notmatch '^[A-Za-z0-9][A-Za-z0-9 _.-]*$') { throw "Use letters, numbers, spaces, dots, underscores or hyphens in the project name." }
$base = Get-Folder "Choose the parent folder for your BTVG:Core project" ([Environment]::GetFolderPath("MyDocuments"))
if (-not $base) { Write-Host "Project creation cancelled."; exit 1 }
$project = Join-Path $base $name
if (Test-Path $project) { throw "The project folder already exists: $project" }
$directories = @("src","firmware","include","libraries","assets","build")
foreach ($dir in $directories) { New-Item -ItemType Directory -Path (Join-Path $project $dir) -Force | Out-Null }
$nl = [Environment]::NewLine
$sourceTemplates = [ordered]@{
    "main.c" = "/* C source entry point for " + $name + " */"
    "main.cpp" = "// C++ source entry point for " + $name
    "main.py" = "# Python source entry point for " + $name
    "main.js" = "// JavaScript source entry point for " + $name
    "main.ts" = "// TypeScript source entry point for " + $name
    "Main.java" = "class Main { public static void main(String[] args) { System.out.println(args.length); } }"
    "Program.cs" = "Console.WriteLine(Environment.Version);"
    "main.rs" = "fn main() { println!(\"{}\", 1); }"
    "main.go" = "package main" + $nl + "func main() {}"
    "index.php" = "<?php // PHP source entry point for " + $name
    "main.rb" = "puts '" + $name + "'"
    "main.swift" = "print('" + $name + "')"
    "Main.kt" = "fun main() { println(1) }"
    "main.dart" = "void main() { print(1); }"
    "main.lua" = "print(1)"
    "main.r" = "print(1)"
    "main.pl" = "print '" + $name + "\n';"
    "main.asm" = "; Assembly source entry point for " + $name
    ($name + ".ino") = "void setup() {}" + $nl + "void loop() {}"
    "index.html" = "<!doctype html><html><head><link rel='stylesheet' href='style.css'></head><body><h1>" + $name + "</h1></body></html>"
    "style.css" = "body { font-family: sans-serif; }"
    "schema.sql" = "-- SQL schema for " + $name
}
foreach ($entry in $sourceTemplates.GetEnumerator()) {
    Set-Content -LiteralPath (Join-Path $src $entry.Key) -Value $entry.Value -Encoding UTF8
}
$cdsText = "// BTVG:Core complete sketch: " + $name + $nl + "// Add selected language source files under src/." + $nl
Set-Content -LiteralPath (Join-Path $project ($name + ".cds")) -Value $cdsText -Encoding UTF8
$fwText = "# BTVG:Core firmware project" + $nl + "# Project: " + $name + $nl + "# Sources: ../src/" + $nl + "# Compiled output: " + $name + ".sdcs" + $nl + "# Select a compatible board and toolchain before building." + $nl
Set-Content -LiteralPath (Join-Path (Join-Path $project "firmware") ($name + ".fwcds")) -Value $fwText -Encoding UTF8
Set-Content -LiteralPath (Join-Path (Join-Path $project "firmware") "README.md") -Value "The compiled .sdcs binary is generated here after a successful target-specific build. It is not created as an empty placeholder." -Encoding UTF8
Set-Content -LiteralPath (Join-Path $project "README.md") -Value ("# " + $name + $nl + $nl + "BTVG:Core project. Main descriptor: " + $name + ".cds. Firmware project: firmware/" + $name + ".fwcds.") -Encoding UTF8
$projectRegistry = "HKCU:\Software\BTVG95\BTVG-Core\Projects"
New-Item -Path $projectRegistry -Force | Out-Null
$projectId = [Guid]::NewGuid().ToString("N")
New-ItemProperty -Path $projectRegistry -Name $projectId -Value $project -PropertyType String -Force | Out-Null
Write-Host ""
Write-Host "Project created:" -ForegroundColor Green
Write-Host $project
Write-Host ("  " + $name + ".cds")
Write-Host ("  firmware\" + $name + ".fwcds")
Write-Host "  src\ include\ libraries\ assets\ build\"
