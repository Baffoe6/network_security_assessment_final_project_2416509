# Protocol and Service Analysis

Target: 10.128.153.162 (TryHackMe lab)  
Source: Populate from Nmap results (`scans/nmap_basic_.txt`, `nmap_vuln_.txt`) and manual checks.

---

## Service checklist

From Nmap TCP connect scan (AttackBox): 10.128.153.162.

| Port | Protocol / Service | Banner / Version | Secure? (Y/N) | Notes |
|------|--------------------|-------------------|---------------|--------|
| 22   | SSH                | OpenSSH 9.2p1 (Debian 2+deb12u3) | Y             | Check for SSH CVEs; SSH provides encrypted transport on port 22 |
| 25   | SMTP               | Postfix smtpd | N             | STARTTLS supported (from banner/scripts); test open relay only if required/authorised |
| 80   | HTTP               | nginx 1.22.1 (nginx on Debian) | N             | Plain HTTP; check if it redirects to HTTPS (if 443 not open, may be missing) |
| 110  | POP3               | Dovecot pop3d | N             | Plaintext POP3; prefer POP3S/STARTTLS |
| 111  | rpcbind            | 2-4 (RPC #100000) | N             | Can expose RPC services; restrict/firewall if not needed |
| 143  | IMAP               | Dovecot imapd (STARTTLS capability shown) | N             | Plaintext IMAP available; encrypted IMAPS on 993 |
| 993  | IMAPS              | Dovecot imapd | Y             | TLS cert CN `debra2.thm.local` (self-signed/room CA likely) |
| 995  | POP3S              | Dovecot pop3d | Y             | TLS cert CN `debra2.thm.local` (self-signed/room CA likely) |

Not open on this host (from scan): 21 (FTP), 23 (Telnet), 443 (HTTPS), 3306 (MySQL), 3389 (RDP). Run version scan and vuln scripts for CVE/banner details.

---

## Protocol-specific notes

### HTTP (80) vs HTTPS (443)

- HTTP only: Traffic in clear text; recommend HTTPS and redirect.
- HTTPS: Note TLS version (e.g. 1.2+), certificate validity, mixed content.
- Web enumeration (80): `curl -I` returned HTTP/1.1 200 OK; Server: nginx/1.22.1; Content-Type text/html; Content-Length 867; Last-Modified Tue, 10 Aug 2021 10:44:19 GMT; Connection keep-alive; ETag; Accept-Ranges bytes. Nmap scripts on port 80: http-title "Welcome to nginx on Debian!"; http-methods GET, HEAD; http-security-headers script returned no string (script bug or no security headers present). whatweb was attempted but failed with a Ruby LoadError (cannot load file whatweb) on the AttackBox.
- Evidence: `screenshots/http_curl_headers_10.128.153.162.png`, `screenshots/nmap_http_scripts_80_10.128.153.162.png`, `screenshots/whatweb_error_10.128.153.162.png`.
- Findings: HTTP open; default nginx on Debian page; no HTTPS redirect (443 not in scope); security headers not confirmed (script issue). Recommend enabling HTTPS and security headers (e.g. X-Content-Type-Options, Content-Security-Policy, Strict-Transport-Security when TLS is used).

### SSH (22) vs Telnet (23)

- SSH: Preferred; note version and algo support if relevant.
- Telnet: Insecure; document if present and recommend disabling.
- Findings: (e.g. "SSH only; no Telnet." or "Telnet open on 23 – High risk.")

### FTP (21)

- Anonymous: Test only if in scope; document.
- Plaintext: Credentials and data unencrypted; recommend SFTP/SSH.
- Findings: (e.g. "FTP anonymous allowed" or "FTP not in use.")

### Mail (SMTP 25, POP3 110, IMAP 143, IMAPS 993, POP3S 995)

- Present: SMTP (25), POP3 (110), IMAP (143), IMAPS (993), POP3S (995). Both plaintext and TLS mail ports open.
- Encryption: Plaintext ports (25, 110, 143) in use; encrypted alternatives (993, 995) also open. Prefer TLS and disable or restrict plaintext if not needed.
- Open relay: Test SMTP (25) only if in scope.
- Findings: Dovecot mail services are exposed on multiple ports; plaintext mail protocols (25/110/143) increase credential/interception risk. TLS endpoints use certificate CN `debra2.thm.local` (from Nmap banner/cert output). Vulnerability scripting also indicates SMTP STARTTLS supports anonymous DH key exchange, increasing MITM risk (see `screenshots/nmap_vuln_smtp_anon_dh_10.128.153.162.png`).
- TLS/SSL evidence (993, 995, and SMTP STARTTLS): Nmap `ssl-cert` and `ssl-enum-ciphers` on 993/995 show Grade A cipher strength (TLSv1.2 and TLSv1.3; DHE-RSA 4096, ECDHE-RSA secp256r1; compressors NULL). Certificate subject/issuer CN is debra2.thm.local (self-signed; validity 2021-08-10 to 2031-08-08). OpenSSL `s_client` to port 25 with STARTTLS smtp confirms the same self-signed cert. Evidence: `screenshots/nmap_ssl_993_995_ciphers_10.128.153.162.png`, `nmap_ssl_cert_ciphers_10.128.153.162_2.png`, `nmap_ssl_995_pop3s_cert_10.128.153.162.png`, `nmap_ssl_ciphers_tls13_10.128.153.162.png`, `openssl_sclient_10.128.153.162.png`, `openssl_smtp_starttls_10.128.153.162.png`.

### Database (e.g. MySQL 3306)

- Exposed to network: Often a finding if bound to 0.0.0.0.
- Findings: (e.g. "MySQL exposed; restrict to app server.")

---

## Summary

Target exposes SSH (22) with OpenSSH 9.2p1, a web service on HTTP/80 (nginx 1.22.1), and a full mail stack via Postfix (SMTP/25 with STARTTLS) and Dovecot on POP3/110, IMAP/143, and encrypted endpoints IMAPS/993 and POP3S/995. A rpcbind service is exposed on 111 (RPC 2-4). HTTP and plaintext mail protocols (25/110/143) increase credential interception risk, while TLS endpoints present a certificate with CN `debra2.thm.local` (lab environment). Next: use vuln script output to identify specific CVEs and document them in `notes/findings.md`.

Evidence: Nmap banner/version output screenshots `screenshots/nmap_versions_10.128.153.162.png`, `screenshots/nmap_versions_10.128.153.162_2.png`, and `screenshots/nmap_versions_10.128.153.162_3.png`. TLS/SSL: `screenshots/nmap_ssl_993_995_ciphers_10.128.153.162.png`, `nmap_ssl_cert_ciphers_10.128.153.162_2.png`, `nmap_ssl_995_pop3s_cert_10.128.153.162.png`, `nmap_ssl_ciphers_tls13_10.128.153.162.png`, `openssl_sclient_10.128.153.162.png`, `openssl_smtp_starttls_10.128.153.162.png`.
