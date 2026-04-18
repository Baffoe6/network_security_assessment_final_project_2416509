# Security Testing Tools – Quick Guide

What to use when, and where to save output for the artefact.

---

## Nmap

| Use | When | Scripts / command | Output location |
|-----|------|-------------------|------------------|
| Host discovery | Start of assessment | `nmap -sn 10.128.153.162` | `scans/` (or use `run-nmap-quick.ps1`) |
| Port scan | Find open ports | `-sV -sC` (version + default scripts) | `scans/nmap_basic_*.txt` |
| Vuln scripts | After ports known | `--script vuln` | `scans/nmap_vuln_*.txt` |
| Full ports | When quick scan may miss services | `-p-` (all TCP ports) | `scans/nmap_full_tcp_*.txt` |

Project scripts: `scripts/run-nmap-quick.ps1`, `run-nmap-basic.ps1`, `run-nmap-vuln.ps1`, `run-nmap-full.ps1`, `run-all-scans.ps1`.

---

## Vulnerability scanners (optional)

| Tool | Use | Output for artefact |
|------|-----|----------------------|
| OpenVAS | Full vulnerability scan, CVE mapping | Export PDF/HTML report → `scans/openvas_10.128.153.162_*.html` |
| Nessus | Similar to OpenVAS, commercial/free tier | Export report → `scans/nessus_*.html` or similar |

Document findings in `notes/findings.md` with CVSS and evidence path.

---

## Penetration testing (optional, authorised only)

| Tool | Use | Evidence to save |
|------|-----|-------------------|
| Metasploit | Exploitation, post-exploitation modules | Screenshots of exploit runs, `screenshots/metasploit_*.png`; log output in `scans/` if needed |
| Burp Suite | Web app testing (proxy, scanner, repeater) | Screenshots of findings, save project/state if required |
| OWASP Juice Shop | Deliberately vulnerable app (if room uses it) | Screenshots of completed challenges or findings |

Only use within TryHackMe room scope and authorisation.

---

## Reconnaissance (command-line)

| Tool | Command example | Document in |
|------|-----------------|-------------|
| ping | `ping -n 4 10.128.153.162` | `notes/active_recon.md` |
| traceroute / tracert | `tracert 10.128.153.162` | `notes/active_recon.md` |
| whois | `whois <domain>` | `notes/passive_recon.md` |
| nslookup / dig | `nslookup 10.128.153.162` | `notes/passive_recon.md` |

---

## Firewall / IDS / SIEM (if in scope)

If your assessment includes configuring or monitoring security controls (e.g. in Packet Tracer, GNS3, or a lab):

- Firewall: Rule sets, screenshots of allowed/denied traffic.
- IDS/IPS: Alert screenshots, rule tuning.
- SIEM: Sample dashboards or alerts.

Save screenshots to `screenshots/` and reference in the report. Document in methodology (report §2) and recommendations (§5) if relevant.
