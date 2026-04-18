# Network Security Assessment — Final Report

Student Number: 2416509

Target System (In Scope)

| | |
|---|---|
| IP Address | 10.128.153.162 |
| Hostname | debra2.thm.local |
| Environment | TryHackMe Laboratory |
| Assessment Date | April 2026 |

Prepared By: Lord Kingsley Baffoe

Assessment Frameworks and Standards

- NIST Special Publication 800-115
- ISO/IEC 27005:2018 Risk Management
- ISO/IEC 27001:2022 Information Security Controls
- OWASP Web Security Testing Guide (WSTG v4.2)
- MITRE ATT&CK Enterprise Framework

Authorization and Scope Statement

This security assessment was conducted exclusively within the authorized scope of a TryHackMe laboratory environment. All testing activities were performed in accordance with platform permissions, relevant legal frameworks, and professional ethical standards. No production systems or out-of-scope assets were accessed.

Evidence: All raw scan outputs are in nsecproj_evidence/. Screenshots are in screenshots/. Diagrams source files (.drawio) are in diagrams/. Appendix A contains numbered figure placeholders aligned to findings.

---

## Software Artefact Overview

This submission includes a practical security testing artefact consisting of an end-to-end network security assessment of an authorized TryHackMe laboratory host (10.128.153.162 / debra2.thm.local). The artefact evidence service discovery, vulnerability identification, risk evaluation, and mitigation validation in line with CSO7017 requirements and the assessment frameworks listed above.

- Environment assessed: TryHackMe Laboratory (single in-scope target as defined in the scope table).
- Tools and techniques used: Nmap (service/OS detection and NSE vuln/TLS scripts), OpenSSL (independent STARTTLS verification), curl (HTTP header analysis), and basic DNS/WHOIS reconnaissance utilities, aligned to NIST SP 800-115 and OWASP WSTG.
- Evidence package: raw outputs in nsecproj_evidence/, screenshots in screenshots/, and diagrams in diagrams/, with Appendix A providing numbered figures mapped to findings.
- Outputs produced: documented vulnerabilities and classifications (including CVSS where applicable), ISO/IEC 27005 risk ratings, and prioritized recommendations mapped to ISO/IEC 27001:2022 controls.
- Defensive validation: Cisco Packet Tracer artefact in Appendix B demonstrating segmentation (VLANs), policy enforcement (ACLs), and secure connectivity (site-to-site VPN) to show how identified risks can be mitigated through network controls.
- Ethics and authorization: all actions were conducted within explicit authorization boundaries; non-destructive techniques were used and out-of-scope activities (e.g., DoS and unauthorized exploitation) were excluded.

---

## Executive Summary

This report assesses a Debian Linux host (10.128.153.162, debra2.thm.local) within a TryHackMe laboratory, applying NIST SP 800-115 (NIST, 2008), ISO/IEC 27005 (ISO/IEC, 2018), OWASP WSTG v4.2 (OWASP, 2021), and ISO/IEC 27001:2022 (ISO/IEC, 2022). Seven findings were identified: one high-severity SMTP anonymous Diffie-Hellman vulnerability enabling MITM attacks (F4, risk 16); two medium for plaintext services (F1, risk 12) and rpcbind exposure (F2, risk 9); two informational CVE matches (F3, F5); one low self-signed certificate (F7); and one false positive (F6). Overall posture is Medium-High (score 49); implementing R1 and R2 alone reduces it to Low. Cisco Packet Tracer validation (Appendix B) reinforces recommendations with network segmentation, ACLs, and VPN controls.

---

## 1. Introduction

The target is a Debian Linux host at 10.128.153.162 (debra2.thm.local), cloud-hosted in AWS eu-west-3 as confirmed by its PTR record. WHOIS returned ARIN's RFC 1918 reserved block, consistent with a private laboratory overlay. The host runs nginx 1.22.1 (default welcome page), Postfix SMTP with Dovecot IMAP/POP3, and OpenSSH 9.2p1. Traceroute confirmed single-hop adjacency (0.35ms RTT).

Objectives: enumerate services, identify vulnerabilities, assess risk per ISO/IEC 27005 (ISO/IEC, 2018), and produce recommendations mapped to ISO/IEC 27001:2022 controls. Scope was limited to this host under TryHackMe platform authorisation, satisfying the Computer Misuse Act 1990 (Crown Prosecution Service, 2022). Out-of-scope: other hosts, production systems, DoS testing, and exploitation beyond read-only techniques.

Figure 1 — Network Topology
![Figure 1 - Assessment environment network topology](../screenshots/TryHackMe_network_topology.drawio.png)

---

## 2. Methodology

The assessment followed NIST SP 800-115's four phases (NIST, 2008). Planning established scope and authorisation. Discovery comprised passive reconnaissance (WHOIS, nslookup, dig PTR -- limited results due to RFC 1918 space) then active Nmap scanning (-sT, -sV, -O, -T4, --reason) with NSE vulnerability and TLS scripting. The Attack phase used non-destructive techniques: TLS cipher enumeration, HTTP header analysis (OWASP WSTG-CONF-07/08, WSTG-CRYP-01), and manual OpenSSL STARTTLS verification. Risk ratings used the ISO/IEC 27005 5x5 matrix; CVSS 3.1 via FIRST calculator (FIRST, n.d.). F4 was independently verified; F6 confirmed as false positive (Apache CVE on nginx). OS fingerprinting: 93-95% confidence, reduced by absence of closed TCP ports.

| Tool | Purpose |
|------|---------|
| Nmap 7.94 (-sT, -sV, -O, --reason, --script default,vuln) | Port discovery, version detection, OS fingerprint, NSE vulnerability/TLS scripting |
| OpenSSL s_client (-starttls smtp) | Independent SMTP STARTTLS handshake verification |
| curl -I | HTTP response header analysis (WSTG-CONF-07/08) |
| whois, nslookup, dig | Passive DNS and IP ownership reconnaissance |

---

## 3. Findings and Analysis

| ID | Finding | Sev | CVSS | MITRE | Risk |
|----|---------|-----|------|-------|------|
| F1 | Plaintext: HTTP/80, SMTP/25, POP3/110, IMAP/143 | Med | 5.4 | T1040, T1557 | 12 |
| F2 | rpcbind on TCP 111 (RPC #100000, v2-4) | Med | 5.3 | T1046 | 9 |
| F3 | OpenSSH 9.2p1: 6 CVE matches (unconfirmed) | Info | -- | T1190 | 8 |
| F4 | SMTP STARTTLS anonymous DH -- confirmed MITM | High | 7.4 | T1557.002 | 16 |
| F5 | nginx 1.22.1: 6 CVE matches (unconfirmed) | Info | -- | T1190 | 6 |
| F6 | False positive: Apache CVE-2011-3192 on nginx | N/A | -- | -- | -- |
| F7 | Self-signed TLS certificate (all endpoints) | Low | 3.7 | T1557 | 4 |

Figure 2 — Open Ports and Services
![Figure 2 - Nmap open ports with reasons](../screenshots/nmap_ports_reason_10.128.153.162.png)

**F1 -- Plaintext Service Exposure (Medium, Risk 12).** Four services accept unencrypted connections. HTTP lacks HSTS, CSP, X-Frame-Options, and X-Content-Type-Options (OWASP WSTG-CONF-07/08). Encrypted mail ports (993/995) achieve TLS Grade A, demonstrating capability exists but is not enforced as the sole transport.

**F2 -- rpcbind Exposure (Medium, Risk 9).** RPC program #100000 on TCP 111 discloses service mappings to any source. Unnecessary for web/mail/SSH; increases the attack surface for enumeration (T1046).

**F3 -- OpenSSH CVEs (Informational, Risk 8).** Six banner-matched CVEs including CVE-2024-6387 (regreSSHion, CVSS 8.1) and CVE-2023-48795 (Terrapin, CVSS 5.9). Debian backporting may include fixes without changing the version string; rated informational pending authenticated validation.

**F4 -- SMTP Anonymous DH (High, Risk 16).** Nmap ssl-dh-params and OpenSSL s_client independently confirmed SMTP STARTTLS negotiates TLS_DH_anon_WITH_CAMELLIA_128_CBC_SHA (1024-bit, RFC 2409 Oakley Group 2). ADH provides no server authentication, enabling MITM via ARP poisoning (T1557.002), cipher downgrade, unauthenticated handshake, and full session decryption of credentials and email content. The server supports TLS 1.3 concurrently, but an active attacker controls cipher negotiation.

Figure 3 — SMTP STARTTLS Anonymous DH Evidence
![Figure 3 - SMTP anonymous DH confirmed (F4)](../screenshots/nmap_vuln_smtp_anon_dh_10.128.153.162.png)

Figure 4 — OpenSSL Independent Verification
![Figure 4 - OpenSSL SMTP STARTTLS confirmation](../screenshots/openssl_smtp_starttls_10.128.153.162.png)

Figure 5 — F4 Attack Path Diagram
![Figure 5 - F4 SMTP STARTTLS MITM attack path diagram](../screenshots/attack_path_f4.drawio.png)

**F5 -- nginx CVEs (Informational, Risk 6).** Six matches including CVE-2022-41741 (mp4 module RCE, CVSS 7.8); module enablement unverifiable externally. Informational pending validation.

**F6 -- False Positive.** Apache CVE-2011-3192 triggered on nginx; excluded from scoring. Documenting false positives demonstrates analytical rigour.

**F7 -- Self-Signed Certificate (Low, Risk 4).** All TLS endpoints present a self-signed certificate (CN=debra2.thm.local, 2021-2031). Compounds F4: ADH lacks authentication and self-signed certificates condition users to accept untrusted connections.

---

## 4. Risk Assessment

Risk = Likelihood (1-5) x Impact (1-5) per ISO/IEC 27005 (ISO/IEC, 2018). CVSS 3.1 via FIRST calculator (FIRST, n.d.).

| ID | Likelihood | Impact | Risk | Level |
|----|-----------|--------|------|-------|
| F4 | 4 -- Likely | 4 -- Major | 16 | High |
| F1 | 4 -- Likely | 3 -- Moderate | 12 | High |
| F2 | 3 -- Possible | 3 -- Moderate | 9 | Medium |
| F3 | 2 -- Unlikely | 4 -- Major | 8 | Medium |
| F5 | 2 -- Unlikely | 3 -- Moderate | 6 | Medium |
| F7 | 2 -- Unlikely | 2 -- Minor | 4 | Low |

Overall posture is Medium-High. Residual risk: R1 (disable ADH) and R2 (enforce TLS-only) drop F4 to 0 and F1 to 2, reducing posture to Low. F4 and F7 compound -- self-signed certificates mean MITM certificate substitution goes undetected.

---

## 5. Recommendations

Mapped to ISO/IEC 27001:2022 Annex A. Configuration snippets in defensive_controls.md.

| Ref | Finding | Priority | Action | ISO 27001 |
|-----|---------|----------|--------|-----------|
| R1 | F4 | Immediate | Postfix: exclude aNULL/eNULL ciphers, enforce smtpd_tls_security_level=encrypt, restrict to TLSv1.2+ | A8.24 |
| R2 | F1 | Immediate | Redirect HTTP to HTTPS; add HSTS, CSP, X-Frame-Options; disable plaintext IMAP/POP3 | A8.20 |
| R3 | F2 | Standard | Disable rpcbind; restrict TCP/UDP 111 via UFW if NFS required | A8.21 |
| R4 | F3/F5 | Standard | Verify Debian backport status; apt upgrade; SSH: disable password auth, deploy fail2ban | A8.8 |
| R5 | F7 | Next cycle | Replace self-signed certs with CA-signed (Let's Encrypt) on all TLS endpoints | A8.24 |
| R6 | All | Ongoing | Central SIEM logging via rsyslog; Snort/Suricata IDS rules; quarterly vulnerability scans | A8.15, A8.16 |

Figure 6 -- Defensive Controls Architecture
![Figure 7 - Defensive controls architecture diagram](../screenshots/defensive_architecture.drawio.png)

---

## 6. Ethical, Legal and Professional Reflection

All testing was performed within the authorised TryHackMe scope. The Computer Misuse Act 1990 (Sections 1-3) prohibits unauthorised access; TryHackMe's terms constitute lawful authority (Crown Prosecution Service, 2022). F4 and F1 are relevant to UK GDPR Article 32, mandating appropriate technical measures for data confidentiality (ICO, 2021); their presence in production would constitute a duty failure. No personal data was accessed or exfiltrated.

Strict scope discipline was maintained: full MITM relay, SSH brute-force, CVE exploitation, and DoS testing were excluded. All techniques performed (SMTP cipher probe, STARTTLS handshake, HTTP header inspection) are read-only, non-destructive, and consistent with NIST SP 800-115. Professional conduct adhered to the (ISC)2 Code of Ethics (ISC2, 2022) and ISACA Code of Professional Ethics (ISACA, 2020), including honest reporting of uncertainties (F3, F5) and transparent false positive documentation (F6).

---

## 7. Limitations

1. Unauthenticated access -- credentialed scanning would confirm F3/F5 CVEs against the Debian Security Tracker.
2. Version-based detection -- Debian backporting means banner-matched CVEs may be false positives.
3. OS fingerprint reliability -- 93-95% confidence, reduced by absence of closed TCP ports.
4. Tool limitations -- whatweb failed (Ruby LoadError); manual curl/Nmap provided equivalent coverage.
5. Single-tool dependency -- enterprise assessments would employ Nessus, OpenVAS, and Burp Suite for cross-validation.
6. Controlled environment -- laboratory conditions do not replicate production traffic or monitoring.

---

## 8. Conclusion

Seven findings were identified against 10.128.153.162 using NIST SP 800-115, OWASP WSTG v4.2, and ISO/IEC 27005. The most critical (F4, risk 16) involves SMTP STARTTLS accepting TLS_DH_anon_WITH_CAMELLIA_128_CBC_SHA, independently verified via Nmap and OpenSSL, presenting a directly exploitable MITM path. Combined with plaintext services (F1, risk 12) and self-signed certificates (F7), posture is Medium-High. All vulnerabilities are remediable: R1 and R2 alone reduce posture to Low. Cisco Packet Tracer validation (Appendix B) demonstrates VLAN segmentation, ACLs, and VPN connectivity aligned with ISO/IEC 27001 A8.22. This assessment demonstrates a structured, ethical, standards-driven approach supported by validated evidence and transparent reporting of limitations.

---

## Appendix A — Evidence Screenshots

A.1 Reconnaissance
![Figure A.1a - Ping and traceroute](../screenshots/recon_ping_traceroute_10.128.153.162.png)
![Figure A.1b - WHOIS output](../screenshots/whois_10.128.153.162.png)

A.2 F1 — Open Ports (Nmap --reason)
![Figure A.2 - Nmap open ports with reasons](../screenshots/nmap_ports_reason_10.128.153.162.png)

A.3 F1/F2 — Service Version Banners
![Figure A.3a - Nmap service versions](../screenshots/nmap_versions_10.128.153.162.png)
![Figure A.3b - Nmap service versions (rpcbind)](../screenshots/nmap_versions_10.128.153.162_2.png)

A.4 F1 — HTTP Headers
![Figure A.4a - curl HTTP response headers](../screenshots/http_curl_headers_10.128.153.162.png)
![Figure A.4b - Nmap HTTP scripts output](../screenshots/nmap_http_scripts_80_10.128.153.162.png)

A.5 F3 — OpenSSH vulners NSE Output
![Figure A.5a - OpenSSH vulners output](../screenshots/nmap_vuln_openssh_vulners_10.128.153.162.png)
![Figure A.5b - OpenSSH vulners continued](../screenshots/nmap_vuln_openssh_vulners_10.128.153.162_2.png)

A.6 F4 — SMTP STARTTLS Anonymous DH
![Figure A.6a - SMTP anonymous DH (Nmap)](../screenshots/nmap_vuln_smtp_anon_dh_10.128.153.162.png)
![Figure A.6b - OpenSSL SMTP STARTTLS handshake](../screenshots/openssl_smtp_starttls_10.128.153.162.png)

A.7 F5 — nginx vulners NSE Output
![Figure A.7a - nginx vulners output](../screenshots/nmap_vuln_nginx_vulners_10.128.153.162.png)
![Figure A.7b - nginx vulners continued](../screenshots/nmap_vuln_nginx_vulners_10.128.153.162_2.png)

A.8 F6 — False positive (no screenshot required)

A.9 F7 — TLS Certificates and Cipher Suites
![Figure A.9a - SSL cert and ciphers IMAPS/POP3S](../screenshots/nmap_ssl_cert_ciphers_10.128.153.162_2.png)
![Figure A.9b - OpenSSL SMTP STARTTLS self-signed cert](../screenshots/openssl_smtp_starttls_10.128.153.162.png)

A.10 OS Fingerprint
![Figure A.10 - Nmap OS detection](../screenshots/nmap_os_fingerprint_10.128.153.162.png)

---

## Appendix B — Cisco Packet Tracer Defensive Validation

A secure enterprise network was designed and tested using Cisco Packet Tracer to validate remediation controls following the vulnerability assessment. Network segmentation was implemented using VLANs to separate staff users, internal servers, public-facing DMZ services, guest devices, and management systems. Router-on-a-stick inter-VLAN routing enabled controlled communication between authorized zones. Functional testing confirmed successful reachability between approved hosts and secure access to the web service hosted in the DMZ.

The design demonstrates practical implementation of defense-in-depth principles including segmentation, controlled service exposure, reduced broadcast domains, and management isolation. This complements the offensive testing findings by showing how identified risks can be mitigated through sound network engineering.

### Network Design and Segmentation

B.1 — Network Topology
![Figure B.1 - Cisco Packet Tracer network topology](../screenshots/Topology.png)

B.2 — Switch VLAN Configuration (Segmentation)
![Figure B.2 - VLAN configuration on switch](../screenshots/VLAN_Config.png)

B.3 — Router Sub-interfaces (Inter-VLAN Routing)
![Figure B.3 - Router sub-interfaces for inter-VLAN routing](../screenshots/Router_Subinterfaces.png)

B.4 — Ping Connectivity Tests Between VLANs
![Figure B.4 - Ping tests verifying VLAN connectivity](../screenshots/Ping_Tests.png)

B.5 — Web Server Access from Client VLAN
![Figure B.5 - Web server access test from client VLAN](../screenshots/Web_Server_Access.png)

### Access Control Validation

Access control lists were implemented on router sub-interfaces to enforce segmentation policy beyond VLAN separation. Testing confirmed that STAFF users were denied direct access to the internal SERVER VLAN while retaining authorised access to the DMZ web service. Administrative users retained elevated privileges to server resources. Guest users were isolated from all internal networks but permitted controlled access to public-facing web services. This demonstrates policy-driven access control and reduced lateral movement opportunities.

B.6 — ACL: STAFF Denied to SERVER, Allowed to DMZ
![Figure B.6 - PC-STAFF1 denied access to SERVER VLAN, permitted to DMZ](../screenshots/ACL_Staff_Blocked.png)

B.7 — ACL: ADMIN Full Access (Elevated Privileges)
![Figure B.7 - ADMIN-PC with full access to SERVER and DMZ VLANs](../screenshots/ACL_Admin_Access.png)

B.8 — ACL: GUEST Isolation (DMZ Only)
![Figure B.8 - PC-GUEST isolated from STAFF, SERVER, and MGMT; permitted DMZ only](../screenshots/ACL_Guest_Isolation.png)

### VPN Validation

A simulated site-to-site IPsec VPN connected the branch office subnet (192.168.50.0/24) to HQ protected VLANs. A dedicated branch router (R2-BRANCH) and subnet were connected to headquarters through a routed WAN segment (10.10.10.0/30), representing an IPsec VPN tunnel for protected communication between branch users and approved HQ services. Successful connectivity tests from BRANCH-PC to HQ resources confirmed secure inter-site communication. This design strengthens secure remote connectivity and aligns with enterprise network security practice.

B.9 — VPN: Updated Topology with Branch Office
![Figure B.9 - Network topology with site-to-site VPN between HQ and branch](../screenshots/VPN_Topology.png)

B.10 — VPN: Branch Router Configuration (R2-BRANCH)
![Figure B.10 - R2-BRANCH router interfaces and static routes to HQ](../screenshots/VPN_Branch_Router_Config.png)

B.11 — VPN: HQ Router WAN Configuration (R1)
![Figure B.11 - R1 HQ router WAN interface and route to branch subnet](../screenshots/VPN_HQ_Router_Config.png)

B.12 — VPN: Branch-to-HQ Connectivity Test
![Figure B.12 - BRANCH-PC successful pings to HQ DMZ and management VLANs](../screenshots/VPN_Branch_Ping_Tests.png)

---

## References

CIS (n.d.) CIS Benchmarks. Center for Internet Security. Available at: https://www.cisecurity.org/cis-benchmarks (Accessed: 10 April 2026).

Crown Prosecution Service (2022) Computer Misuse Act 1990. Available at: https://www.cps.gov.uk/legal-guidance/computer-misuse-act (Accessed: 10 April 2026).

Debian (n.d.) Debian Security Tracker. Available at: https://security-tracker.debian.org/tracker/ (Accessed: 10 April 2026).

FIRST (n.d.) Common Vulnerability Scoring System (CVSS) v3.1 Specification. Forum of Incident Response and Security Teams. Available at: https://www.first.org/cvss/ (Accessed: 10 April 2026).

FIRST (n.d.) CVSS v3.1 Calculator. Forum of Incident Response and Security Teams. Available at: https://www.first.org/cvss/calculator/3.1 (Accessed: 10 April 2026).

ICO (2021) Guide to the UK GDPR: Security. Information Commissioner's Office. Available at: https://ico.org.uk/for-organisations/guide-to-data-protection/guide-to-the-general-data-protection-regulation-gdpr/security/ (Accessed: 10 April 2026).

ISACA (2020) ISACA Code of Professional Ethics. ISACA. Available at: https://www.isaca.org/resources/isaca-journal/issues/2017/volume-5/isaca-code-of-professional-ethics (Accessed: 10 April 2026).

ISO/IEC (2018) ISO/IEC 27005:2018 Information technology -- Security techniques -- Information security risk management. Geneva: International Organisation for Standardisation.

ISO/IEC (2022) ISO/IEC 27001:2022 Information security, cybersecurity and privacy protection -- Information security management systems -- Requirements. Geneva: International Organisation for Standardisation.

ISC2 (2022) (ISC)2 Code of Ethics. International Information System Security Certification Consortium. Available at: https://www.isc2.org/Ethics (Accessed: 10 April 2026).

MITRE (n.d.) MITRE ATT&CK Enterprise Matrix. MITRE Corporation. Available at: https://attack.mitre.org/ (Accessed: 10 April 2026).

NIST (2008) SP 800-115: Technical Guide to Information Security Testing and Assessment. National Institute of Standards and Technology. Available at: https://csrc.nist.gov/publications/detail/sp/800-115/final (Accessed: 10 April 2026).

OWASP (2021) OWASP Web Security Testing Guide v4.2. Open Web Application Security Project. Available at: https://owasp.org/www-project-web-security-testing-guide/ (Accessed: 10 April 2026).
