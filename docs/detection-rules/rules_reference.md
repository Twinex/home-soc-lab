# Detection Rules Reference
## Home SOC Lab — Custom Rules Documentation

---

## Overview

All rules are written for **Elastic Security (SIEM)** using KQL, EQL, or Threshold logic. Import `.ndjson` files via:
**Kibana → Security → Rules → Import Rules**

---

## Rule Index

| Rule ID | Name | Type | Severity | MITRE |
|---|---|---|---|---|
| SOC-LAB-001 | SSH/RDP Brute Force | Threshold | High | T1110.001 |
| SOC-LAB-002 | Pass-the-Hash Detection | EQL Sequence | Critical | T1550.002 |
| SOC-LAB-003 | C2 Periodic Beaconing | Threshold | Critical | T1071.001 |

---

## SOC-LAB-001: Brute Force (Threshold Rule)

**File:** `rules/brute-force/ssh_rdp_brute_force.ndjson`

```
Type:       Threshold
Language:   KQL
Query:      event.code: "4625" OR (event.category: "authentication" AND event.outcome: "failure")
Threshold:  ≥10 events grouped by source.ip within 1 minute
Severity:   High (73)
Index:      winlogbeat-*, logs-endpoint.events.*, .ds-logs-*
```

**Tuning History:**
- Initial threshold: 5 — generated too many FPs from service accounts
- Tuned to: 10 — balanced sensitivity without excessive noise
- Future: Consider adding exception for known service account IPs

---

## SOC-LAB-002: Pass-the-Hash (EQL Sequence Rule)

**File:** `rules/lateral-movement/pass_the_hash_detection.ndjson`

```
Type:       EQL Sequence
Language:   EQL
Sequence:
  1. authentication [event.code == "4624"
                     AND winlog.logon.type == "Network"
                     AND AuthenticationPackageName == "NTLM"
                     AND source.ip NOT IN (localhost)]
  2. process        [event.type == "start"
                     AND process.name IN ("cmd.exe", "powershell.exe", ...)]
Max span:   5 minutes
Severity:   Critical (85)
Index:      winlogbeat-*, logs-endpoint.events.*
```

**Why EQL Sequence?**
A single NTLM Type 3 logon is noisy (many legitimate uses). Chaining it with a process start on the same host within 5 minutes dramatically reduces FPs and confirms post-exploitation activity.

---

## SOC-LAB-003: C2 Beaconing (Threshold Rule)

**File:** `rules/c2-beaconing/c2_periodic_beaconing.ndjson`

```
Type:       Threshold
Language:   KQL
Query:      event.category: "network" AND event.type: "connection"
            AND network.direction: "outbound"
            AND NOT destination.ip: (private ranges)
            AND process.name: (suspicious process list)
Threshold:  ≥20 events grouped by [destination.ip, process.entity_id]
Interval:   10 minutes
Severity:   Critical (90)
Index:      logs-endpoint.events.*, packetbeat-*, .ds-logs-*
```

**Known Limitations:**
- 10-minute detection window means initial access is not caught immediately
- Supplement with ML anomaly job for faster detection
- Legitimate update services may trigger — add to exception list after verification

---

## Alert Threshold Tuning Log

| Rule | Original Threshold | Tuned Threshold | Reason | Date |
|---|---|---|---|---|
| SOC-LAB-001 | 5 failures | 10 failures | Too many FPs from scheduled tasks | 2024-11-10 |
| SOC-LAB-003 | 10 connections | 20 connections | Legitimate apps triggered at lower value | 2024-11-13 |

---

## Planned Rules

| Rule Name | Type | Status |
|---|---|---|
| Process Injection via CreateRemoteThread | EQL | Planned |
| Abnormal Logon Hours (ML) | ML Anomaly | Planned |
| Suspicious Base64 Encoded PowerShell | KQL | Planned |
| Large Data Transfer Outbound | Threshold | Planned |
| LOLBas Execution (regsvr32, mshta, rundll32) | EQL | In Progress |
