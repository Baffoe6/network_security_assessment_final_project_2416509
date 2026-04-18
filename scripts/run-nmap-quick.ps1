# Quick Nmap discovery (ping + top ports) - for authorised scope only

$Target = "10.128.153.162"
$ScanDir = Join-Path $PSScriptRoot "..\scans"
$Timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$OutPrefix = "nmap_quick_$Timestamp"

if (-not (Test-Path $ScanDir)) { New-Item -ItemType Directory -Path $ScanDir -Force | Out-Null }

Write-Host "Quick scan $Target -> $ScanDir\$OutPrefix.txt"
nmap -sn $Target -oN "$ScanDir\ping_$Timestamp.txt"
nmap -F -sV -oN "$ScanDir\$OutPrefix.txt" -oX "$ScanDir\$OutPrefix.xml" $Target
Write-Host "Done."
