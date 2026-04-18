# Full TCP port scan (all 65535 ports) - authorised assessment only
# Slower; use when you need comprehensive port discovery.
# Target: 10.128.153.162 (TryHackMe)

$Target = "10.128.153.162"
$ScanDir = Join-Path $PSScriptRoot "..\scans"
$Timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$OutPrefix = "nmap_full_tcp_$Timestamp"

if (-not (Test-Path $ScanDir)) { New-Item -ItemType Directory -Path $ScanDir -Force | Out-Null }

Write-Host "Full TCP scan against $Target (authorised). This may take several minutes."
Write-Host "Output: $ScanDir\$OutPrefix.*"
nmap -p- -sV -sC -oN "$ScanDir\$OutPrefix.txt" -oX "$ScanDir\$OutPrefix.xml" $Target
Write-Host "Done. Check $ScanDir for $OutPrefix.txt and $OutPrefix.xml"
