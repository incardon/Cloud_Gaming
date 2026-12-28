#!/bin/bash
set -e

echo "Starting Steam Gaming Container..."

# Start D-Bus daemon
mkdir -p /run/dbus
dbus-daemon --config-file=/etc/dbus-1/system.conf --print-address &
sleep 1

# Start PulseAudio in system mode
pulseaudio --daemonize --system &
sleep 1

# Start Xvfb (virtual framebuffer)
echo "Starting Xvfb on display $DISPLAY..."
Xvfb $DISPLAY -screen 0 1920x1080x24 +extension GLX +render -noreset &
sleep 2

# Wait for X to be ready
for i in {1..30}; do
    if xset -display $DISPLAY q &>/dev/null; then
        echo "X server ready"
        break
    fi
    echo "Waiting for X server... ($i/30)"
    sleep 1
done

# Start XFCE desktop
echo "Starting XFCE desktop..."
startxfce4 &
XFCE_PID=$!
sleep 3

# Start FFmpeg streaming server (H.264 via RTMP or HLS)
echo "Starting FFmpeg H.264 stream on port 8554..."
ffmpeg -f x11grab -framerate 30 -video_size 1920x1080 -i $DISPLAY \
    -f pulse -i default \
    -c:v libx264 -preset ultrafast -b:v 5000k \
    -c:a aac -b:a 128k \
    -f rtsp rtsp://0.0.0.0:8554/stream &
FFMPEG_PID=$!

# Optional: Also enable VNC for alternative access (port 5900)
echo "Starting VNC server on port 5900..."
vncserver -listen 0.0.0.0 $DISPLAY -geometry 1920x1080 -depth 24 2>/dev/null &
VNC_PID=$!

echo ""
echo "=========================================="
echo "Gaming Container Ready!"
echo "=========================================="
echo "RTSP Stream: rtsp://<your-ip>:8554/stream"
echo "VNC Access: <your-ip>:5900"
echo "DISPLAY: $DISPLAY"
echo ""
echo "To connect from your laptop:"
echo "  RTSP: ffplay rtsp://<container-ip>:8554/stream"
echo "  VNC:  vncviewer <container-ip>:5900"
echo "=========================================="
echo ""

# Keep container running
wait
