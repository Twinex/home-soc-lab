# Incident Report: IR-003
## Meterpreter C2 Beaconing

---

| Field | Details |
|---|---|
| **Incident ID** | IR-003 |
| **Date Detected** | 2024-11-16 |
| **Severity** | Critical |
| **Status** | Closed |
| **Analyst** | Taiwo Oloyede Olawale |
| **Classification** | True Positive |

---

## Executive Summary

A Meterpreter reverse HTTP session was established from the victim host (`WIN10-VICTIM`) to the attacker's Metasploit listener (`192.168.56.101:4444`). The Elastic SIEM rule **SOC-LAB-003** detected the beaconing pattern — 20+ outbound connections from `powershell.exe` to the same external IP within a 10-minute window. The beacon interval was consistent at approximately 60 seconds, consistent with Meterpreter default staging behaviour.

---

## Timeline

| Time (UTC) | Event |
|---|---|
| 09:15:00 | Metasploit `multi/handler` started on attacker (192.168.56.101) |
| 09:15:42 | Malicious payload executed on WIN10-VICTIM |
| 09:15:43 | First outbound connection: WIN10-VICTIM → 192.168.56.101:4444 |
| 09:15:43 | Meterpreter session opened (Metasploit confirmed) |
| 09:16:43 | 2nd beacon — 60-second interval begins |
| 09:25:00 | 10th beacon — SIEM threshold reached |
| 09:25:05 | Alert: **SOC-LAB-003** triggered (Critical) |
| 09:26:00 | Analyst acknowledged alert |
| 09:30:00 | Endpoint isolated, session terminated |

---

## Indicators of Compromise (IOCs)

| Type | Value | Context |
|---|---|---|
| IP Address | 192.168.56.101 | C2 listener (attacker) |
| Port | 4444/TCP | Default Meterpreter port |
| Process | powershell.exe | Initiating beaconing process |
| Beacon Interval | ~60 seconds | Consistent with Meterpreter default |
| Parent Process | explorer.exe | Suspicious parent (not expected to spawn PowerShell) |
| File | payload.exe | Initial dropper (SHA256 redacted) |

---

## MITRE ATT&CK Mapping

| Tactic | Technique | ID |
|---|---|---|
| Execution | Command and Scripting Interpreter: PowerShell | T1059.001 |
| Command & Control | Application Layer Protocol: Web Protocols | T1071.001 |
| Command & Control | Non-Standard Port | T1571 |
| Defense Evasion | Process Injection | T1055 |

---

## Containment Actions

1. Isolated WIN10-VICTIM via Elastic Agent
2. Blocked destination IP `192.168.56.101` at firewall level
3. Killed malicious powershell.exe process
4. Captured memory dump for forensic analysis
5. Scanned for persistence mechanisms (scheduled tasks, registry run keys)

---

## Recommendations

- Implement **application whitelisting** (AppLocker / WDAC) to prevent unsigned payload execution
- Block outbound connections to non-standard ports at perimeter firewall
- Deploy **DNS filtering** (e.g., Cisco Umbrella) to block C2 domains
- Enable **PowerShell Script Block Logging** (Event ID 4104) for full command visibility
- Configure AMSI (Antimalware Scan Interface) for PowerShell payloads
- Consider deploying a **proxy** to intercept and inspect all outbound HTTP/HTTPS

---

## Lessons Learned

- Threshold-based detection (20 connections/10 min) was effective but introduced a 10-minute detection gap
- Consider supplementing with an ML anomaly job for unusual outbound connection frequency
- The `explorer.exe → powershell.exe` parent-child chain is a strong IOC that could trigger earlier
- Default Metasploit port 4444 should be on a blocklist — blocked faster in production environments
