#!/bin/bash

# Stream Gaming Container Viewer via RTSP + H.264
# Usage: ./connect-stream.sh <container-ip>

if [ -z "$1" ]; then
    echo "Usage: $0 <container-ip> [port]"
    echo "Example: $0 192.168.1.100"
    exit 1
fi

CONTAINER_IP=$1
RTSP_PORT=${2:-8554}

echo "Connecting to Steam container at $CONTAINER_IP:$RTSP_PORT..."
echo ""
echo "Options:"
echo "  1. ffplay (simple, built-in)"
echo "  2. vlc (better codec support)"
echo "  3. ffmpeg to stdout (for processing)"
echo ""

# Check which player is available
if command -v ffplay &> /dev/null; then
    echo "Starting ffplay..."
    ffplay -rtsp_transport tcp "rtsp://$CONTAINER_IP:$RTSP_PORT/stream"
elif command -v vlc &> /dev/null; then
    echo "Starting VLC..."
    vlc "rtsp://$CONTAINER_IP:$RTSP_PORT/stream"
elif command -v ffmpeg &> /dev/null; then
    echo "Starting ffmpeg stream..."
    ffmpeg -rtsp_transport tcp -i "rtsp://$CONTAINER_IP:$RTSP_PORT/stream" -f sdl "SDL window"
else
    echo "Error: No suitable media player found!"
    echo "Please install ffmpeg, vlc, or ffplay"
    exit 1
fi
