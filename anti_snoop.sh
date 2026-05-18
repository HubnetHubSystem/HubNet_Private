#!/data/data/com.termux/files/home/storage/shared/hubnet/Fire-TV-Scripts.pai
GATEWAY_IP="192.168.1.1"
GATEWAY_MAC="02:00:00:00:00:00"  # Replace with actual gateway MAC (see below)
LOG_FILE="$HOME/arp_warnings.log"

# Get actual gateway MAC if not known
if [ "$GATEWAY_MAC" = "00:00:00:00:00:00" ]; then
    GATEWAY_MAC=$(arp -n | grep "$GATEWAY_IP" | awk '{print $3}')
fi

while true; do
    CURRENT_MAC=$(arp -n | grep "$GATEWAY_IP" | awk '{print $3}')
    if [ -n "$CURRENT_MAC" ] && [ "$CURRENT_MAC" != "$GATEWAY_MAC" ]; then
        echo "$(date): ARP spoofing detected! Gateway MAC changed to $CURRENT_MAC" >> "$LOG_FILE"
        # Optionally send notification: termux-notification --title "ARP Attack" --content "Gateway MAC changed"
    fi
    sleep 10
done
