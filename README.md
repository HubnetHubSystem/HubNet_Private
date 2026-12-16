# HubNet Sandbox — Linux Networking & Scripting Lab

A modular Linux networking and shell-scripting sandbox built in Termux (`ARM64`).

## Included Modules
- `.env.example`: Sanitized environment template using `${VARIABLES}` (real `.env` and `.pai` state files are excluded via `.gitignore`).
- `scripts/01_net_firewall_lab.sh`: Demonstrates `||` fallback checks, DHCP/interface inspection, `iptables` chain rules (`-I`, `-A`, `-i`, `-s`, `-j ACCEPT` / `-j DROP`), and `sed -i` state updates.
- `scripts/02_sanitize_and_grep.sh`: Pre-commit secrets scanner using `grep -ina -f` against a local pattern blocklist.

## Usage
1. Copy `.env.example` to `.env` and fill in your local network variables.
2. Run `bash scripts/01_net_firewall_lab.sh` to generate dry-run firewall rules.
3. Run `bash scripts/02_sanitize_and_grep.sh` to verify zero leaked IPs or secrets before publishing.
