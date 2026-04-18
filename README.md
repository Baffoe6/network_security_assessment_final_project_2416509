# Network Security Assessment — Final Project

Module: CSO7017 — Network Security  
Student Number: 2416509  
Student Name: Lord Kingsley Baffoe  
Assessment Date: April 2026

---

## Overview

This repository contains the complete deliverables for a structured network security assessment of a Linux-based host within a TryHackMe laboratory environment. The project comprises a technical artefact (security testing evidence, defensive configuration, and Cisco Packet Tracer network design) and a written report aligned with NIST SP 800-115, ISO/IEC 27005, ISO/IEC 27001, OWASP WSTG, and the MITRE ATT&CK framework.

| | |
|---|---|
| Target | 10.128.153.162 (debra2.thm.local) |
| Environment | TryHackMe Laboratory |
| Authorisation | TryHackMe platform terms of service |

---

## Repository Structure

```
├── report/
│   ├── FinalReportDraft.md          # Final report (Markdown source)
│   ├── final_report_*.pdf           # Final report (PDF submission)
│   └── ReportTemplate.md            # Report template with word guidance
│
├── nsecproj_evidence/               # Raw scan outputs (.txt, .xml)
│   ├── EVIDENCE_INDEX.md            # Cross-reference index for all evidence
│   ├── nmap_*.txt / .xml            # Nmap port, version, vuln, OS scans
│   ├── smtp_starttls_test.txt       # OpenSSL SMTP STARTTLS verification
│   ├── whois / nslookup / dig       # Passive reconnaissance outputs
│   └── http_head.txt / whatweb.txt  # HTTP header and web fingerprinting
│
├── screenshots/                     # All screenshot evidence
│   ├── README.md                    # Full inventory and checklist
│   ├── nmap_, openssl_, http_*    # Offensive testing evidence
│   ├── Topology.png                 # Packet Tracer — network topology
│   ├── VLAN_Config.png              # Packet Tracer — VLAN segmentation
│   ├── Router_Subinterfaces.png     # Packet Tracer — inter-VLAN routing
│   ├── ACL_*.png                    # Packet Tracer — ACL access control tests
│   └── VPN_*.png                    # Packet Tracer — site-to-site VPN evidence
│
├── docs/
│   ├── defensive_controls.md        # Proposed defensive configurations (F1–F7)
│   ├── METHODOLOGY.md               # NIST SP 800-115 methodology mapping
│   ├── RISK_MATRIX.md               # ISO/IEC 27005 risk matrix
│   ├── REFERENCES.md                # Academic and industry references
│   ├── TOOLS.md                     # Tool selection and rationale
│   └── AUTHORISATION_SCOPE.md       # Scope definition and authorisation
│
├── notes/
│   ├── passive_recon.md             # WHOIS, DNS, PTR reconnaissance
│   ├── active_recon.md              # Nmap scanning and enumeration
│   ├── protocols.md                 # Service/protocol analysis
│   ├── findings.md                  # Vulnerability findings log
│   └── penetration_testing.md       # Penetration testing methodology
│
├── scripts/                         # Nmap automation scripts (PowerShell)
│   ├── run-all-scans.ps1            # Run all scans sequentially
│   ├── run-nmap-quick.ps1           # Quick TCP top-ports scan
│   ├── run-nmap-basic.ps1           # Service/version detection
│   ├── run-nmap-vuln.ps1            # NSE vulnerability scripting
│   └── run-nmap-full.ps1            # Full scan (OS, versions, scripts)
│
├── diagrams/                        # Draw.io source files
│   ├── network_topology.drawio
│   ├── attack_path_f4.drawio
│   └── defensive_architecture.drawio
│
├── scans/                           # Additional scan result storage
├── target.txt                       # In-scope target IP
├── ARTEFACT_README.md               # Artefact procedures and boundaries
└── SUBMISSION_CHECKLIST.md          # Pre-submission checklist
```

---

## Key Findings

Seven findings were identified during the assessment:

| ID | Finding | Severity | Risk Score |
|----|---------|----------|------------|
| F4 | SMTP STARTTLS anonymous Diffie-Hellman (MITM) | High | 16 |
| F1 | Plaintext services (HTTP, SMTP, POP3, IMAP) | Medium | 12 |
| F2 | rpcbind exposed on TCP 111 | Medium | 9 |
| F3 | OpenSSH 9.2p1 CVE matches (unconfirmed) | Info | 8 |
| F5 | nginx 1.22.1 CVE matches (unconfirmed) | Info | 6 |
| F7 | Self-signed TLS certificates | Low | 4 |
| F6 | False positive (Apache CVE on nginx) | N/A | — |

---

## Frameworks and Standards Applied

- NIST SP 800-115 — Testing methodology (Planning → Discovery → Attack → Reporting)
- ISO/IEC 27005:2018 — Risk assessment (5×5 likelihood × impact matrix)
- ISO/IEC 27001:2022 — Information security controls alignment
- OWASP WSTG v4.2 — Web security testing (WSTG-CONF-01, WSTG-CRYP-01)
- MITRE ATT&CK — Threat technique mapping (T1046, T1557, T1190, T1110)
- CVSS v3.1 — Vulnerability scoring
- STRIDE — Threat classification

---

## Defensive Artefact

The artefact includes:

1. Host-level hardening — UFW firewall rules, Postfix TLS, nginx HTTPS + security headers, Dovecot TLS-only, SSH hardening, fail2ban IDS (`docs/defensive_controls.md`)
2. Network segmentation — Cisco Packet Tracer design with VLANs, router-on-a-stick, and ACLs enforcing least-privilege inter-VLAN access (Appendix B)
3. Site-to-site VPN — Simulated IPsec VPN between HQ and branch office (Appendix B)
4. Monitoring — rsyslog SIEM forwarding, Snort/Suricata IDS rules

---

## Ethical and Legal Compliance

All testing was conducted within the authorised TryHackMe laboratory scope in compliance with:

- Computer Misuse Act 1990 (Sections 1–3)
- UK GDPR (Article 32)
- (ISC)² Code of Ethics
- ISACA Code of Professional Ethics

No out-of-scope systems were accessed. See `docs/AUTHORISATION_SCOPE.md` and report §6.

---

## Requirements

- Nmap on PATH ([nmap.org](https://nmap.org)).
- PowerShell (Windows); for Linux/Mac use the same Nmap commands from `scripts/` and save to `scans/`.
- Testing only within authorised scope (TryHackMe lab).

---

## Keeping the project clean

- `.gitignore` – Ignores OS/editor junk (Thumbs.db, .DS_Store, .bak, .tmp, *~) so they don’t get committed. Evidence folders (`nsecproj_evidence/`, `screenshots/`, `scans/`) are not ignored.
- No temp files – The project has no backup or cache directories; all content is intentional (evidence, notes, report, scripts, docs).
- Before packaging – Zip only the project folder; exclude `.git` if the brief says “artefact only.” Keep `nsecproj_evidence/`, `screenshots/`, `notes/`, `report/`, and README files.
