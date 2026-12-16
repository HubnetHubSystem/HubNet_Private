#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail

SANDBOX_DIR="$HOME/hubnet-sandbox"
BLOCKLIST="$SANDBOX_DIR/patterns/secrets_blocklist.txt"

read -rp "File to audit [$SANDBOX_DIR/scripts/01_net_firewall_lab.sh]: " TARGET
TARGET="${TARGET:-$SANDBOX_DIR/scripts/01_net_firewall_lab.sh}"

echo "--- Scanning for blocked patterns (-i case-insensitive, -f pattern file, -a text) ---"
if grep -ina -f "$BLOCKLIST" "$TARGET"; then
    echo "[!] WARNING: Sensitive match found above — sanitize with sed -i before GitHub push!"
else
    echo "[+] CLEAN: Zero leaked IPs or secrets found in $TARGET"
fi
