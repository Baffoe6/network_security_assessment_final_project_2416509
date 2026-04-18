# Defensive Controls Configuration

Project: Network Security Assessment — Final Project  
Target: 10.128.153.162 (TryHackMe lab — Debian 12 / Postfix / Dovecot / nginx / OpenSSH 9.2p1)  
Purpose: This document provides proposed defensive configurations addressing findings F1–F7,
serving as the "Configuration and monitoring of security solutions" artefact component.
Configurations are presented as deployment-ready snippets aligned with the recommendations
in the written report §5.

---

## 1. Host Firewall — UFW Rules (Addresses F1, F2)

UFW (Uncomplicated Firewall) is the Debian-native frontend to iptables/nftables.
The ruleset below implements a least-privilege network posture for this server.

### 1.1 Apply rules

```bash
# Reset to default-deny inbound
sudo ufw default deny incoming
sudo ufw default allow outgoing

# Allow SSH from trusted admin subnet only (hardened; replace 10.0.0.0/24 with actual admin net)
sudo ufw allow from 10.0.0.0/24 to any port 22 proto tcp comment 'SSH - admin subnet only'

# Allow HTTPS (encrypted web) — unrestricted
sudo ufw allow 443/tcp comment 'HTTPS'

# Restrict SMTP to TLS-only on port 465 (SMTPS) or STARTTLS on 587 (submission)
# Port 25 outbound (MTA-to-MTA relay) stays open; restrict inbound from untrusted sources
sudo ufw allow 465/tcp comment 'SMTPS'
sudo ufw allow 587/tcp comment 'SMTP submission'
sudo ufw deny in 25/tcp comment 'Block plaintext SMTP inbound from untrusted clients (F1)'

# Restrict mail retrieval to encrypted ports only
sudo ufw allow 993/tcp comment 'IMAPS'
sudo ufw allow 995/tcp comment 'POP3S'
sudo ufw deny in 110/tcp comment 'Block plaintext POP3 (F1)'
sudo ufw deny in 143/tcp comment 'Block plaintext IMAP (F1)'

# Block rpcbind entirely (not required for mail/web server)
sudo ufw deny in 111 comment 'Block rpcbind portmapper (F2)'

# Block HTTP plaintext (redirect to HTTPS handled at application layer — see §3)
sudo ufw deny in 80/tcp comment 'Block plaintext HTTP - HTTPS redirect in nginx (F1)'

# Enable and verify
sudo ufw enable
sudo ufw status verbose
```

### 1.2 Verification

After applying, confirm from an external host:

```bash
# Port 111 should appear closed/filtered
nmap -p 111 10.128.153.162

# Plaintext mail ports should appear closed/filtered
nmap -p 25,110,143 10.128.153.162

# Encrypted mail ports should be open, HTTP closed
nmap -p 80,443,465,587,993,995 10.128.153.162
```

Expected result: Ports 25 (inbound), 80, 110, 111, 143 filtered; 443, 465/587, 993, 995 open/accessible.

---

## 2. Postfix TLS Hardening (Addresses F4, F1)

Remediation for the anonymous Diffie-Hellman finding (F4). Edit `/etc/postfix/main.cf`:

```ini
# ── TLS hardening for Postfix (main.cf) ─────────────────────────────────────

# Use a CA-signed certificate in production (F7 remediation)
smtpd_tls_cert_file = /etc/ssl/certs/mailserver.crt
smtpd_tls_key_file  = /etc/ssl/private/mailserver.key

# Require TLS from untrusted clients (set to 'may' if some legacy
# clients must still connect without TLS during transition)
smtpd_tls_security_level = encrypt

# Restrict to TLS 1.2+ — disable obsolete protocol versions
smtpd_tls_protocols = !SSLv2, !SSLv3, !TLSv1, !TLSv1.1
smtpd_tls_mandatory_protocols = !SSLv2, !SSLv3, !TLSv1, !TLSv1.1

# Cipher suite restrictions — CRITICAL: exclude anonymous DH (F4 fix)
smtpd_tls_mandatory_ciphers = high
smtpd_tls_mandatory_exclude_ciphers = aNULL, eNULL, EXPORT, DES, RC4, MD5, PSK
smtpd_tls_exclude_ciphers = aNULL, eNULL, EXPORT, DES, RC4, MD5, PSK

# Outbound TLS (when Postfix sends mail to other MTAs)
smtp_tls_security_level = may
smtp_tls_protocols = !SSLv2, !SSLv3
smtp_tls_mandatory_protocols = !SSLv2, !SSLv3, !TLSv1, !TLSv1.1

# Log TLS activity for monitoring
smtpd_tls_loglevel = 1
smtp_tls_loglevel = 1
```

### Apply and verify

```bash
sudo systemctl reload postfix

# Confirm ADH cipher is no longer offered (should return no ssl-dh-params findings)
nmap -p 25 --script ssl-dh-params,ssl-enum-ciphers 10.128.153.162

# Confirm TLS 1.2/1.3 with no anonymous suites
openssl s_client -connect 10.128.153.162:25 -starttls smtp -no_tls1 -no_tls1_1
```

Expected result: `ssl-dh-params` returns no vulnerability; openssl confirms strong cipher (ECDHE/DHE with authentication).

---

## 3. nginx HTTPS and Security Headers (Addresses F1)

Edit `/etc/nginx/sites-available/default`:

```nginx
# ── HTTP → HTTPS redirect ──────────────────────────────────────────────────
server {
    listen 80 default_server;
    listen [::]:80 default_server;
    server_name _;

    # Permanent redirect to HTTPS
    return 301 https://$host$request_uri;
}

# ── HTTPS server block ─────────────────────────────────────────────────────
server {
    listen 443 ssl http2 default_server;
    listen [::]:443 ssl http2 default_server;
    server_name debra2.thm.local;

    # Certificate (replace with CA-signed cert in production — F7 fix)
    ssl_certificate     /etc/ssl/certs/debra2.thm.local.crt;
    ssl_certificate_key /etc/ssl/private/debra2.thm.local.key;

    # TLS hardening — disable obsolete protocols
    ssl_protocols TLSv1.2 TLSv1.3;
    ssl_prefer_server_ciphers on;
    ssl_ciphers 'ECDHE+AESGCM:ECDHE+CHACHA20:DHE+AESGCM:!aNULL:!eNULL:!EXPORT:!RC4';

    # Security response headers
    add_header Strict-Transport-Security "max-age=31536000; includeSubDomains; preload" always;
    add_header X-Content-Type-Options    "nosniff" always;
    add_header X-Frame-Options           "SAMEORIGIN" always;
    add_header Content-Security-Policy   "default-src 'self'" always;
    add_header Referrer-Policy           "strict-origin-when-cross-origin" always;

    root /var/www/html;
    index index.html;
}
```

### Apply and verify

```bash
sudo nginx -t && sudo systemctl reload nginx

# Confirm redirect
curl -I http://10.128.153.162
# Expected: 301 Moved Permanently → https://...

# Confirm security headers present
curl -I https://10.128.153.162 --insecure
# Expected: Strict-Transport-Security, X-Content-Type-Options, X-Frame-Options etc.
```

---

## 4. Dovecot TLS-Only Configuration (Addresses F1)

Edit `/etc/dovecot/conf.d/10-ssl.conf`:

```ini
# ── Dovecot SSL hardening (10-ssl.conf) ───────────────────────────────────

ssl = required                          # Reject plaintext connections
ssl_cert = </etc/ssl/certs/dovecot.crt  # Replace with CA-signed cert (F7)
ssl_key  = </etc/ssl/private/dovecot.key

# Disable obsolete protocol versions
ssl_min_protocol = TLSv1.2

# Strong cipher suites — exclude anonymous DH and export ciphers
ssl_cipher_list = ECDHE+AESGCM:ECDHE+CHACHA20:DHE+AESGCM:!aNULL:!eNULL:!RC4:!EXPORT
ssl_prefer_server_ciphers = yes
```

Edit `/etc/dovecot/conf.d/10-master.conf` — disable plaintext listeners:

```ini
service imap-login {
  inet_listener imap {
    port = 0            # Disable plaintext IMAP port 143
  }
  inet_listener imaps {
    port = 993
    ssl = yes
  }
}

service pop3-login {
  inet_listener pop3 {
    port = 0            # Disable plaintext POP3 port 110
  }
  inet_listener pop3s {
    port = 995
    ssl = yes
  }
}
```

```bash
sudo systemctl reload dovecot
nmap -p 110,143,993,995 10.128.153.162
# Expected: 110 and 143 closed; 993 and 995 open
```

---

## 5. SSH Hardening and fail2ban IDS (Addresses F3)

### 5.1 SSH hardening — `/etc/ssh/sshd_config`

```ini
# ── Harden OpenSSH to reduce F3 exploit surface ──────────────────────────

# Disable password authentication (use key-based auth only)
PasswordAuthentication no
ChallengeResponseAuthentication no
UsePAM yes

# Restrict root login
PermitRootLogin no

# Limit login window (reduces CVE-2024-6387 race condition window)
LoginGraceTime 20

# Restrict to authorised users/groups
AllowGroups sshusers

# Log level for SIEM integration
LogLevel VERBOSE

# Only allow strong key exchange algorithms
KexAlgorithms curve25519-sha256,curve25519-sha256@libssh.org,ecdh-sha2-nistp256,diffie-hellman-group16-sha512,diffie-hellman-group18-sha512
Ciphers aes256-gcm@openssh.com,aes128-gcm@openssh.com,chacha20-poly1305@openssh.com
MACs hmac-sha2-256-etm@openssh.com,hmac-sha2-512-etm@openssh.com
```

```bash
sudo systemctl reload sshd
```

### 5.2 fail2ban — SSH intrusion detection and ban

Install and configure `/etc/fail2ban/jail.local`:

```ini
[DEFAULT]
bantime  = 3600      ; ban for 1 hour
findtime = 600       ; within 10-minute window
maxretry = 3         ; after 3 failed attempts

[sshd]
enabled   = true
port      = ssh
filter    = sshd
logpath   = /var/log/auth.log
maxretry  = 3
bantime   = 86400    ; 24-hour ban for SSH brute force

[postfix-sasl]
enabled  = true
port     = smtp,465,587
filter   = postfix-sasl
logpath  = /var/log/mail.log
maxretry = 3

[nginx-http-auth]
enabled  = true
filter   = nginx-http-auth
logpath  = /var/log/nginx/error.log
maxretry = 5
```

```bash
sudo systemctl enable --now fail2ban
sudo fail2ban-client status sshd
```

fail2ban acts as a host-based IPS — it monitors log files in real time, detects brute-force
and abuse patterns, and automatically adds iptables DROP rules to block attacking IPs.
This addresses the SSH brute-force threat (MITRE ATT&CK T1110) that would exploit F3.

---

## 6. rpcbind Disable (Addresses F2)

```bash
# Disable and stop rpcbind if NFS/NIS services are not required
sudo systemctl disable --now rpcbind rpcbind.socket

# Verify
sudo systemctl status rpcbind
nmap -p 111 10.128.153.162   # Should show port as closed or filtered
```

---

## 7. Centralised Logging and SIEM Integration

### 7.1 rsyslog — forward logs to central SIEM

Edit `/etc/rsyslog.conf` (or add `/etc/rsyslog.d/50-siem.conf`):

```bash
# Forward all auth, mail, and daemon logs to SIEM collector (replace with actual SIEM IP)
.auth;mail.;daemon.*    @192.168.1.10:514
```

### 7.2 Log sources to monitor

| Service | Log path | Key events to alert on |
|---------|----------|------------------------|
| SSH | `/var/log/auth.log` | Failed logins (T1110), root login attempts |
| Postfix | `/var/log/mail.log` | AUTH failures, relay attempts, TLS errors |
| Dovecot | `/var/log/mail.log` | Failed IMAP/POP3 auth attempts |
| nginx | `/var/log/nginx/access.log`, `error.log` | 4xx/5xx rates, scanning patterns |
| fail2ban | `/var/log/fail2ban.log` | Ban events indicate active attack |
| UFW/kernel | `/var/log/kern.log` | Blocked connection attempts on closed ports |

### 7.3 Snort/Suricata IDS rule examples

The following signatures would detect active exploitation of the findings:

```
# Detect SMTP anonymous DH cipher negotiation attempt (F4)
alert tcp any any -> 10.128.153.162 25 (msg:"SMTP ADH cipher suite offered"; \
  content:"TLS_DH_anon"; nocase; sid:1000001; rev:1;)

# Detect rpcbind probing (F2)
alert tcp any any -> 10.128.153.162 111 (msg:"RPC portmapper query"; \
  content:"|00 00 00 01|"; depth:4; sid:1000002; rev:1;)

# Detect SSH brute force (pattern: >3 SYN to port 22 per 10s)
alert tcp any any -> 10.128.153.162 22 (msg:"SSH brute force attempt"; \
  flags:S; threshold: type both, track by_src, count 3, seconds 10; sid:1000003; rev:1;)
```

---

## 8. Network Segmentation — Cisco Packet Tracer Design

A simulated network was built in Cisco Packet Tracer to demonstrate VLAN-based segmentation and controlled inter-VLAN routing as defensive controls. This directly evidences the network-layer security posture recommended in §5 and aligns with ISO 27001 A8.22 (Segregation of networks).

### 8.1 Topology

The design places servers (web/mail) and clients in separate VLANs, with a management VLAN for administrative access. Inter-VLAN routing is handled by a router using 802.1Q sub-interfaces on a trunk link to the switch.

- Figure 8 — Network topology: `../screenshots/Figure8_Topology.png`
- Figure 9 — Switch VLAN configuration: `../screenshots/Figure9_VLAN_Config.png`
- Figure 10 — Router sub-interfaces: `../screenshots/Figure10_Router_Subinterfaces.png`

### 8.2 Verification

Connectivity was verified via ping tests between VLANs and HTTP access to the web server from the client VLAN:

- Figure 11 — Ping tests: `../screenshots/Figure11_Ping_Tests.png`
- Figure 12 — Web server access: `../screenshots/Figure12_Web_Server_Access.png`

ACLs can be applied on the router sub-interfaces to restrict traffic between VLANs (e.g., deny client VLAN from reaching management VLAN, allow only HTTPS from client VLAN to server VLAN). This enforces least-privilege at the network layer.

---

## 9. Verification Summary

After applying all controls above, re-run the full assessment scan to confirm remediation:

```bash
# Full re-scan
nmap -sT -sV -p 22,25,80,110,111,143,443,465,587,993,995 \
  --script ssl-dh-params,ssl-enum-ciphers,http-security-headers,vuln \
  -T4 -oN rescans/post_remediation_$(date +%Y%m%d).txt \
  10.128.153.162

# Check no anonymous DH — expect no ssl-dh-params VULNERABLE output (F4 resolved)
# Check no HTTP security header warnings (F1 partially resolved)
# Check port 111 filtered (F2 resolved)
# Check ports 110, 143 no longer open (F1 resolved)
```

Expected residual findings after full remediation:
- F3 (OpenSSH CVEs): depends on patch status — validate via Debian security tracker.
- F7 (self-signed cert): resolved only if CA-signed cert deployed.
- All other findings: resolved by configuration changes above.
