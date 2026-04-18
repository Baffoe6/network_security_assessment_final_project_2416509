# Active Reconnaissance

Target: 10.128.153.162 (TryHackMe lab)

---

## Commands used

### Ping (host alive check)

```bash
ping -c 4 10.128.153.162
```

Result:  
Reply received from `10.128.153.162` (4 packets). RTTs were ~`0.272–0.316 ms` (avg ~`0.302 ms`).

---

### Traceroute (path to host)

```bash
traceroute -n 10.128.153.162
# (Windows equivalent: tracert 10.128.153.162)
```

Result:  
Trace reached `10.128.153.162` quickly (1 hop shown in evidence). Example timing shown in screenshot: ~`0.350–0.410 ms`.

---

### Nmap host discovery

From project root (run from `scripts/` or use full path):

```powershell
nmap -sn 10.128.153.162
```

Or use the script (saves to `scans/`):

```powershell
.\scripts\run-nmap-quick.ps1
```

Result:  
(e.g. "Host is up" – note in scans/ping_.txt.)*

---

### Nmap port and service discovery

Command used (TryHackMe AttackBox): `nmap -sT -T4 --reason 10.128.153.162`  
Hostname: ip-10-128-153-162.eu-west-3.compute.internal | Host: up (echo-reply received; very low latency) | Scan: 992 ports closed, 8 open.

Open ports / services:

| Port | State | Service | Reason |
|------|--------|---------|--------|
| 22   | open  | ssh     | syn-ack |
| 25   | open  | smtp    | syn-ack |
| 80   | open  | http    | syn-ack |
| 110  | open  | pop3    | syn-ack |
| 111  | open  | rpcbind | syn-ack |
| 143  | open  | imap    | syn-ack |
| 993  | open  | imaps   | syn-ack |
| 995  | open  | pop3s   | syn-ack |

Note: -sT = TCP connect scan. Run a version scan (-sV) or scripts/run-nmap-basic.ps1 for version/banner info.

---

### Nmap OS fingerprint (optional)

Command used (AttackBox): `nmap -sT -O --osscan-guess -p 22,80,110,143,993 10.128.153.162 -oN "$OUTDIR/nmap_os_fingerprint.txt"`

Result: Host up (latency ~0.00033s). Ports 22, 80, 110, 143, 993 open. Nmap reported that OS detection may be unreliable because no closed port was found (all scanned ports were open). Aggressive OS guesses: Linux kernel (e.g. 3.1, 3.2, 3.8, 3.16; 93–95% confidence). Network distance: 1 hop. Scan duration ~4.06 s.

Evidence: `screenshots/nmap_os_fingerprint_10.128.153.162.png`

---

## Summary

- Host reachable: Yes  
- Open ports: 22, 25, 80, 110, 111, 143, 993, 995  
- Notable services: SSH, web (HTTP), mail (SMTP, POP3, IMAP, POP3S, IMAPS), rpcbind  
- OS fingerprint: Linux kernel (guesses; reliability limited by lack of closed ports).  
- Evidence: Ping/Traceroute `screenshots/recon_ping_traceroute_10.128.153.162.png`; Nmap ports `screenshots/nmap_ports_reason_10.128.153.162.png` (+ `_2`); OS fingerprint `screenshots/nmap_os_fingerprint_10.128.153.162.png`; add scan export(s) to `scans/` if run from local scripts.
