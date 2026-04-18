# Basic Nmap scan for authorised assessment - Network Security Project
# Target: 10.128.153.162 (load from target.txt or set below)
# Run only within authorised scope and with permission.

$Target = "10.128.153.162"
$ScanDir = Join-Path $PSScriptRoot "..\scans"
$Timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$OutPrefix = "nmap_basic_$Timestamp"

if (-not (Test-Path $ScanDir)) { New-Item -ItemType Directory -Path $ScanDir -Force | Out-Null }

Write-Host "Running authorised scan against $Target. Output: $ScanDir\$OutPrefix.*"
# -sV: version detection, -sC: default scripts, -oN: normal output, -oX: XML for parsing
nmap -sV -sC -oN "$ScanDir\$OutPrefix.txt" -oX "$ScanDir\$OutPrefix.xml" $Target
Write-Host "Done. Check $ScanDir for $OutPrefix.txt and $OutPrefix.xml"
