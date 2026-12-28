#!/bin/bash
# Open the SSH tunnel to the gaming desktop. Keep it running while you play.
# Usage: ./connect.sh <ip> <ssh-port> [local-port]
set -euo pipefail
[ $# -ge 2 ] || { echo "Usage: $0 <ip> <ssh-port> [local-port]"; exit 1; }
LOCAL="${3:-8080}"
echo "Open http://localhost:$LOCAL in Chrome or another Chromium browser. Ctrl+C disconnects."
exec ssh -N -o ExitOnForwardFailure=yes -o ServerAliveInterval=15 \
    -L "$LOCAL:localhost:8080" -p "$2" "root@$1"
