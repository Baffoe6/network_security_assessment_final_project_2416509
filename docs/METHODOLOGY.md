# Assessment Methodology

Alignment with NIST SP 800-115 (Technical Guide to Information Security Testing), OWASP Testing Guide, and common penetration testing phases.

---

## NIST SP 800-115 phases

| Phase | Activities | Project mapping |
|-------|------------|------------------|
| Planning | Scope, rules of engagement, authorisation | `target.txt`, `docs/AUTHORISATION_SCOPE.md`, report §1 |
| Discovery | Reconnaissance, port/service identification | `notes/passive_recon.md`, `notes/active_recon.md`, `scripts/run-nmap-*.ps1` |
| Attack | Vulnerability scanning, exploitation (if authorised) | `scripts/run-nmap-vuln.ps1`, Metasploit/Burp (optional), `notes/findings.md` |
| Reporting | Findings, risk, recommendations | `report/`, `notes/findings.md` |

---

## Testing phases (detailed)

### 1. Planning and scoping
- Define target(s): 10.128.153.162 (TryHackMe).
- Document authorisation: TryHackMe platform and room.
- Define in-scope and out-of-scope actions (e.g. no DoS, no testing of other users’ machines).
- Document in report Introduction and in `AUTHORISATION_SCOPE.md`.

### 2. Reconnaissance
- Passive: WHOIS, DNS (nslookup, dig) → `notes/passive_recon.md`.
- Active: Ping, traceroute, Nmap host/port discovery → `notes/active_recon.md`, `scans/`.

### 3. Scanning and enumeration
- Port scan (quick, basic, or full) → `scans/nmap_*.txt`.
- Service/version detection → `notes/protocols.md`.
- Vulnerability scanning (Nmap NSE vuln, OpenVAS/Nessus) → `scans/`, `notes/findings.md`.

### 4. Vulnerability analysis
- Classify each finding: severity, CVSS, STRIDE, MITRE ATT&CK.
- Validate critical findings (reduce false positives).
- Document evidence path for every finding.

### 5. Exploitation (optional, authorised only)
- Only in lab/authorised environment (e.g. TryHackMe room).
- Use Metasploit, Burp, or other tools per scope.
- Log commands and save screenshots to `scans/`, `screenshots/`.

### 6. Reporting and recommendations
- Findings table and narrative (report §3).
- Risk assessment (report §4).
- Prioritised recommendations (report §5).
- Ethical/legal reflection (report §6).

---

## OWASP Testing Guide mapping (web only)

If the target runs web applications (HTTP/HTTPS), you can align with OWASP:

- WSTG-INFO-01 – Reconnaissance  
- WSTG-INFO-02 – Fingerprint web server  
- WSTG-CONF-01 – Test network infrastructure configuration  
- WSTG-ATHN-01 – Test password policy  
- WSTG-ATHZ-01 – Test access control  

Reference: [OWASP WSTG](https://owasp.org/www-project-web-security-testing-guide/).

---

## Data collection and validation

- Collection: All scan output saved to `scans/` with timestamps; screenshots to `screenshots/`; findings to `notes/findings.md`.
- Validation: Re-run critical checks where possible; note any false positives in findings.
- Integrity: Do not alter raw scan files; reference them by filename in the report.
