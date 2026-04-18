# Evidence Screenshots

Store screenshots of security testing here for the artefact.

Target: 10.128.153.162 (TryHackMe).  
Use clear filenames and reference them in the report and in `notes/findings.md`.

---

## Current evidence (in this folder)

| File | Description |
|------|--------------|
| `whois_10.128.153.162.png` | WHOIS lookup – private range (RFC 1918) |
| `whois_10.128.153.162_2.png` | WHOIS – IANA/ARIN block details |
| `whois_10.128.153.162_3.png` | WHOIS – registration/contact info |
| `whois_10.128.153.162_4.png` | WHOIS – ARIN terms / ICANN |
| `recon_ping_traceroute_10.128.153.162.png` | Ping + traceroute evidence (host reachability) |
| `recon_nslookup_dig_ptr_10.128.153.162.png` | nslookup/dig reverse DNS (PTR) evidence |
| `nmap_ports_reason_10.128.153.162.png` | Nmap TCP connect scan with `--reason` (open ports/services) |
| `nmap_ports_reason_10.128.153.162_2.png` | Additional Nmap `--reason` output evidence |
| `nmap_versions_10.128.153.162.png` | Nmap service/version banners (`-sV -sC`) |
| `nmap_versions_10.128.153.162_2.png` | Additional Nmap banners/screens (`-sV -sC`) |
| `nmap_versions_10.128.153.162_3.png` | Additional Nmap banners/screens (`-sV -sC`) |
| `nmap_vuln_scripts_10.128.153.162_01.png` | Nmap `--script vuln` output (vulners/CVE references) |
| `nmap_vuln_scripts_10.128.153.162_02.png` | Nmap `--script vuln` output (continued) |
| `nmap_vuln_scripts_10.128.153.162_03.png` | Nmap `--script vuln` output (continued) |
| `nmap_vuln_scripts_10.128.153.162_04.png` | Nmap `--script vuln` output (continued) |
| `nmap_vuln_scripts_10.128.153.162_05.png` | Nmap `--script vuln` output (continued) |
| `nmap_vuln_scripts_10.128.153.162_06.png` | Nmap `--script vuln` output (continued) |
| `nmap_vuln_scripts_10.128.153.162_07.png` | Nmap `--script vuln` output (continued) |
| `nmap_vuln_scripts_10.128.153.162_08.png` | Nmap `--script vuln` output (continued) |
| `nmap_vuln_scripts_10.128.153.162_09.png` | Nmap `--script vuln` output (continued) |
| `nmap_vuln_scripts_10.128.153.162_10.png` | Nmap `--script vuln` output (continued) |
| `nmap_vuln_openssh_vulners_10.128.153.162.png` | OpenSSH vulners output (highlighted section) |
| `nmap_vuln_openssh_vulners_10.128.153.162_2.png` | OpenSSH vulners output (continued) |
| `nmap_vuln_openssh_vulners_10.128.153.162_3.png` | OpenSSH vulners output (continued) |
| `nmap_vuln_openssh_vulners_10.128.153.162_4.png` | OpenSSH vulners output (continued) |
| `nmap_vuln_nginx_vulners_10.128.153.162.png` | nginx vulners output (CVE/exploit references) |
| `nmap_vuln_nginx_vulners_10.128.153.162_2.png` | nginx vulners output (continued) |
| `nmap_vuln_smtp_anon_dh_10.128.153.162.png` | SMTP STARTTLS weak DH parameters / anonymous DH evidence |
| `nmap_ssl_993_995_ciphers_10.128.153.162.png` | Nmap ssl-cert, ssl-enum-ciphers on 993/995 (IMAPS/POP3S) |
| `nmap_ssl_cert_ciphers_10.128.153.162_2.png` | TLS ciphers + cert CN debra2.thm.local (self-signed) |
| `nmap_ssl_cert_ciphers_10.128.153.162_3.png` | TLS cipher list continued |
| `nmap_ssl_995_pop3s_cert_10.128.153.162.png` | Port 995 POP3S ssl-cert validity, ssl-enum-ciphers |
| `nmap_ssl_ciphers_tls13_10.128.153.162.png` | TLSv1.3 ciphers, least strength A |
| `openssl_sclient_10.128.153.162.png` | openssl s_client TLS session (e.g. TLSv1.3, self-signed) |
| `openssl_smtp_starttls_10.128.153.162.png` | openssl s_client to port 25 STARTTLS smtp – cert CN debra2.thm.local |
| `http_curl_headers_10.128.153.162.png` | curl -I HTTP headers (Server nginx/1.22.1, 200 OK) |
| `whatweb_error_10.128.153.162.png` | whatweb attempt (Ruby LoadError – document as attempted step) |
| `nmap_http_scripts_80_10.128.153.162.png` | Nmap http-title, http-headers, http-methods, http-robots.txt, http-security-headers on port 80 |
| `nmap_os_fingerprint_10.128.153.162.png` | Nmap -O --osscan-guess (OS detection; Linux kernel guesses) |
| `Topology.png` | Cisco Packet Tracer — network topology (VLANs, router, switch, hosts) |
| `VLAN_Config.png` | Cisco Packet Tracer — switch VLAN configuration (segmentation evidence) |
| `Router_Subinterfaces.png` | Cisco Packet Tracer — router sub-interfaces and `show ip interface brief` |
| `Ping_Tests.png` | Cisco Packet Tracer — ping connectivity tests between VLANs |
| `Web_Server_Access.png` | Cisco Packet Tracer — web server access test from client VLAN |
| `ACL_Staff_Blocked.png` | Cisco Packet Tracer — ACL: STAFF denied to SERVER VLAN, allowed to DMZ |
| `ACL_Admin_Access.png` | Cisco Packet Tracer — ACL: ADMIN-PC full access to SERVER and DMZ |
| `ACL_Guest_Isolation.png` | Cisco Packet Tracer — ACL: GUEST isolated from all internal, DMZ only |
| `VPN_Topology.png` | Cisco Packet Tracer — updated topology with site-to-site VPN to branch |
| `VPN_Branch_Router_Config.png` | Cisco Packet Tracer — R2-BRANCH router config (interfaces + static routes) |
| `VPN_HQ_Router_Config.png` | Cisco Packet Tracer — R1 HQ router WAN interface and route to branch |
| `VPN_Branch_Ping_Tests.png` | Cisco Packet Tracer — BRANCH-PC connectivity tests to HQ VLANs |

Nmap screenshot: use `nmap_ports_10.128.153.162.png` (or in `nmap/` subfolder if you organised it there).

---

## What to capture

| Evidence type | Example filename | When |
|---------------|------------------|------|
| WHOIS / passive recon | `whois_10.128.153.162.png` | After whois lookup |
| Nmap port/service list | `nmap_ports_10.128.153.162.png` or `nmap_services_*.png` | After Nmap scan |
| Nmap version/banner | `nmap_versions.png` | From basic or vuln scan |
| Nmap vuln script output | `nmap_vuln_scripts.png` | After run-nmap-vuln |
| Nessus/OpenVAS report | `nessus_critical.png` or `openvas_summary.png` | After vulnerability scan |
| Metasploit exploit (if used) | `metasploit_*.png` | After authorised test |
| Burp / web test (if used) | `burp_*.png` | During web assessment |
| TryHackMe room / VPN | `thm_room_scope.png` | To show authorisation |

---

## Screenshot checklist

- [x] WHOIS / passive recon (`whois_10.128.153.162.png` etc.)
- [x] Ping + traceroute reachability (`recon_ping_traceroute_10.128.153.162.png`)
- [x] Reverse DNS (PTR) (`recon_nslookup_dig_ptr_10.128.153.162.png`)
- [x] Nmap scan result (ports/services) (`nmap_ports_reason_10.128.153.162.png` + `_2`)
- [x] Nmap version/banner evidence (`nmap_versions_10.128.153.162.png` + `_2` + `_3` created from your screenshots)
- [x] Nmap vulnerability script output (`nmap_vuln_scripts_10.128.153.162_01.png` … `_10.png`)
- [x] Cisco Packet Tracer — network topology (`Topology.png`)
- [x] Cisco Packet Tracer — VLAN segmentation config (`VLAN_Config.png`)
- [x] Cisco Packet Tracer — router sub-interfaces (`Router_Subinterfaces.png`)
- [x] Cisco Packet Tracer — ping tests (`Ping_Tests.png`)
- [x] Cisco Packet Tracer — web server access (`Web_Server_Access.png`)
- [x] Cisco Packet Tracer — ACL: STAFF blocked from SERVER (`ACL_Staff_Blocked.png`)
- [x] Cisco Packet Tracer — ACL: ADMIN full access (`ACL_Admin_Access.png`)
- [x] Cisco Packet Tracer — ACL: GUEST isolation (`ACL_Guest_Isolation.png`)
- [x] Cisco Packet Tracer — VPN topology with branch (`VPN_Topology.png`)
- [x] Cisco Packet Tracer — VPN branch router config (`VPN_Branch_Router_Config.png`)
- [x] Cisco Packet Tracer — VPN HQ router config (`VPN_HQ_Router_Config.png`)
- [x] Cisco Packet Tracer — VPN branch connectivity test (`VPN_Branch_Ping_Tests.png`)
- [ ] Optional: tool dashboard or report summary
- [ ] Optional: TryHackMe room or scope (authorisation)

Name files so the report can cite them (e.g. “see screenshots/nmap_services_10.128.153.162.png”).
