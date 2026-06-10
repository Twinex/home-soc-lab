#!/bin/bash
# ============================================================
# ELK Stack 8.x Installation Script
# Home SOC Lab — Ubuntu 22.04
# Author: Taiwo Oloyede Olawale
# ============================================================

set -e

echo "[*] Updating system packages..."
sudo apt-get update -y && sudo apt-get upgrade -y

echo "[*] Installing dependencies..."
sudo apt-get install -y apt-transport-https curl wget gnupg

# --- Elasticsearch ---
echo "[*] Installing Elasticsearch..."
wget -qO - https://artifacts.elastic.co/GPG-KEY-elasticsearch | sudo gpg --dearmor -o /usr/share/keyrings/elasticsearch-keyring.gpg
echo "deb [signed-by=/usr/share/keyrings/elasticsearch-keyring.gpg] https://artifacts.elastic.co/packages/8.x/apt stable main" | sudo tee /etc/apt/sources.list.d/elastic-8.x.list
sudo apt-get update -y && sudo apt-get install -y elasticsearch

echo "[*] Starting Elasticsearch..."
sudo systemctl daemon-reload
sudo systemctl enable elasticsearch
sudo systemctl start elasticsearch

# --- Kibana ---
echo "[*] Installing Kibana..."
sudo apt-get install -y kibana

echo "[*] Starting Kibana..."
sudo systemctl enable kibana
sudo systemctl start kibana

# --- Logstash ---
echo "[*] Installing Logstash..."
sudo apt-get install -y logstash

sudo systemctl enable logstash
sudo systemctl start logstash

echo ""
echo "============================================================"
echo "[+] ELK Stack installation complete!"
echo "[+] Elasticsearch: https://localhost:9200"
echo "[+] Kibana:        http://localhost:5601"
echo ""
echo "[!] Retrieve the auto-generated Elasticsearch password:"
echo "    sudo /usr/share/elasticsearch/bin/elasticsearch-reset-password -u elastic"
echo "============================================================"
