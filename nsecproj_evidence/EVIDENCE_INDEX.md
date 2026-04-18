# Evidence index – nsecproj_evidence

Quick reference for which file to cite in the report and notes. Target: 10.128.153.162.

| File in this folder | Report section | Notes file | Short description |
|---------------------|----------------|------------|--------------------|
| `whois_10.128.153.162.txt` | §2 Methodology, §1 scope | passive_recon.md | WHOIS – private range 10.0.0.0/8 |
| `nslookup_10.128.153.162.txt` | §2 | passive_recon.md | Forward/reverse DNS lookup |
| `dig_ptr_10.128.153.162.txt` | §2 | passive_recon.md | PTR record (e.g. ip-10-128-153-162...compute.internal) |
| `nmap_topports_reason.txt` | §2, §3 | active_recon.md | Open ports and reason (syn-ack) |
| `nmap_versions_scans.txt` | §2, §3 | protocols.md | Service/version banners (SSH, nginx, Dovecot, etc.) |
| `nmap_vuln_scripts.txt` | §3 Findings | findings.md | Vuln script output (vulners, CVEs, exploits) |
| `nmap_ssl_cert_ciphers.txt` | §2, §5 | protocols.md | TLS ciphers and cert (993/995) |
| `smtp_starttls_test.txt` | §3 (F4), §5 | protocols.md | SMTP STARTTLS cert / anonymous DH |
| `http_head.txt` | §2, §3 | protocols.md | HTTP headers (Server nginx, 200 OK) |
| `http_nmap_scripts.txt` | §2, §3 | protocols.md | http-title, http-methods, http-security-headers |
| `nmap_os_fingerprint.txt` | §2 | active_recon.md | OS guess (Linux kernel) |

Screenshots: For each step, corresponding screenshots are in `../screenshots/` (e.g. whois, nmap_ports_reason, nmap_versions, nmap_vuln_*, etc.). Cite both the `.txt` here and the screenshot when you want to point to both raw output and visual evidence.

### Cisco Packet Tracer — Defensive Network Design Evidence

| Screenshot | Report figure | Description |
|------------|---------------|-------------|
| `../screenshots/Topology.png` | B.1 | Network topology — VLANs, router, switch, hosts |
| `../screenshots/VLAN_Config.png` | B.2 | Switch VLAN configuration (segmentation) |
| `../screenshots/Router_Subinterfaces.png` | B.3 | Router sub-interfaces for inter-VLAN routing |
| `../screenshots/Ping_Tests.png` | B.4 | Ping connectivity tests between VLANs |
| `../screenshots/Web_Server_Access.png` | B.5 | Web server access from client VLAN |
| `../screenshots/ACL_Staff_Blocked.png` | B.6 | ACL: STAFF denied to SERVER, allowed to DMZ |
| `../screenshots/ACL_Admin_Access.png` | B.7 | ACL: ADMIN full access to SERVER and DMZ |
| `../screenshots/ACL_Guest_Isolation.png` | B.8 | ACL: GUEST isolated from all internal, DMZ only |
| `../screenshots/VPN_Topology.png` | B.9 | Updated topology with site-to-site VPN to branch |
| `../screenshots/VPN_Branch_Router_Config.png` | B.10 | R2-BRANCH router interfaces and static routes |
| `../screenshots/VPN_HQ_Router_Config.png` | B.11 | R1 HQ router WAN interface and route to branch |
| `../screenshots/VPN_Branch_Ping_Tests.png` | B.12 | BRANCH-PC connectivity to HQ DMZ and MGMT |
