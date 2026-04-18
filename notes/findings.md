# Vulnerability Findings Log

Target: 10.128.153.162 (TryHackMe lab)  
Frameworks: CVSS 3.x, STRIDE, MITRE ATT&CK

---

## Quick reference

CVSS 3.x severity: None (0.0) | Low (0.1–3.9) | Medium (4.0–6.9) | High (7.0–8.9) | Critical (9.0–10.0)  
STRIDE: Spoofing | Tampering | Repudiation | Information disclosure | Denial of service | Elevation of privilege  
Common MITRE ATT&CK (examples): T1190 – Exploit Public-Facing Application; T1110 – Brute Force; T1046 – Network Service Discovery; T1530 – Data from Cloud Storage; T1080 – Taint Shared Content.

---

## Finding template (copy per finding)

### F1: [Vulnerability title]

- Description:  
- Evidence: (file path e.g. `scans/nmap_*.txt`, `screenshots/xxx.png`)  
- CVSS: Score __ / Severity (Critical|High|Medium|Low|Info)  
  - Vector (optional): e.g. CVSS:3.1/AV:N/AC:L/PR:N/UI:N/S:U/C:H/I:N/A:N  
- STRIDE: [Spoofing|Tampering|Repudiation|Information disclosure|DoS|Elevation of privilege]  
- MITRE ATT&CK: Technique ID (e.g. T1190)  
- Impact:  
- Recommendation:  

---

## Example finding (replace with your own)

### F0: Example – SSH version with known CVE (template only)

- Description: Nmap version detection reports OpenSSH 7.4 with a known CVE (example only; replace with actual banner/CVE from your scan).  
- Evidence: `scans/nmap_basic_20250319-120000.txt`, `screenshots/nmap_ssh_version.png`  
- CVSS: 7.5 / High (example)  
  - Vector (optional): CVSS:3.1/AV:N/AC:L/PR:N/UI:N/S:U/C:H/I:N/A:N  
- STRIDE: Elevation of privilege, Information disclosure  
- MITRE ATT&CK: T1190 (Exploit Public-Facing Application)  
- Impact: Remote exploitation may allow unauthorised access or information disclosure.  
- Recommendation: Upgrade SSH to a patched version; restrict SSH access by firewall or VPN.

---

## Findings (from collected evidence)

### F1: Plaintext services exposed (HTTP/80 and mail ports 25/110/143)

- Description: The target exposes multiple plaintext services: HTTP on port 80 (nginx) and mail services on ports 25 (SMTP), 110 (POP3), and 143 (IMAP). Although encrypted alternatives exist for mail (IMAPS 993, POP3S 995), plaintext ports remain available and increase the risk of credential interception and information disclosure on untrusted networks.
- Evidence: `nsecproj_evidence/nmap_versions_scans.txt`, `nsecproj_evidence/nmap_topports_reason.txt`; `screenshots/nmap_ports_reason_10.128.153.162.png`, `screenshots/nmap_versions_10.128.153.162.png` (nginx/Postfix/Dovecot banners)
- CVSS: 6.5 / Medium (configuration exposure; score can be adjusted based on whether credentials are used and network trust assumptions)
  - Vector (suggested): CVSS:3.1/AV:N/AC:L/PR:N/UI:N/S:U/C:L/I:N/A:N
- STRIDE: Information disclosure
- MITRE ATT&CK: T1046 (Network Service Discovery)
- Impact: Potential exposure of credentials and sensitive mail/web traffic; increases attack surface for brute-force or downgrade attacks (e.g., use of plaintext login if users connect without TLS).
- Recommendation: Enforce TLS-only access where feasible: redirect/upgrade to HTTPS (if supported), disable or firewall plaintext mail ports (25/110/143) if not required, and require STARTTLS/TLS. Restrict access to mail/SSH to trusted subnets (TryHackMe lab context: document as best practice).

---

### F2: rpcbind service exposed on port 111

- Description: `rpcbind` (RPC program #100000) is exposed on TCP/111. rpcbind can provide service discovery for RPC-based services and may facilitate further enumeration or exploitation depending on what RPC services are available.
- Evidence: `nsecproj_evidence/nmap_versions_scans.txt`, `nsecproj_evidence/nmap_topports_reason.txt`; `screenshots/nmap_versions_10.128.153.162_2.png` (rpcbind/rpcinfo output)
- CVSS: 5.3 / Medium
  - Vector (suggested): CVSS:3.1/AV:N/AC:L/PR:N/UI:N/S:U/C:L/I:N/A:N
- STRIDE: Information disclosure
- MITRE ATT&CK: T1046 (Network Service Discovery)
- Impact: Enables additional enumeration of RPC services; may increase the likelihood of lateral movement or service-specific attacks if NFS/other RPC services are present.
- Recommendation: If not required, disable rpcbind. If required, restrict access using host firewall rules and segmentation; avoid exposing RPC services broadly.

---

### F3: OpenSSH “vulners” NSE results list multiple exploit/CVE references (requires validation)

- Description: Nmap vulnerability scripting (`--script vuln`) produced extensive `vulners` output for OpenSSH 9.2p1 (Debian 2+deb12u3), including multiple exploit and CVE references (e.g. CVE-2023-38408 and others in the output). These results indicate potential matches based on version/CPE and public exploit databases, but they are not proof the host is actually vulnerable (patch/backporting, configuration, and mitigations can change exposure).
- Evidence: `nsecproj_evidence/nmap_vuln_scripts.txt` (vulners CPE cpe:/a:openbsd:openssh:9.2p1; CVE-2023-38408, CVE-2023-28531, CVE-2024-6387, CVE-2025-26465, CVE-2023-51385, CVE-2023-48795, etc.); `nsecproj_evidence/nmap_versions_scans.txt`; `screenshots/nmap_vuln_openssh_vulners_10.128.153.162.png`, `screenshots/nmap_versions_10.128.153.162.png`
- CVSS: 0.0 / Info (treat as “needs validation” until confirmed with a specific, applicable CVE test)
- STRIDE: Information disclosure, Elevation of privilege
- MITRE ATT&CK: T1190 (Exploit Public-Facing Application)
- Impact: If any listed CVE/exploit is applicable, SSH could be a high-impact entry point for unauthorised access. If not applicable, the practical impact is limited to “exposure to scanning noise” and assessment effort.
- Recommendation: Validate only the specific CVEs relevant to OpenSSH 9.2p1 and Debian backport status; consult Debian security advisories and confirm with targeted checks (within TryHackMe room scope). As general mitigation: keep OpenSSH updated, restrict SSH access, and use strong authentication (keys, disable password auth where possible, rate limiting).

---

### F4: SMTP STARTTLS supports anonymous Diffie-Hellman (ADH) / weak key exchange (MITM risk)

- Description: Nmap script output indicates anonymous Diffie-Hellman key exchange support on SMTP (25) STARTTLS (e.g. “ANONYMOUS DH GROUP 1” / `TLS_DH_anon_*`). Anonymous DH provides no authentication and can enable man-in-the-middle attacks that compromise confidentiality and integrity of the session.
- Evidence: `nsecproj_evidence/nmap_vuln_scripts.txt` (ssl-dh-params: "Anonymous Diffie-Hellman Key Exchange MitM Vulnerability", "ANONYMOUS DH GROUP 1", TLS_DH_anon_WITH_CAMELLIA_128_CBC_SHA); `screenshots/nmap_vuln_smtp_anon_dh_10.128.153.162.png`
- CVSS: 7.4 / High (network MITM risk; adjust if you want a different rubric-based score)
  - Vector (suggested): CVSS:3.1/AV:N/AC:H/PR:N/UI:N/S:U/C:H/I:H/A:N
- STRIDE: Tampering, Information disclosure
- MITRE ATT&CK: T1557 (Adversary-in-the-Middle)
- Impact: A network-positioned attacker could intercept or modify SMTP session traffic during STARTTLS negotiation if clients accept anonymous DH, potentially exposing credentials or email content.
- Recommendation: Disable anonymous DH cipher suites; enforce modern authenticated key exchange (e.g. ECDHE) and strong TLS configuration. Prefer TLS 1.2/1.3 with secure ciphers; test with `ssl-enum-ciphers` and harden Postfix TLS settings.

---

### F5: nginx “vulners” output lists CVE/exploit references (requires validation)

- Description: Nmap `vulners` output for nginx 1.22.1 lists multiple CVE/exploit references. As with OpenSSH, these are potential matches based on version/CPE and require validation (distribution backports and config can affect applicability).
- Evidence: `nsecproj_evidence/nmap_vuln_scripts.txt` (vulners nginx 1.22.1: NGINX:CVE-2026-1642, CVE-2022-41741, CVE-2022-41742, CVE-2025-53859, CVE-2024-7347, CVE-2025-23419); `nsecproj_evidence/nmap_versions_scans.txt`; `screenshots/nmap_vuln_nginx_vulners_10.128.153.162.png`, `screenshots/nmap_versions_10.128.153.162.png`
- CVSS: 0.0 / Info (treat as “needs validation” until a specific applicable CVE is confirmed)
- STRIDE: Information disclosure, Tampering
- MITRE ATT&CK: T1190 (Exploit Public-Facing Application)
- Impact: If a listed CVE is applicable, the web service could be a high-risk entry point; otherwise the impact is informational.
- Recommendation: Validate only relevant CVEs for nginx 1.22.1 on Debian; patch/upgrade as needed. Add basic web hardening (security headers, least exposed modules) and restrict exposure where feasible.

---

### F6: False positive – Apache byterange DoS (CVE-2011-3192) reported against nginx

- Description: The Nmap script `http-vuln-cve2011-3192` reported the host as "VULNERABLE" to "Apache byterange filter DoS" (CVE-2011-3192). This CVE applies to Apache HTTP Server, not nginx. The target serves nginx 1.22.1; the finding is a false positive and is not applicable.
- Evidence: `nsecproj_evidence/nmap_vuln_scripts.txt` (http-vuln-cve2011-3192 section); `nsecproj_evidence/nmap_versions_scans.txt` (service: nginx 1.22.1).
- CVSS: N/A (false positive)
- STRIDE: N/A
- MITRE ATT&CK: N/A
- Impact: None; documented to avoid mis-prioritisation in remediation.
- Recommendation: No action; disregard this script result for this target. When using vuln scripts, always correlate with the actual product (e.g. nginx vs Apache).

---

### F7: TLS services use self-signed certificate (debra2.thm.local)

- Description: All TLS-enabled services (SMTP STARTTLS, IMAPS/993, POP3S/995) present a single self-signed certificate with commonName=debra2.thm.local (valid 2021-08-10 to 2031-08-08). In a production context this would weaken identity assurance and may prompt client warnings or trust bypass; in the TryHackMe lab it is expected for the room host.
- Evidence: `nsecproj_evidence/nmap_versions_scans.txt`, `nsecproj_evidence/nmap_ssl_cert_ciphers.txt`, `nsecproj_evidence/smtp_starttls_test.txt` (Subject/Issuer CN=debra2.thm.local; "Verification error: self-signed certificate").
- CVSS: 3.7 / Low (CVSS:3.1/AV:N/AC:H/PR:N/UI:R/S:U/C:L/I:N/A:N – acceptance of untrusted cert)
- STRIDE: Spoofing (weakened server authentication)
- MITRE ATT&CK: T1557 (Adversary-in-the-Middle) if users accept invalid certs
- Impact: In production: risk of MITM if users ignore certificate warnings. In lab: informational.
- Recommendation: For production: use a certificate from a trusted CA or internal PKI; avoid client acceptance of self-signed certs without policy exception.

---

## Summary table

| ID | Finding | Severity | CVSS | Evidence |
|----|---------|----------|------|----------|
| F1 | Plaintext services exposed (HTTP/80 and mail ports 25/110/143) | Medium | 6.5 | screenshots/nmap_ports_reason_10.128.153.162.png; screenshots/nmap_versions_10.128.153.162.png |
| F2 | rpcbind service exposed (111/tcp) | Medium | 5.3 | screenshots/nmap_versions_10.128.153.162_2.png |
| F3 | OpenSSH vulners output lists multiple exploit/CVE references (needs validation) | Info | 0.0 | screenshots/nmap_vuln_scripts_10.128.153.162_01.png…_10.png |
| F4 | SMTP STARTTLS supports anonymous DH / weak key exchange (MITM risk) | High | 7.4 | screenshots/nmap_vuln_smtp_anon_dh_10.128.153.162.png |
| F5 | nginx vulners output lists CVE/exploit references (needs validation) | Info | 0.0 | nsecproj_evidence/nmap_vuln_scripts.txt; screenshots/nmap_vuln_nginx_vulners_10.128.153.162.png |
| F6 | False positive: Apache byterange DoS (CVE-2011-3192) reported against nginx | N/A | — | nsecproj_evidence/nmap_vuln_scripts.txt |
| F7 | TLS services use self-signed certificate (debra2.thm.local) | Low | 3.7 | nsecproj_evidence/nmap_ssl_cert_ciphers.txt, smtp_starttls_test.txt |

---

## Notes

- Classify per CVSS and your risk matrix (`docs/RISK_MATRIX.md`).
- Link each finding to at least one recommendation in the report.
- For CVSS calculator: [nvd.nist.gov/vuln-metrics/cvss/v3-calculator](https://nvd.nist.gov/vuln-metrics/cvss/v3-calculator).  
- For MITRE ATT&CK: [attack.mitre.org](https://attack.mitre.org/) – search by technique or software.
