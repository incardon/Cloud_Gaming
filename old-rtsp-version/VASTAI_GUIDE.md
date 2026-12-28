# vast.ai Deployment Guide

Quick setup guide for deploying the Steam gaming container on vast.ai GPU instances.

## 📋 Prerequisites

- **Local machine**: Linux/Mac with SSH, FFmpeg (or VLC)
- **vast.ai account**: Active account with credits
- **Git** (optional): If cloning the repository

## 🚀 Quick Start (3 Steps)

### Step 1: Rent a GPU on vast.ai

1. Go to [vast.ai](https://vast.ai)
2. Click **"Rent"** button
3. Filter by **GTX 1080** (or your preferred GPU)
4. Sort by price (ascending)
5. Look for instances with:
   - Ubuntu 20.04 or 22.04
   - NVIDIA drivers already installed
   - Good uptime %
6. Click **"Rent"** on your chosen instance
7. Copy your **SSH URL** (looks like `ssh root@1.2.3.4 -p 22`)

### Step 2: Deploy to Your Instance

```bash
# From your local machine, in the gaming_docker directory
chmod +x deploy-vastai.sh

./deploy-vastai.sh 1.2.3.4 22
```

Replace `1.2.3.4` and `22` with your instance IP and SSH port from vast.ai.

> **Note**: The script will upload files and run setup. This takes 2-5 minutes.

### Step 3: Connect and Play!

Once deployment is complete, the script outputs connection details. Use either:

**Option A: H.264 Streaming (Best for gaming)**
```bash
./connect-stream.sh 1.2.3.4
```

**Option B: VNC Remote Desktop**
```bash
./connect-vnc.sh 1.2.3.4
```

## 📊 Getting vast.ai Connection Details

In your vast.ai dashboard:

1. **Instance IP**: Found in the "Connection" or "SSH URL" section
2. **SSH Port**: The number after `-p` in the SSH URL
   - Example: `ssh root@1.2.3.4 -p 22` → IP is `1.2.3.4`, port is `22`

## 🔐 Secure Remote Access (SSH Tunneling)

For safer remote access over untrusted networks:

```bash
# Terminal 1: Create SSH tunnel
ssh -L 8554:localhost:8554 root@1.2.3.4 -p 22

# Terminal 2: Stream locally
ffplay -rtsp_transport tcp rtsp://localhost:8554/stream
```

This encrypts all traffic between your laptop and the vast.ai instance.

## 📱 Connecting from Different Devices

### From macOS
```bash
# Install FFmpeg if needed
brew install ffmpeg

# Connect
ffplay -rtsp_transport tcp rtsp://<instance-ip>:8554/stream
```

### From Windows
1. Install **VLC** or **FFmpeg**
2. Use `connect-stream.sh` or manually:
   ```
   ffplay -rtsp_transport tcp rtsp://<instance-ip>:8554/stream
   ```

### From iPad/iPhone
Use an RTSP player app from the App Store and connect to:
```
rtsp://<instance-ip>:8554/stream
```

## 🎮 Once Connected

Inside the Steam container desktop:

1. Right-click on desktop → **Terminal**
2. Type: `steam &`
3. Login with your Steam account
4. Download and play games!

GPU acceleration is automatic—just play normally.

## 🛠️ Managing Your Deployment

### View Container Logs
```bash
ssh -p 22 root@1.2.3.4 docker-compose -f /root/gaming_docker/docker-compose.yml logs -f
```

### Check GPU Usage
```bash
ssh -p 22 root@1.2.3.4 docker exec steam-gaming nvidia-smi
```

### Stop Container (preserve data)
```bash
ssh -p 22 root@1.2.3.4 docker-compose -f /root/gaming_docker/docker-compose.yml stop
```

### Restart Container
```bash
ssh -p 22 root@1.2.3.4 docker-compose -f /root/gaming_docker/docker-compose.yml up -d
```

### Full Cleanup (removes everything)
```bash
ssh -p 22 root@1.2.3.4 bash << 'EOF'
cd /root/gaming_docker
docker-compose down -v
rm -rf /root/gaming_docker
EOF
```

## ⚙️ Performance Tuning

### Adjusting Video Quality

If streaming is choppy or laggy, SSH into the instance and edit:

```bash
ssh -p 22 root@1.2.3.4 nano /root/gaming_docker/entrypoint.sh
```

Change FFmpeg bitrate (look for `-b:v`):
- Lower latency: `-b:v 3000k` (lower quality)
- Balanced: `-b:v 5000k` (default)
- High quality: `-b:v 8000k` (needs good network)

Then restart:
```bash
ssh -p 22 root@1.2.3.4 docker-compose -f /root/gaming_docker/docker-compose.yml restart
```

### For High Network Latency

Add to your FFmpeg command:
```bash
-rtsp_transport tcp  # Uses TCP instead of UDP (more reliable over internet)
```

## 💰 Cost Optimization

**Reduce costs by:**
- Renting off-peak hours
- Choosing cheaper GPU models (GTX 1070, RTX 2070 Super)
- Stopping container when not in use: `docker-compose stop`
- Using smaller resolution: edit `Xvfb` in `entrypoint.sh`

**Typical vast.ai costs:**
- GTX 1080: $0.15-0.30/hour
- RTX 2080 Super: $0.20-0.40/hour
- RTX 3090: $0.50-1.00/hour

## ⚠️ Troubleshooting

### "Connection refused"
- Check instance IP and port
- Verify instance is running in vast.ai dashboard
- Wait 1-2 minutes after renting (instance may be starting)

### "No such device" / GPU not found
```bash
ssh -p 22 root@1.2.3.4 docker exec steam-gaming nvidia-smi
```
If this fails, the GPU drivers may need installation (rare on vast.ai).

### Audio not working
```bash
ssh -p 22 root@1.2.3.4 docker exec steam-gaming pactl list
```

Restart audio:
```bash
ssh -p 22 root@1.2.3.4 docker-compose -f /root/gaming_docker/docker-compose.yml restart
```

### Poor video quality / Lag
1. Check network: `ping <instance-ip>` (should be <100ms)
2. Reduce bitrate as shown above
3. Try VNC instead: `./connect-vnc.sh <instance-ip>`
4. Use SSH tunnel for more stable connection

### Container won't start
Check logs:
```bash
ssh -p 22 root@1.2.3.4 docker-compose -f /root/gaming_docker/docker-compose.yml logs
```

## 📚 More Resources

- [vast.ai Documentation](https://vast.ai/faq)
- [NVIDIA Docker Docs](https://github.com/NVIDIA/nvidia-docker)
- [FFmpeg Documentation](https://ffmpeg.org/documentation.html)
- Main README: See `README.md` in this directory

---

**Having issues?** Check the main `README.md` for detailed troubleshooting and advanced configuration.
