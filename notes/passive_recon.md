# Passive Reconnaissance

Target: 10.128.153.162 (TryHackMe lab)  
Note: TryHackMe lab IPs are often not in public DNS or WHOIS; document results either way.

---

## Commands used

### whois (domain or IP)

Command used (AttackBox): `whois 10.128.153.162`

Output / findings:  
Query returns registration data for the entire 10.0.0.0/8 block (ARIN), not host-specific data:

- NetRange: 10.0.0.0 – 10.255.255.255  
- CIDR: 10.0.0.0/8  
- NetName: PRIVATE-ADDRESS-ABLK-RFC1918-IANA-RESERVED  
- Organization: Internet Assigned Numbers Authority (IANA)  
- Updated: 2024-05-24  
- Comment: Addresses reserved for private, independently operated networks per RFC 1918 (not for public Internet routing).  
- OrgName: IANA / ICANN  
- Abuse/Tech contact: abuse@iana.org, ref: https://rdap.arin.net/registry/entity/IANA-IP-ARIN  

No organisation or hostname specific to 10.128.153.162; confirms target is in private lab space (consistent with TryHackMe).

Evidence: `screenshots/whois_10.128.153.162.png` (and `whois_10.128.153.162_2.png`–`_4.png` if citing multiple frames).

---

### nslookup

Check DNS resolution (forward and optional reverse):

```bash
nslookup 10.128.153.162
nslookup <hostname>   # if room provides a name
```

Output / findings:  
Reverse/DNS lookup returned a PTR record naming the host:
- PTR: `ip-10-128-153-162.eu-west-3.compute.internal`

Evidence: `screenshots/recon_nslookup_dig_ptr_10.128.153.162.png`

---

### dig

Alternative DNS queries (A, PTR, etc.):

```bash
dig 10.128.153.162
dig -x 10.128.153.162   # reverse lookup
```

Output / findings:  
PTR lookup confirmed the reverse DNS mapping:
- `162.153.128.10.in-addr.arpa. 212 IN PTR ip-10-128-153-162.eu-west-3.compute.internal`

Evidence: `screenshots/recon_nslookup_dig_ptr_10.128.153.162.png`

---

## Summary

| Check | Result |
|-------|--------|
| WHOIS | 10.128.153.162 in IANA 10.0.0.0/8 block; RFC 1918 private range; no host-specific registration. |
| Forward DNS | (Fill if run: nslookup/dig on IP or room hostname.) |
| Reverse DNS (PTR) | `ip-10-128-153-162.eu-west-3.compute.internal` |

Conclusion: WHOIS confirms the target is within a private (RFC 1918) address block with no public registration or hostname data. Passive recon yielded no identifying organisational or DNS information; enumeration relied on active scanning (Nmap).
