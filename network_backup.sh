#!/data/data/com.termux/files/usr/bin/bash
# Network backup script for SD card via j5create hub

SOURCE="$HOME/storage/external-1"   # path to SD card
DEST_USER="your_username"           # change to your username on target PC
DEST_IP="192.168.1.100"             # change to target PC IP
DEST_PATH="/home/your_username/backups/"

if [ -d "$SOURCE" ]; then
    echo "Starting backup over wired network..."
    rsync -av --progress "$SOURCE/" "$DEST_USER@$DEST_IP:$DEST_PATH"
    echo "Backup complete."
else
    echo "SD card not found at $SOURCE"
    exit 1
fi
