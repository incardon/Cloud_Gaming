# Steam Gaming Docker Container

A Docker image that runs Steam with XFCE desktop environment on NVIDIA GPUs with remote H.264 video streaming and VNC access. Perfect for gaming on rented cloud GPU infrastructure.

## Features

- ✅ Full XFCE desktop environment
- ✅ Steam pre-installed and ready to use
- ✅ NVIDIA GPU acceleration (CUDA 12.4)
- ✅ H.264 video streaming via RTSP (port 8554)
- ✅ VNC remote access (port 5900)
- ✅ OpenGL & Vulkan support
- ✅ PulseAudio for game audio
- ✅ Persistent Steam data volume

## Prerequisites

### On the GPU Server
- Docker with NVIDIA Docker runtime installed
- Docker Compose
- NVIDIA GPU with drivers
- Network access to ports 5900 (VNC) and 8554 (RTSP)

### Install NVIDIA Docker Runtime
```bash
distribution=$(. /etc/os-release;echo $ID$VERSION_ID) && \
curl -s -L https://nvidia.github.io/nvidia-docker/gpgkey | sudo apt-key add - && \
curl -s -L https://nvidia.github.io/nvidia-docker/$distribution/nvidia-docker.list | \
  sudo tee /etc/apt/sources.list.d/nvidia-docker.list

sudo apt-get update
sudo apt-get install -y nvidia-docker2
sudo systemctl restart docker
```

## Quick Start

### 1. Build the Image
```bash
cd gaming_docker
docker-compose build
```

### 2. Start the Container
```bash
docker-compose up -d
```

### 3. Connect from Your Laptop

#### Option A: H.264 Streaming (Recommended for gaming)
```bash
./connect-stream.sh <server-ip>
```

This requires ffmpeg, ffplay, or VLC on your laptop:
```bash
# Ubuntu/Debian
sudo apt-get install ffmpeg

# macOS
brew install ffmpeg

# Then connect
ffplay -rtsp_transport tcp rtsp://<server-ip>:8554/stream
```

#### Option B: VNC Remote Desktop
```bash
./connect-vnc.sh <server-ip>
```

Requires a VNC viewer:
```bash
# Ubuntu/Debian
sudo apt-get install tigervnc-viewer

# macOS
brew install tigervnc-viewer

# Then connect
vncviewer <server-ip>:5900
```

## Configuration

### Environment Variables
Edit `docker-compose.yml` to customize:

```yaml
environment:
  - NVIDIA_VISIBLE_DEVICES=all    # GPU visibility
  - NVIDIA_DRIVER_CAPABILITIES=graphics,compute
  - DISPLAY=:99                   # X display number
```

### Display Resolution
Modify in `entrypoint.sh`:
```bash
Xvfb $DISPLAY -screen 0 1920x1080x24  # Change 1920x1080 to your resolution
```

### Video Bitrate
In `entrypoint.sh`, adjust FFmpeg settings:
```bash
-b:v 5000k  # Change bitrate (5000k = 5 Mbps, good for gaming)
```

Lower for high latency networks, higher for local networks.

### GPU Selection
To use specific GPU:
```yaml
devices:
  - /dev/nvidia0:/dev/nvidia0  # Use first GPU
  - /dev/nvidia1:/dev/nvidia1  # Use second GPU, etc.
```

## Usage

### Connecting to the Container

**From your laptop**, use one of the client scripts:

```bash
# Stream-based (lower latency, better for gaming)
./connect-stream.sh 192.168.1.100

# VNC-based (traditional remote desktop)
./connect-vnc.sh 192.168.1.100
```

### Inside the Container

Once connected via VNC or streaming:

1. Desktop is displayed with XFCE
2. Open terminal: right-click → Terminal
3. Launch Steam: 
   ```bash
   steam &
   ```
4. Login and download games
5. Play! GPU acceleration is automatic

### Checking Container Status

```bash
# View logs
docker-compose logs -f

# Check GPU usage inside container
docker-compose exec steam-gaming nvidia-smi

# Access container shell
docker-compose exec steam-gaming bash -l -u steam
```

## Performance Tuning

### For Lower Latency Networks
```bash
# In entrypoint.sh, reduce bitrate and framerate:
ffmpeg ... -framerate 30 -b:v 3000k ...  # Adjust as needed
```

### For Higher Latency Networks (>100ms)
```bash
# Use TCP instead of UDP:
ffplay -rtsp_transport tcp rtsp://...
```

### GPU Optimization
```bash
# Check GPU utilization
docker-compose exec steam-gaming nvidia-smi -l 1

# Monitor temperature
docker-compose exec steam-gaming nvidia-smi --query-gpu=temperature.gpu --format=csv,noheader,nounits -l 1
```

## Troubleshooting

### "No such device" error
Check if NVIDIA Docker runtime is installed:
```bash
docker run --rm --runtime=nvidia nvidia/cuda:12.4.1-runtime-ubuntu22.04 nvidia-smi
```

### Poor video quality
- Check bitrate in `entrypoint.sh`: increase `-b:v` value
- Reduce resolution if network is limiting
- Use TCP transport: `ffplay -rtsp_transport tcp ...`

### Audio not working
```bash
# Check PulseAudio status inside container
docker-compose exec steam-gaming pactl list

# Restart PulseAudio
docker-compose exec steam-gaming pkill -9 pulseaudio
docker-compose restart
```

### High latency or stuttering
- Reduce video bitrate
- Lower framerate to 24fps: `-framerate 24`
- Use TCP transport for RTSP
- Check network: `ping <server-ip>`

### GPU not detected
```bash
docker-compose exec steam-gaming nvidia-smi
```

If this fails, verify host NVIDIA drivers:
```bash
nvidia-smi  # On the host server
```

## Network Setup

### Local Network (Low Latency)
No special configuration needed. Just use the container IP.

### Internet/Remote Access

#### Option 1: SSH Tunnel (Secure)
```bash
# Forward ports over SSH
ssh -L 5900:localhost:5900 -L 8554:localhost:8554 user@server.com

# Then connect locally
ffplay -rtsp_transport tcp rtsp://localhost:8554/stream
```

#### Option 2: VPN
Connect to your company VPN or use WireGuard for secure access.

#### Option 3: Tailscale
Install Tailscale for instant, secure mesh networking:
```bash
# On server
curl -fsSL https://tailscale.com/install.sh | sh

# On laptop
# Install from tailscale.com and connect to same account
```

## Persistence

Steam data and game saves are stored in a Docker volume:
```bash
# Inspect volume
docker volume inspect gaming_docker_steam-data

# Backup
docker run --rm -v gaming_docker_steam-data:/data -v $(pwd):/backup \
  alpine tar czf /backup/steam-backup.tar.gz -C /data .

# Restore
docker run --rm -v gaming_docker_steam-data:/data -v $(pwd):/backup \
  alpine tar xzf /backup/steam-backup.tar.gz -C /data
```

## Stopping the Container

```bash
docker-compose down

# To preserve data
docker-compose down -v  # Also removes volumes
```

## Cleaning Up

```bash
# Stop and remove
docker-compose down -v

# Remove image
docker rmi steam-gaming:latest

# Remove volume
docker volume rm gaming_docker_steam-data
```

## Advanced: Custom Resolution and Framerate

Edit `entrypoint.sh`:
```bash
# 4K @ 60fps (high bandwidth needed)
Xvfb $DISPLAY -screen 0 3840x2160x24 ...
ffmpeg ... -framerate 60 -b:v 10000k ...

# 1440p @ 60fps
Xvfb $DISPLAY -screen 0 2560x1440x24 ...
ffmpeg ... -framerate 60 -b:v 8000k ...

# 1080p @ 30fps (balanced)
Xvfb $DISPLAY -screen 0 1920x1080x24 ...
ffmpeg ... -framerate 30 -b:v 5000k ...
```

## Monitoring

Inside container:
```bash
# Real-time GPU stats
watch -n 1 nvidia-smi

# Full GPU metrics
nvidia-smi dmon

# Temperature
nvidia-smi --query-gpu=temperature.gpu --format=csv -l 1
```

## References

- [NVIDIA Docker Runtime](https://github.com/NVIDIA/nvidia-docker)
- [FFmpeg Documentation](https://ffmpeg.org/documentation.html)
- [Steam on Linux](https://github.com/ValveSoftware/steam-for-linux)
- [XFCE Desktop](https://www.xfce.org/)

## License

This project is provided as-is for educational and personal use.
