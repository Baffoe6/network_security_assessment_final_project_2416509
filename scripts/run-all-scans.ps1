# Run all Nmap scans in sequence - authorised assessment only
# Target: 10.128.153.162 (TryHackMe). Ensure Nmap is in PATH.

$ErrorActionPreference = "Stop"
$ProjectRoot = Split-Path $PSScriptRoot -Parent
$Target = "10.128.153.162"

Write-Host "=== Network Security Assessment - Nmap scan suite ==="
Write-Host "Target: $Target (TryHackMe lab)"
Write-Host ""

# 1. Quick (ping + top 100 ports)
Write-Host "[1/3] Quick scan (host + top ports)..."
& (Join-Path $PSScriptRoot "run-nmap-quick.ps1")
if ($LASTEXITCODE -ne 0) { Write-Warning "Quick scan had issues (exit $LASTEXITCODE). Continuing." }
Write-Host ""

# 2. Basic (version + default scripts)
Write-Host "[2/3] Basic scan (version + default scripts)..."
& (Join-Path $PSScriptRoot "run-nmap-basic.ps1")
if ($LASTEXITCODE -ne 0) { Write-Warning "Basic scan had issues. Continuing." }
Write-Host ""

# 3. Vulnerability scripts
Write-Host "[3/3] Vulnerability script scan..."
& (Join-Path $PSScriptRoot "run-nmap-vuln.ps1")
if ($LASTEXITCODE -ne 0) { Write-Warning "Vuln scan had issues." }
Write-Host ""

Write-Host "=== All scans complete. Check the scans\ folder for output. ==="
Write-Host "Next: document results in notes\active_recon.md, notes\protocols.md, notes\findings.md"
