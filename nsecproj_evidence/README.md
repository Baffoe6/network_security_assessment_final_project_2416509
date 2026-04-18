# nsecproj_evidence – TryHackMe Raw Evidence

This folder holds raw command and scan outputs from the TryHackMe AttackBox (or VM) for target 10.128.153.162. It is the local copy of what you save on the VM with `export OUTDIR="$HOME/nsecproj_evidence"` and the commands in `TryHackMe_Evidence_Commands.rtf`.

## Purpose

- Single evidence dump: All `tee` and Nmap `-oN`/`-oX` outputs from the step-by-step commands live here (or here after you download/copy from the AttackBox).
- Report and notes: Cite these files in the written report (§2 Methodology, §3 Findings) and in `notes/` (e.g. `notes/passive_recon.md`, `notes/active_recon.md`, `notes/findings.md`) so the artefact is consistent and auditable.
- Screenshots: Terminal screenshots of the same steps are in `screenshots/`; use both text exports (this folder) and screenshots for maximum evidence.

## Expected files (from TryHackMe command list)

| File | Source command / step | Use in report/notes |
|------|------------------------|----------------------|
| `whois_10.128.153.162.txt` | whois 10.128.153.162 | §2, passive_recon – RFC 1918 block |
| `nslookup_10.128.153.162.txt` | nslookup | passive_recon – DNS |
| `dig_ptr_10.128.153.162.txt` | dig -x (PTR) | passive_recon – reverse DNS |
| `nmap_topports_reason.txt` / `.xml` | nmap -sT -T4 --reason | §2, active_recon – open ports |
| `nmap_versions_scans.txt` / `.xml` | nmap -sV -sC -p 22,25,80,... | §2, protocols – service versions |
| `nmap_vuln_scripts.txt` / `.xml` | nmap --script vuln | §3 Findings, findings.md – CVEs/vulns |
| `nmap_ssl_cert_ciphers.txt` | nmap ssl-cert, ssl-enum-ciphers 993,995 | protocols – TLS/cert |
| `smtp_starttls_test.txt` | openssl s_client STARTTLS smtp | protocols, F4 – SMTP TLS |
| `http_head.txt` | curl -I http://10.128.153.162/ | protocols – HTTP headers |
| `http_nmap_scripts.txt` | nmap http-title, http-headers, ... | protocols – web enum |
| `nmap_os_fingerprint.txt` | nmap -O --osscan-guess | active_recon – OS |

Optional: `whatweb.txt` if whatweb runs successfully on the AttackBox.

## How to populate

1. On TryHackMe AttackBox: Set `OUTDIR="$HOME/nsecproj_evidence"`, run the commands from `TryHackMe_Evidence_Commands.rtf`; files are created in `$OUTDIR`.
2. Copy to this project: Download the folder from the AttackBox (e.g. zip and download, or copy-paste file contents) into this `NetworkSecurityProject/nsecproj_evidence/` so the full artefact is in one place.
3. Local scans: If you run Nmap from Windows (`scripts/run-nmap-*.ps1`), those outputs go to `scans/` by default; you can optionally copy key files here for a single evidence set, or keep both and cite either.

## Relationship to other project folders

| Folder | Role |
|--------|------|
| nsecproj_evidence/ | Raw text/XML from TryHackMe (whois, dig, nmap, curl, openssl). |
| scans/ | Scan outputs from local scripts or copied from nsecproj_evidence; scan log in `scans/README.md`. |
| screenshots/ | Screenshots of terminal/output; checklist in `screenshots/README.md`. |
| notes/ | Recon summaries, protocols, findings – cite files from nsecproj_evidence and screenshots. |

For submission, the assessor can use nsecproj_evidence as the primary raw evidence and screenshots as visual proof; notes/findings.md and the report tie them together with references.
