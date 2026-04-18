# Scan Scripts

All scripts target 10.128.153.162 (TryHackMe) and write output to `../scans/` with timestamps. Run only with authorisation.

## Scripts

| Script | Purpose | Speed | Output |
|--------|---------|--------|--------|
| run-nmap-quick.ps1 | Host discovery (ping) + top 100 ports, version | Fast | `nmap_quick_.txt`, `ping_.txt` |
| run-nmap-basic.ps1 | All ports from quick + version + default NSE scripts | Medium | `nmap_basic_*.txt`, `.xml` |
| run-nmap-vuln.ps1 | Version + NSE vuln category scripts | Slower | `nmap_vuln_*.txt`, `.xml` |
| run-nmap-full.ps1 | Full TCP port range (1–65535), version, default scripts | Slow | `nmap_full_tcp_*.txt`, `.xml` |
| run-all-scans.ps1 | Runs quick → basic → vuln in sequence | ~10–30 min | All of the above |

## Usage (PowerShell)

From project root:

```powershell
cd c:\Users\BAFFO\Downloads\NetworkSecurityProject
.\scripts\run-nmap-quick.ps1
.\scripts\run-nmap-basic.ps1
.\scripts\run-nmap-vuln.ps1
# Or run all three:
.\scripts\run-all-scans.ps1
# Full port scan (optional, when you need every port):
.\scripts\run-nmap-full.ps1
```

## Requirements

- Nmap installed and on PATH ([nmap.org](https://nmap.org))
- Execution policy: if scripts are blocked, run `Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned` once

## Changing the target

Edit the `$Target = "10.128.153.162"` line at the top of each script, or use the same IP from `../target.txt`. Do not scan hosts outside your authorised scope.
