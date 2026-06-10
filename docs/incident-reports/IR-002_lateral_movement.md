# Incident Report: IR-002
## Pass-the-Hash Lateral Movement

---

| Field | Details |
|---|---|
| **Incident ID** | IR-002 |
| **Date Detected** | 2024-11-15 |
| **Severity** | Critical |
| **Status** | Closed |
| **Analyst** | Taiwo Oloyede Olawale |
| **Classification** | True Positive |

---

## Executive Summary

Following simulated credential dumping from LSASS using Mimikatz on the initial victim (`WIN10-VICTIM`), the attacker passed the harvested NTLM hash to authenticate laterally to a second host (`WIN10-TARGET2`) without ever using the plaintext password. Elastic SIEM rule **SOC-LAB-002** (EQL sequence) detected the pattern: NTLM Type 3 network logon followed by process execution (`cmd.exe`) within 5 minutes from the same source host. Endpoint isolation was performed immediately.

---

## Timeline

| Time (UTC) | Event |
|---|---|
| 14:10:05 | Mimikatz executed on WIN10-VICTIM (Sysmon Event 10 — LSASS access) |
| 14:10:12 | NTLM hash harvested for Administrator account |
| 14:12:34 | Pass-the-Hash attempt from WIN10-VICTIM → WIN10-TARGET2 (Event ID 4624, Type 3, NTLM) |
| 14:12:35 | `cmd.exe` spawned on WIN10-TARGET2 under stolen credentials |
| 14:12:40 | SIEM alert: **SOC-LAB-002** triggered (EQL sequence match) |
| 14:14:00 | Analyst acknowledged and began investigation |
| 14:18:00 | WIN10-VICTIM isolated via Elastic Agent |
| 14:25:00 | Incident classified True Positive |

---

## Indicators of Compromise (IOCs)

| Type | Value | Context |
|---|---|---|
| Hostname | WIN10-VICTIM | Originating host (compromised) |
| Hostname | WIN10-TARGET2 | Target of lateral movement |
| Username | Administrator | Account hash stolen and reused |
| Process | mimikatz.exe | Credential dumping tool |
| Event ID | 4624 (Type 3, NTLM) | Lateral logon |
| Event ID | 10 (Sysmon) | LSASS memory access |
| Hash (NTLM) | [redacted] | Harvested hash |

---

## MITRE ATT&CK Mapping

| Tactic | Technique | ID |
|---|---|---|
| Credential Access | OS Credential Dumping: LSASS Memory | T1003.001 |
| Lateral Movement | Use Alternate Auth Material: Pass-the-Hash | T1550.002 |
| Lateral Movement | Remote Services: SMB/Windows Admin Shares | T1021.002 |
| Execution | Command and Scripting Interpreter: Windows Command Shell | T1059.003 |

---

## Containment Actions

1. Isolated WIN10-VICTIM immediately via Elastic Agent remote isolation
2. Reset Administrator account password and invalidated NTLM hash
3. Enabled Protected Users security group for privileged accounts
4. Reviewed WIN10-TARGET2 for further lateral movement or persistence

---

## Recommendations

- Enable **Credential Guard** to prevent LSASS memory dumps
- Restrict local Administrator account via **LAPS** (Local Administrator Password Solution)
- Block NTLM authentication where Kerberos is available
- Deploy **Sysmon** with LSASS protection rules (block rule on mimikatz signatures)
- Monitor for Sysmon Event ID 10 targeting lsass.exe

---

## Lessons Learned

- EQL sequence rule was highly effective — chained NTLM logon + process start detected in real-time
- LSASS access (Sysmon Event 10) was the earliest indicator and should trigger its own alert
- Time from attack to alert: ~5 seconds — excellent detection latency
- Credential Guard would have prevented this attack entirely
