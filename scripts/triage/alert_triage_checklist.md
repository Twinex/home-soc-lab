# 🔍 Alert Triage Checklist

Use this checklist for every alert received in Kibana SIEM.

---

## Step 1 — Initial Review

- [ ] What is the alert name and severity?
- [ ] What rule triggered this alert?
- [ ] What is the timestamp and affected host/user?
- [ ] Is this a known/recurring alert or a first-time trigger?

---

## Step 2 — Log Investigation (Kibana Timeline)

- [ ] Open the alert in Kibana → Security → Alerts
- [ ] Click "Investigate in Timeline"
- [ ] Expand the event window: ±15 minutes around alert time
- [ ] Identify process tree: `process.parent.name`, `process.name`, `process.command_line`
- [ ] Check for related network events: `event.category: network`
- [ ] Check logon events: `event.code: 4624` / `4625` / `4648`
- [ ] Review user activity before and after the alert

---

## Step 3 — Classification

| Classification | Criteria |
|---|---|
| **True Positive (TP)** | Malicious activity confirmed by investigation |
| **Benign Positive (BP)** | Alert fired correctly but activity is authorized |
| **False Positive (FP)** | Alert fired incorrectly — tune rule |

- [ ] Assign classification: TP / BP / FP
- [ ] Document reasoning in alert notes

---

## Step 4 — Escalation Matrix

| Severity | Action |
|---|---|
| Critical | Immediate escalation to L2/L3 + initiate IR |
| High | Escalate to L2 within 30 minutes |
| Medium | Investigate and escalate if TP confirmed |
| Low | Log, monitor, update weekly |

- [ ] Escalate if required
- [ ] Assign ticket in case management system

---

## Step 5 — Containment (if TP)

- [ ] Isolate affected endpoint (Elastic Agent → Isolate Host)
- [ ] Reset compromised credentials
- [ ] Block malicious IPs/domains in firewall
- [ ] Preserve logs and forensic artifacts (memory dump if needed)

---

## Step 6 — Documentation

- [ ] Complete Incident Response Report (use IR report template)
- [ ] Map findings to MITRE ATT&CK techniques
- [ ] Update detection rules if FP — document threshold changes
- [ ] Add IOCs to threat intel watchlist

---

## Quick KQL Queries

```kql
# Brute force — failed logons
event.code: "4625" AND winlog.event_data.TargetUserName: *

# Lateral movement — NTLM logon type 3
event.code: "4624" AND winlog.logon.type: "Network" AND winlog.event_data.AuthenticationPackageName: "NTLM"

# Scheduled task creation
event.code: "4698"

# Process injection indicators
process.name: ("rundll32.exe" OR "regsvr32.exe" OR "mshta.exe") AND event.type: "start"

# Outbound connections by suspicious process
event.category: "network" AND event.type: "connection" AND process.name: ("powershell.exe" OR "cmd.exe" OR "wscript.exe")

# LSASS access
event.action: "open-process" AND process.pe.original_file_name: "lsass.exe"
```
