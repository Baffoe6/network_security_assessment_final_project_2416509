# Network Security Project – Notes

Notes and working data for the security assessment. Target: 10.128.153.162 (TryHackMe lab).

## Files in this folder

| File | Purpose |
|------|--------|
| passive_recon.md | Passive reconnaissance: whois, DNS (nslookup, dig). Commands and findings. |
| active_recon.md | Active recon: ping, traceroute, Nmap host/port discovery. Commands and findings. |
| protocols.md | Protocol and service analysis (HTTP, SSH, FTP, etc.) and security notes. |
| findings.md | Vulnerability log with CVSS, STRIDE, MITRE ATT&CK and evidence links. |

## Suggested workflow

1. Passive recon → Fill `passive_recon.md` (DNS/whois if applicable; TryHackMe IPs often have no public DNS).
2. Active recon → Run Nmap scripts from `../scripts/`, then document in `active_recon.md` and `protocols.md`.
3. Vulnerability scanning → Run vuln scans; log each finding in `findings.md` with evidence path and severity.
4. Report → Use `../report/ReportTemplate.md` and `FinalReportDraft.md`; reference these notes and `../scans/`, `../screenshots/`.

Keep all evidence paths relative to the project root. Prefer citing `nsecproj_evidence/` for TryHackMe raw outputs (e.g. `nsecproj_evidence/nmap_vuln_scripts.txt`, `nsecproj_evidence/whois_10.128.153.162.txt`) and `screenshots/` for terminal screenshots (e.g. `screenshots/nmap_ports_reason_10.128.153.162.png`). Local Nmap runs: `scans/nmap_basic_*.txt`.
