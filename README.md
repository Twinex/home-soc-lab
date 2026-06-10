# 🛡️ Home SOC Lab — Elastic SIEM (ELK Stack)

> A fully functional home Security Operations Center built to simulate real-world SOC analyst workflows, from log ingestion through detection engineering, alert triage, incident response, and MITRE ATT&CK mapping.

---

## 📌 Project Overview

This lab replicates a production SOC environment at home using the **ELK Stack (Elasticsearch, Logstash, Kibana)** with **Elastic Security (SIEM)**. Attacker activity was simulated using **Metasploit** and **Atomic Red Team**, enabling end-to-end validation of detections from initial access through post-exploitation.

| Component | Tool/Technology |
|---|---|
| SIEM Platform | Elastic Security (ELK Stack 8.x) |
| Log Ingestion | Elastic Agent / Filebeat / Winlogbeat |
| Attack Simulation | Metasploit Framework, Atomic Red Team |
| Threat Framework | MITRE ATT&CK v14 |
| IR Documentation | Custom templates (PDF/Markdown) |
| Network Traffic | Wireshark / Zeek (Bro) |

---

## 🏗️ Lab Architecture

```
┌──────────────────────────────────────────────────────────┐
│                      HOME SOC LAB                        │
│                                                          │
│  ┌──────────────┐    ┌──────────────┐    ┌───────────┐  │
│  │  Windows 10  │    │  Kali Linux  │    │  Ubuntu   │  │
│  │  (Victim)    │    │  (Attacker)  │    │  (SIEM)   │  │
│  │  Elastic Agt │    │  Metasploit  │    │  ELK 8.x  │  │
│  │  Winlogbeat  │    │  Atomic RT   │    │  Kibana   │  │
│  └──────┬───────┘    └──────┬───────┘    └─────┬─────┘  │
│         │                   │                  │         │
│         └───────────────────┴──────────────────┘         │
│                    Internal Network                       │
└──────────────────────────────────────────────────────────┘
```

---

## 📁 Repository Structure

```
home-soc-lab/
├── README.md                        # This file
├── configs/
│   ├── elasticsearch/
│   │   └── elasticsearch.yml        # ES node config
│   ├── kibana/
│   │   └── kibana.yml               # Kibana config
│   └── logstash/
│       └── logstash.conf            # Pipeline config
├── rules/
│   ├── brute-force/
│   │   └── ssh_rdp_brute_force.ndjson
│   ├── lateral-movement/
│   │   └── pass_the_hash_detection.ndjson
│   └── c2-beaconing/
│       └── c2_periodic_beaconing.ndjson
├── scripts/
│   ├── setup/
│   │   └── elk_install.sh           # ELK stack setup script
│   ├── simulate/
│   │   └── run_atomics.sh           # Atomic Red Team runner
│   └── triage/
│       └── alert_triage_checklist.md
├── docs/
│   ├── detection-rules/
│   │   └── rules_reference.md       # All custom rules documented
│   ├── attack-simulations/
│   │   └── simulation_log.md        # Attack run log
│   └── incident-reports/
│       ├── IR-001_brute_force.md
│       ├── IR-002_lateral_movement.md
│       └── IR-003_c2_beaconing.md
├── mitre-mappings/
│   └── attack_coverage_matrix.md    # Techniques detected
└── screenshots/                     # Kibana dashboard screenshots
```

---

## 🎯 Detection Use Cases

### 1. Brute Force Attacks
- SSH brute force via Hydra/Medusa
- RDP credential stuffing
- Windows Event ID 4625 (failed logon) correlation
- **Detection:** ≥10 failed logins within 60 seconds from same source IP

### 2. Lateral Movement
- Pass-the-Hash (PtH) with Mimikatz
- PsExec remote execution
- Windows Event ID 4648 / 4672 / 7045 correlation
- **Detection:** Logon type 3 with NTLM on non-DC host

### 3. C2 Beaconing
- Meterpreter sessions (HTTP/HTTPS)
- Periodic outbound connection patterns
- JA3 fingerprinting via Zeek
- **Detection:** Consistent outbound connections to same IP at fixed intervals

---

## 🔬 Attack Simulations

| Simulation | Tool | MITRE Technique | Detection Status |
|---|---|---|---|
| SSH Brute Force | Hydra | T1110.001 | ✅ Detected |
| RDP Brute Force | Crowbar | T1110.001 | ✅ Detected |
| Pass-the-Hash | Mimikatz | T1550.002 | ✅ Detected |
| PsExec Lateral Move | Metasploit | T1021.002 | ✅ Detected |
| Meterpreter C2 | Metasploit | T1071.001 | ✅ Detected |
| Scheduled Task Persist | Atomic Red Team | T1053.005 | ✅ Detected |
| LSASS Dump | Mimikatz | T1003.001 | ✅ Detected |
| PowerShell Download | Atomic Red Team | T1059.001 | ⚠️ Partial |

---

## 📋 SOC Workflow Practiced

```
1. ALERT TRIAGE
   └─ Evaluate severity, context, and false-positive likelihood

2. LOG INVESTIGATION
   └─ Query Kibana Discover/Timeline for supporting events

3. INCIDENT CLASSIFICATION
   └─ True Positive / False Positive / Benign Positive

4. ESCALATION
   └─ Severity matrix → L1/L2/L3 escalation path

5. CONTAINMENT & REMEDIATION
   └─ Isolate host, reset credentials, block IOCs

6. POST-INCIDENT DOCUMENTATION
   └─ IR report with ATT&CK mapping and lessons learned
```

---

## 🗺️ MITRE ATT&CK Coverage

| Tactic | Technique | ID | Covered |
|---|---|---|---|
| Initial Access | Valid Accounts | T1078 | ✅ |
| Credential Access | Brute Force | T1110 | ✅ |
| Credential Access | OS Credential Dumping (LSASS) | T1003.001 | ✅ |
| Lateral Movement | Remote Services: SMB/Windows Admin Shares | T1021.002 | ✅ |
| Lateral Movement | Use Alternate Authentication Material (PtH) | T1550.002 | ✅ |
| Persistence | Scheduled Task/Job | T1053.005 | ✅ |
| Command & Control | Application Layer Protocol | T1071.001 | ✅ |
| Execution | PowerShell | T1059.001 | ⚠️ |

Full MITRE Navigator layer export: [`mitre-mappings/attack_coverage_matrix.md`](mitre-mappings/attack_coverage_matrix.md)

---

## 📄 Incident Reports

Three sample incident response reports are included in [`docs/incident-reports/`](docs/incident-reports/):

- **[IR-001](docs/incident-reports/IR-001_brute_force.md)** — SSH/RDP Brute Force Campaign
- **[IR-002](docs/incident-reports/IR-002_lateral_movement.md)** — Pass-the-Hash Lateral Movement
- **[IR-003](docs/incident-reports/IR-003_c2_beaconing.md)** — Meterpreter C2 Beaconing

Each report follows the structure:
> Executive Summary → Timeline → IOCs → MITRE Mapping → Containment → Recommendations

---

## ⚙️ Setup Guide

### Prerequisites
- 3 VMs (Ubuntu 22.04 SIEM, Windows 10 Victim, Kali Linux Attacker)
- Minimum 16GB RAM total across VMs
- VirtualBox or VMware

### Quick Start
```bash
# 1. Clone this repo
git clone https://github.com/taiwo-oloyede/home-soc-lab.git
cd home-soc-lab

# 2. Run ELK setup on Ubuntu SIEM VM
chmod +x scripts/setup/elk_install.sh
sudo ./scripts/setup/elk_install.sh

# 3. Deploy Elastic Agent on Windows victim
#    (Follow docs/setup/elastic_agent_windows.md)

# 4. Import detection rules into Kibana
#    Stack Management → Rules → Import rules/*.ndjson

# 5. Run attack simulations
chmod +x scripts/simulate/run_atomics.sh
./scripts/simulate/run_atomics.sh
```

Full setup guide: [`docs/setup/`](docs/setup/)

---

## 🛠️ Tools & Technologies

| Category | Tools |
|---|---|
| SIEM | Elasticsearch, Kibana, Logstash (ELK 8.x) |
| Log Shippers | Elastic Agent, Filebeat, Winlogbeat |
| Attack Simulation | Metasploit Framework, Atomic Red Team |
| Credential Attacks | Mimikatz, Hydra, Crowbar |
| Network Analysis | Wireshark, Zeek/Bro |
| Threat Intel | MITRE ATT&CK Navigator |
| Scripting | Bash, PowerShell |

---

## 📈 Key Outcomes

- **8 attack scenarios** simulated and validated against detection rules
- **Custom detection rules** built using EQL (Event Query Language) and KQL
- **3 full incident response reports** produced with ATT&CK mapping
- Alert noise reduced by **~40%** through threshold tuning after initial simulation runs
- Practised L1/L2 SOC analyst workflows end-to-end

---

## 📚 References

- [MITRE ATT&CK Framework](https://attack.mitre.org/)
- [Elastic Security Documentation](https://www.elastic.co/guide/en/security/current/index.html)
- [Atomic Red Team by Red Canary](https://github.com/redcanaryco/atomic-red-team)
- [ELK Stack Installation Guide](https://www.elastic.co/guide/en/elastic-stack/current/installing-elastic-stack.html)

---

## 👤 Author

**Taiwo Oloyede Olawale**
Cybersecurity Instructor & SOC Analyst | Lagos, Nigeria
CompTIA Security+ | eJPT | Fortinet NSE 1–3 | ISO/IEC 27001 | SOCRadar CTI

[![LinkedIn](https://img.shields.io/badge/LinkedIn-Connect-blue)](https://linkedin.com)
[![GitHub](https://img.shields.io/badge/GitHub-Follow-black)](https://github.com/taiwo-oloyede)

---

> ⚠️ **Disclaimer:** All attack simulations were performed in an isolated lab environment. This project is for educational and professional development purposes only.
