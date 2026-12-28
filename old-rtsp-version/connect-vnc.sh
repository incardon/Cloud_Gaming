#!/bin/bash

# Connect to Steam Gaming Container via VNC
# Usage: ./connect-vnc.sh <container-ip> [port]

if [ -z "$1" ]; then
    echo "Usage: $0 <container-ip> [port]"
    echo "Example: $0 192.168.1.100 5900"
    exit 1
fi

CONTAINER_IP=$1
VNC_PORT=${2:-5900}

echo "Connecting to Steam container at $CONTAINER_IP:$VNC_PORT via VNC..."
echo ""
echo "Options:"
echo "  1. vncviewer (Linux/Unix)"
echo "  2. TigerVNC"
echo "  3. TightVNC"
echo ""

# Try different VNC viewers
if command -v vncviewer &> /dev/null; then
    echo "Starting vncviewer..."
    vncviewer "$CONTAINER_IP:$VNC_PORT"
elif command -v remote-viewer &> /dev/null; then
    echo "Starting remote-viewer (virt-viewer)..."
    remote-viewer "vnc://$CONTAINER_IP:$VNC_PORT"
elif command -v gnome-remote-desktop &> /dev/null; then
    echo "GNOME Remote Desktop available, but starting with TigerVNC viewer would be better"
    echo "Install vncviewer or TigerVNC viewer for better experience"
else
    echo "No VNC viewer found!"
    echo "Install one of:"
    echo "  - tigervnc-viewer (tigervnc package)"
    echo "  - vncviewer"
    echo "  - tightvncviewer"
    exit 1
fi
