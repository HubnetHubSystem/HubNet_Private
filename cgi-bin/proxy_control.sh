#!/bin/bash
echo "Content-type: text/plain"
echo ""
action=$(echo "$QUERY_STRING" | sed -n 's/.*action=\([^&]*\).*/\1/p')
case "$action" in
    start)
        cd /data/data/com.termux/files/home/public
        pkill -f "proxy.py" 2>/dev/null
        nohup python proxy.py 8086 > /dev/null 2>&1 &
        echo "Started"
        ;;
    stop)
        pkill -f "proxy.py"
        echo "Stopped"
        ;;
    status)
        if pgrep -f "proxy.py" > /dev/null; then
            echo "Running"
        else
            echo "Stopped"
        fi
        ;;
    *)
        echo "unknown action"
        ;;
esac
