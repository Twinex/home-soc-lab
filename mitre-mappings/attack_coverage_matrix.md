# MITRE ATT&CK Coverage Matrix
## Home SOC Lab — Detection Coverage

> Last Updated: November 2024 | Framework Version: ATT&CK v14

---

## Coverage Summary

| Tactic | Techniques Covered | Detection Rules | Status |
|---|---|---|---|
| Initial Access | 1 | 0 (monitored via auth logs) | ⚠️ Partial |
| Execution | 2 | 1 | ✅ |
| Persistence | 1 | 1 | ✅ |
| Credential Access | 2 | 2 | ✅ |
| Lateral Movement | 2 | 1 (EQL sequence) | ✅ |
| Command & Control | 2 | 1 | ✅ |
| Defense Evasion | 1 | 0 | ❌ Gap |

---

## Technique Detail

### ✅ T1110.001 — Brute Force: Password Guessing
- **Rule:** SOC-LAB-001
- **Log Source:** Windows Security Log (Event ID 4625), Linux auth.log
- **Detection Logic:** ≥10 failed logons from same source IP within 60 seconds
- **Simulated With:** Hydra (SSH), Crowbar (RDP)
- **Incident Report:** IR-001

---

### ✅ T1003.001 — OS Credential Dumping: LSASS Memory
- **Rule:** Elastic prebuilt + custom Sysmon Event ID 10 alert
- **Log Source:** Sysmon Event ID 10 (Process Access targeting lsass.exe)
- **Detection Logic:** Any process accessing lsass.exe memory (OpenProcess with PROCESS_VM_READ)
- **Simulated With:** Mimikatz `sekurlsa::logonpasswords`
- **Incident Report:** IR-002

---

### ✅ T1550.002 — Use Alternate Auth Material: Pass-the-Hash
- **Rule:** SOC-LAB-002 (EQL sequence)
- **Log Source:** Windows Security Log (Event ID 4624 Type 3 NTLM)
- **Detection Logic:** NTLM network logon on non-DC host followed by process creation within 5 minutes
- **Simulated With:** Metasploit `psexec` module, Mimikatz pth
- **Incident Report:** IR-002

---

### ✅ T1021.002 — Remote Services: SMB/Windows Admin Shares
- **Rule:** SOC-LAB-002 (part of EQL chain)
- **Log Source:** Windows Security Log (Event ID 5140, 5145)
- **Detection Logic:** Network share access on ADMIN$ or C$ from unusual source
- **Simulated With:** PsExec via Metasploit
- **Incident Report:** IR-002

---

### ✅ T1053.005 — Scheduled Task/Job: Scheduled Task
- **Rule:** Custom EQL — Event ID 4698 + process creation
- **Log Source:** Windows Security Log (Event ID 4698), Sysmon Event ID 1
- **Detection Logic:** Scheduled task creation followed by execution of suspicious binary
- **Simulated With:** Atomic Red Team T1053.005
- **Incident Report:** N/A (standalone simulation)

---

### ✅ T1071.001 — Application Layer Protocol: Web Protocols
- **Rule:** SOC-LAB-003 (threshold)
- **Log Source:** Elastic Endpoint network events, Packetbeat
- **Detection Logic:** ≥20 outbound connections from suspicious process to same external IP within 10 minutes
- **Simulated With:** Metasploit Meterpreter (reverse_http, reverse_https)
- **Incident Report:** IR-003

---

### ✅ T1059.001 — Command and Scripting Interpreter: PowerShell
- **Rule:** Elastic prebuilt + Script Block Logging monitoring
- **Log Source:** PowerShell Event ID 4104 (Script Block Logging), Sysmon Event ID 1
- **Detection Logic:** Encoded command execution, suspicious download strings, bypass flags
- **Simulated With:** Atomic Red Team T1059.001
- **Incident Report:** IR-003 (partial)

---

### ⚠️ T1078 — Valid Accounts
- **Rule:** None specific — monitored via authentication logs
- **Gap:** No dedicated rule for abnormal logon hours or geolocation anomalies
- **Planned:** ML anomaly job for unusual logon times

---

### ❌ T1055 — Process Injection
- **Rule:** None currently
- **Gap:** Requires Sysmon + additional tuning
- **Planned:** CreateRemoteThread + VirtualAllocEx detection via Sysmon Events 8/10

---

## Detection Gaps & Roadmap

| Gap | Priority | Planned Approach |
|---|---|---|
| Process Injection (T1055) | High | Sysmon Events 8, 10 custom rule |
| Abnormal Logon Hours (T1078) | Medium | Elastic ML anomaly detection |
| DNS Tunnelling (T1071.004) | Medium | Zeek DNS log analysis |
| Living-off-the-Land (T1218) | High | LOLBas signature rules |
| Data Exfiltration (T1041) | Low | Large outbound transfer threshold |

---

## MITRE Navigator Export

To visualise coverage in the ATT&CK Navigator:
1. Go to [https://mitre-attack.github.io/attack-navigator/](https://mitre-attack.github.io/attack-navigator/)
2. Create new layer → Enterprise ATT&CK
3. Manually colour the techniques above, or use the JSON layer file at `mitre-mappings/navigator_layer.json` (to be added)
