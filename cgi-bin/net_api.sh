#!/bin/bash
echo "Content-type: application/json"
echo ""
ping -c 1 192.168.1.1 | awk -F'[=/ ]' '/time=/ {print "{\"ip\":\"192.168.1.1\",\"time\":\""$8"\"}"}'
