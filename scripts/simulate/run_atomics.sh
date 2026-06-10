#!/bin/bash
# ============================================================
# Atomic Red Team — Attack Simulation Runner
# Home SOC Lab
# Run on: Windows victim via PowerShell (or WSL)
# Author: Taiwo Oloyede Olawale
# ============================================================
# NOTE: Run the PowerShell commands below on the Windows victim VM.
# This script documents the simulation commands used.
# ============================================================

echo "============================================================"
echo "  Atomic Red Team Simulation Runner"
echo "  Ensure Invoke-AtomicRedTeam is installed on target."
echo "  https://github.com/redcanaryco/invoke-atomicredteam"
echo "============================================================"
echo ""
echo "Run the following in an elevated PowerShell session on the victim:"
echo ""

cat <<'POWERSHELL'
# --- Install Invoke-AtomicRedTeam (run once) ---
Install-Module -Name invoke-atomicredteam,powershell-yaml -Scope CurrentUser -Force
IEX (IWR 'https://raw.githubusercontent.com/redcanaryco/invoke-atomicredteam/master/install-atomicredteam.ps1' -UseBasicParsing);
Install-AtomicRedTeam -getAtomics

# --- T1110.001 — Brute Force: Password Guessing ---
Invoke-AtomicTest T1110.001 -ShowDetails
Invoke-AtomicTest T1110.001

# --- T1059.001 — PowerShell Execution ---
Invoke-AtomicTest T1059.001 -ShowDetails
Invoke-AtomicTest T1059.001

# --- T1053.005 — Scheduled Task Persistence ---
Invoke-AtomicTest T1053.005 -ShowDetails
Invoke-AtomicTest T1053.005

# --- T1003.001 — LSASS Memory Dump ---
Invoke-AtomicTest T1003.001 -ShowDetails
Invoke-AtomicTest T1003.001

# --- T1071.001 — Application Layer Protocol (C2) ---
Invoke-AtomicTest T1071.001 -ShowDetails
Invoke-AtomicTest T1071.001

# --- Cleanup after simulation ---
# Invoke-AtomicTest T1053.005 -Cleanup
# Invoke-AtomicTest T1003.001 -Cleanup
POWERSHELL

echo ""
echo "[*] After running simulations, check Kibana → Security → Alerts"
echo "[*] Timeline query: event.action: * AND agent.hostname: <victim-hostname>"
