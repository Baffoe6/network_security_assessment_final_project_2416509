# Risk Assessment Matrix

Use this to prioritise risks by likelihood and impact. Refer to it in report §4 (Risk Assessment).

---

## 5×5 risk matrix (example)

Likelihood: 1 = Rare, 2 = Unlikely, 3 = Possible, 4 = Likely, 5 = Almost certain  
Impact: 1 = Negligible, 2 = Minor, 3 = Moderate, 4 = Major, 5 = Severe  

| Impact → Likelihood ↓ | 1 | 2 | 3 | 4 | 5 |
|----------------------|---|---|---|---|---|
| 5 | 5 | 10 | 15 | 20 | 25 |
| 4 | 4 | 8 | 12 | 16 | 20 |
| 3 | 3 | 6 | 9 | 12 | 15 |
| 2 | 2 | 4 | 6 | 8 | 10 |
| 1 | 1 | 2 | 3 | 4 | 5 |

Typical bands: 1–4 Low, 5–9 Medium, 10–16 High, 17–25 Critical. Adjust to match your module’s definitions.

---

## 3×3 simplified matrix

| | Low impact | Medium impact | High impact |
|--|----------------|-------------------|-----------------|
| Low likelihood | Low | Low | Medium |
| Medium likelihood | Low | Medium | High |
| High likelihood | Medium | High | Critical |

---

## How to use in the report

1. For each major finding, assign likelihood (e.g. “exploit is public, so Likely”) and impact (e.g. “remote code execution = Severe”).
2. Plot on the matrix and get a risk level (e.g. High/Critical).
3. Prioritise recommendations by this risk level.
4. Summarise overall security posture (e.g. “Overall risk: Medium; two High risks from outdated SSH and exposed MySQL.”).

---

## Example (fill with your findings)

| Finding | Likelihood | Impact | Risk level |
|---------|------------|--------|------------|
| F1 – Outdated SSH with CVE | 4 | 4 | High |
| F2 – HTTP only, no HTTPS | 3 | 2 | Medium |
| F3 – MySQL bound to 0.0.0.0 | 3 | 4 | High |

Overall posture: (e.g. Medium–High; address F1 and F3 first.)
