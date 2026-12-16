#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail

SANDBOX_DIR="$HOME/hubnet-sandbox"
ENV_FILE="$SANDBOX_DIR/.env"
PAI_FILE="$SANDBOX_DIR/HubNetSystem.pai"

# Load variables or fail-closed with ||
[ -f "$ENV_FILE" ] && source "$ENV_FILE" || { echo "[!] Missing .env"; exit 1; }

# Pre-fillable practice inputs (press Enter to keep defaults)
read -rp "Target LAN interface [${LAN_IF}]: " INPUT_LAN
LAN_IF="${INPUT_LAN:-$LAN_IF}"

read -rp "Target WLAN interface [${WLAN_IF}]: " INPUT_WLAN
WLAN_IF="${INPUT_WLAN:-$WLAN_IF}"

read -rp "Source subnet to allow [${LAN_SUBNET}]: " INPUT_SUB
LAN_SUBNET="${INPUT_SUB:-$LAN_SUBNET}"

echo "--- 1. Interface & DHCP Auto-Assign Check (|| fallback) ---"
ip -brief addr show "$LAN_IF" 2>/dev/null || echo "[FALLBACK] $LAN_IF down -> checking $WLAN_IF"
ip -brief addr show "$WLAN_IF" 2>/dev/null || echo "[FALLBACK] $WLAN_IF not active"

echo "--- 2. Dry-Run iptables Chain & Jump Targets (-I, -A, -i, -s, -j) ---"
cat << RULES
# Create custom guard chain
iptables -N HUBNET_GUARD || iptables -F HUBNET_GUARD

# -I (Insert at #1): Immediately allow loopback traffic
iptables -I INPUT 1 -i lo -j ACCEPT

# -A (Append): Allow trusted LAN & WLAN subnets (-i interface, -s source, -j jump)
iptables -A HUBNET_GUARD -i ${LAN_IF} -s ${LAN_SUBNET} -j ACCEPT
iptables -A HUBNET_GUARD -i ${WLAN_IF} -s ${LAN_SUBNET} -j ACCEPT

# -A (Append): Drop unsolicited traffic outside trusted subnet (-j DROP)
iptables -A HUBNET_GUARD -i ${LAN_IF} ! -s ${PRIVATE_RANGE} -j DROP
iptables -A HUBNET_GUARD -i ${WLAN_IF} ! -s ${PRIVATE_RANGE} -j DROP
RULES

# Update sandbox HubNetSystem.pai state in-place using sed -i
sed -i 's/^STATE=.*/STATE=FIREWALL_LAB_VERIFIED/' "$PAI_FILE"
sed -i 's/^DHCP_STATUS=.*/DHCP_STATUS=CHECKED/' "$PAI_FILE"
echo "[+] Updated $PAI_FILE:"
cat "$PAI_FILE"
