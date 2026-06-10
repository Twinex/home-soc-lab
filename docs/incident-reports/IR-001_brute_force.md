# Incident Report: IR-001
## SSH/RDP Brute Force Campaign

---

| Field | Details |
|---|---|
| **Incident ID** | IR-001 |
| **Date Detected** | 2024-11-14 |
| **Severity** | High |
| **Status** | Closed |
| **Analyst** | Taiwo Oloyede Olawale |
| **Classification** | True Positive |

---

## Executive Summary

A brute force campaign was detected originating from `192.168.56.101` (Kali Linux attacker VM) targeting the Windows 10 victim host over RDP (port 3389). Elastic SIEM rule **SOC-LAB-001** triggered after 15 failed authentication attempts within 60 seconds. The attacker was unable to successfully authenticate during the simulation window. No lateral movement was observed.

---

## Timeline

| Time (UTC) | Event |
|---|---|
| 10:02:15 | First failed logon detected (Event ID 4625) |
| 10:02:44 | 10th failed logon — SIEM alert triggered |
| 10:03:01 | 15th failed logon — Alert severity escalated to High |
| 10:03:20 | Brute force tool stopped (simulation end) |
| 10:05:00 | Analyst acknowledged alert in Kibana |
| 10:12:00 | Investigation complete, classified as True Positive |

---

## Indicators of Compromise (IOCs)

| Type | Value | Context |
|---|---|---|
| IP Address | 192.168.56.101 | Source of brute force |
| Username | Administrator | Target account |
| Event ID | 4625 | Failed logon |
| Event ID | 4740 | Account lockout triggered |

---

## MITRE ATT&CK Mapping

| Tactic | Technique | ID |
|---|---|---|
| Credential Access | Brute Force: Password Guessing | T1110.001 |

---

## Containment Actions

1. Blocked source IP `192.168.56.101` at host-based firewall
2. Enabled account lockout policy: 5 attempts / 30-minute lockout
3. Reviewed successful logons after the brute force window — none found
4. Recommended MFA enforcement on RDP

---

## Recommendations

- Enforce Multi-Factor Authentication for all RDP/VPN access
- Implement geo-blocking for countries with no business need
- Deploy network-level RDP gateway to remove direct RDP exposure
- Review and tighten account lockout policy (consider reducing to 3 attempts)

---

## Lessons Learned

- Detection rule fired correctly; threshold of 10 failures/60s is appropriate
- Account lockout confirmed after 5 attempts — defence-in-depth working
- Alert-to-acknowledgement time: 3 minutes — within L1 SLA target
