# Nmap vulnerability script scan - authorised assessment only
# Requires: nmap with nse scripts (vuln category)

$Target = "10.128.153.162"
$ScanDir = Join-Path $PSScriptRoot "..\scans"
$Timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$OutPrefix = "nmap_vuln_$Timestamp"

if (-not (Test-Path $ScanDir)) { New-Item -ItemType Directory -Path $ScanDir -Force | Out-Null }

Write-Host "Running vuln script scan against $Target (authorised). Output: $ScanDir\$OutPrefix.*"
nmap -sV --script vuln -oN "$ScanDir\$OutPrefix.txt" -oX "$ScanDir\$OutPrefix.xml" $Target
Write-Host "Done. Check $ScanDir for results."
