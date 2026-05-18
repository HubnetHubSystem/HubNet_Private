#!/data/data/com.termux/files/usr/bin/bash

# Source (phone) and destination (Fire TV) URLs
SRC="http://192.168.1.153:8080"
DST="http://192.168.1.151:8080"

# Temporary local folder
TMP_DIR="$HOME/tmp_sync"
mkdir -p "$TMP_DIR"

# 1. Download all files from source (phone)
echo "Downloading from phone..."
wget --mirror --no-parent --directory-prefix="$TMP_DIR" "$SRC"

# 2. Upload each file to destination (Fire TV) – requires PUT support
# Find all files downloaded
find "$TMP_DIR" -type f | while read file; do
    # Get relative path
        rel_path="${file#$TMP_DIR/$SRC/}"
            echo "Uploading $rel_path to $DST/$rel_path"
                curl -T "$file" "$DST/$rel_path" 2>/dev/null
                done

                echo "Sync done."
