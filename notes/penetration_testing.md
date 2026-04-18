# Penetration Testing — Controlled Exploitation Verification

Target: 10.128.153.162 (TryHackMe lab)  
Authorisation: TryHackMe platform and room scope. No destructive actions performed.  
Framework: NIST SP 800-115 Attack Phase; OWASP WSTG-CRYP-01 (Transport Layer Security).

---

## Overview

This document records the controlled exploitation verification phase of the assessment.
The approach falls within NIST SP 800-115's Attack phase: using gained knowledge from the
Discovery phase to confirm exploitability without causing harm or making system changes.
Two techniques were used:

1. Active TLS cipher exploitation probe — Nmap `ssl-dh-params` NSE script actively probed
   the SMTP STARTTLS service to force cipher-suite negotiation and confirm ADH is accepted.
2. Manual SMTP STARTTLS session — `openssl s_client` was used to initiate a full TLS
   handshake with the SMTP service, verifying the self-signed certificate and confirming the
   service's TLS behaviour.

No credentials were obtained, no data was read or modified, and no Metasploit or exploit
framework was used. Active exploitation (e.g., full MITM relay) was not performed because it
was outside the defined scope; the objectives were satisfied by confirming the vulnerability
is exploitable in principle (i.e., the server negotiates the insecure cipher suite on request).

---

## Technique 1 — SMTP STARTTLS ADH Cipher Suite Probe (F4 PoC)

### Tool and command

```bash
nmap -sT -p 25 --script ssl-dh-params,ssl-enum-ciphers -T4 10.128.153.162
```

(Run as part of the full vuln scan saved to `nsecproj_evidence/nmap_vuln_scripts.txt`)

### What this test does

`ssl-dh-params` sends a ClientHello to the SMTP STARTTLS service advertising anonymous
Diffie-Hellman cipher suites. If the server accepts and responds with an ADH cipher in its
ServerHello, the script records it as VULNERABLE. This is an active, controlled exploitation
probe: it forces the server to negotiate the insecure cipher and captures the parameters
(modulus, generator, public key).

### Result — CONFIRMED VULNERABLE

```
PORT   STATE SERVICE
25/tcp open  smtp
| ssl-dh-params:
|   VULNERABLE:
|   Anonymous Diffie-Hellman Key Exchange MitM Vulnerability
|     State: VULNERABLE
|       Transport Layer Security (TLS) services that use anonymous
|       Diffie-Hellman key exchange only provide protection against passive
|       eavesdropping, and are vulnerable to active man-in-the-middle attacks
|       which could completely compromise the confidentiality and integrity
|       of any data exchanged over the resulting session.
|     Check results:
|       ANONYMOUS DH GROUP 1
|             Cipher Suite: TLS_DH_anon_WITH_CAMELLIA_128_CBC_SHA
|             Modulus Type: Safe prime
|             Modulus Source: RFC2409/Oakley Group 2
|             Modulus Length: 1024
|             Generator Length: 8
|             Public Key Length: 1024
```

Evidence: `nsecproj_evidence/nmap_vuln_scripts.txt` (lines ~115–130);
`nsecproj_evidence/nmap_vuln_scripts.xml`; `screenshots/nmap_vuln_smtp_anon_dh_10.128.153.162.png`

### Exploitation path confirmed

A real attacker using a tool such as `mitmproxy`, `Ettercap`, or a custom TLS proxy could:

1. Achieve a network-adjacent position (e.g., ARP spoofing on the LAN — MITRE T1557.002).
2. Intercept the SMTP connection attempt from a mail client to port 25.
3. Advertise only `TLS_DH_anon_WITH_CAMELLIA_128_CBC_SHA` in the ClientHello.
4. The server (as confirmed above) will accept this cipher and complete the handshake.
5. Because ADH provides no server authentication, the client has no TLS error to detect.
6. The attacker decrypts and can read or modify all SMTP traffic (credentials, message content,
   SASL exchanges).

This PoC confirms the vulnerability is directly exploitable; no further active exploitation
was performed because proof-of-exploitability has been established at step 4.

---

## Technique 2 — Manual SMTP STARTTLS Handshake (F4 / F7 PoC)

### Tool and command

```bash
openssl s_client -connect 10.128.153.162:25 -starttls smtp
```

Evidence: `nsecproj_evidence/smtp_starttls_test.txt`; `screenshots/openssl_smtp_starttls_10.128.153.162.png`

### What this test does

Manually initiates an SMTP STARTTLS session and captures the full TLS handshake. This is a
standard manual penetration testing technique for verifying TLS configuration:

- Confirms the certificate presented (subject, issuer, validity) — evidencing F7.
- Captures the negotiated cipher suite and TLS version.
- Provides independent confirmation of the self-signed certificate (Verify return code: 18).

### Key result extract

```
Certificate chain
  0 s:CN = debra2.thm.local
    i:CN = debra2.thm.local   ← Self-signed: subject == issuer
Verification error: self-signed certificate
New, TLSv1.3, Cipher is TLS_AES_256_GCM_SHA384
Verify return code: 18 (self-signed certificate)
```

Interpretation: When the client negotiates modern TLS 1.3, the server falls back to a
strong cipher. The ADH cipher is offered alongside TLS 1.3 — depending on the connecting
client's cipher preference. Older or misconfigured SMTP clients that do not enforce TLS 1.3
can be forced by the server to negotiate ADH (as confirmed by Technique 1). The self-signed
certificate is confirmed, evidencing F7.

---

## Technique 3 — HTTP Request and Header Injection Testing (F1)

### Tool and command

```bash
curl -I http://10.128.153.162
nmap -sT -p 80 --script http-title,http-methods,http-security-headers 10.128.153.162
```

Evidence: `nsecproj_evidence/http_head.txt`; `nsecproj_evidence/http_nmap_scripts.txt`;
`screenshots/http_curl_headers_10.128.153.162.png`; `screenshots/nmap_http_scripts_80_10.128.153.162.png`

### Result

The HTTP service on port 80 responds with `200 OK` over plaintext with no HTTPS redirect.
No `Strict-Transport-Security`, `Content-Security-Policy`, `X-Frame-Options`,
or `X-Content-Type-Options` headers are present. This confirms the server accepts and
processes unauthenticated plaintext HTTP requests with no security controls — evidencing F1.

---

## Exploitation Not Performed

The following were assessed as outside scope and not performed:

| Technique | Reason not performed |
|-----------|----------------------|
| Full MITM relay (Ettercap/mitmproxy) against SMTP | Requires additional network position; out of scope; exploitability confirmed at cipher negotiation layer |
| SSH brute force or credential testing | No authorisation for authentication testing |
| CVE-2024-6387 (regreSSHion) exploit | Not confirmed applicable to this Debian build; exploit code exists publicly but execution without confirmation would be irresponsible |
| nginx exploitation (CVE-2022-41741) | Module enablement unconfirmed; out of scope |
| DoS testing | Explicitly excluded from scope in `docs/AUTHORISATION_SCOPE.md` |

All three techniques performed are read-only, non-destructive, and are standard penetration
testing methods used during authenticated assessments. No system state was altered, no
credentials were captured, and no data was exfiltrated.

---

## Summary

| Technique | Finding evidenced | Tool | Status |
|-----------|------------------|------|--------|
| SMTP STARTTLS ADH cipher probe | F4 (High) | Nmap ssl-dh-params | Confirmed vulnerable |
| Manual SMTP TLS handshake | F4, F7 | openssl s_client | Confirmed vulnerable |
| HTTP plaintext request / header analysis | F1 | curl, Nmap NSE | Confirmed exposed |
