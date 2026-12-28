#!/bin/bash

# Remote setup script for vast.ai instance
# This runs on the vast.ai server and configures everything

set -e

echo "Starting vast.ai Steam Gaming setup..."
echo "Instance IP: $(hostname -I | awk '{print $1}')"
echo ""

# Update system
echo "[1/7] Updating system packages..."
apt-get update -qq
apt-get upgrade -y -qq

# Install Docker if needed
echo "[2/7] Checking Docker installation..."
if ! command -v docker &> /dev/null; then
    echo "Installing Docker..."
    apt-get install -y -qq curl
    curl -fsSL https://get.docker.com -o /tmp/get-docker.sh
    bash /tmp/get-docker.sh
    rm /tmp/get-docker.sh
else
    echo "Docker already installed: $(docker --version)"
fi

# Install Docker Compose if needed
echo "[3/7] Checking Docker Compose..."
if ! command -v docker-compose &> /dev/null; then
    echo "Installing Docker Compose..."
    apt-get install -y -qq docker-compose
else
    echo "Docker Compose already installed: $(docker-compose --version)"
fi

# Check NVIDIA Docker runtime
echo "[4/7] Checking NVIDIA Docker runtime..."
if ! docker run --rm --runtime=nvidia nvidia/cuda:12.4.1-runtime-ubuntu22.04 nvidia-smi &>/dev/null 2>&1; then
    echo "Installing NVIDIA Docker runtime..."

    distribution=$(. /etc/os-release;echo $ID$VERSION_ID)
    curl -s -L https://nvidia.github.io/nvidia-docker/gpgkey | apt-key add -
    curl -s -L https://nvidia.github.io/nvidia-docker/$distribution/nvidia-docker.list | \
      tee /etc/apt/sources.list.d/nvidia-docker.list

    apt-get update -qq
    apt-get install -y -qq nvidia-docker2
    systemctl restart docker

    # Verify
    echo "Verifying NVIDIA Docker runtime..."
    docker run --rm --runtime=nvidia nvidia/cuda:12.4.1-runtime-ubuntu22.04 nvidia-smi > /dev/null
else
    echo "NVIDIA Docker runtime already installed"
fi

# Clone or download repo
echo "[5/7] Setting up gaming Docker repository..."
if [ -d "/root/gaming_docker" ]; then
    echo "Repository already exists, pulling latest..."
    cd /root/gaming_docker
    git pull 2>/dev/null || echo "Not a git repo, skipping pull"
else
    echo "Cloning repository..."
    if [ -n "$REPO_URL" ] && [ "$REPO_URL" != "https://github.com/user/gaming-docker.git" ]; then
        git clone "$REPO_URL" /root/gaming_docker
    else
        # Fallback: create minimal setup
        mkdir -p /root/gaming_docker
        echo "⚠ No repo URL provided, using files from current directory"
        # Files should be uploaded via SCP or git clone
    fi
fi

cd /root/gaming_docker

# Make scripts executable
echo "[6/7] Setting up scripts..."
chmod +x *.sh 2>/dev/null || true

# Start the container
echo "[7/7] Starting Steam gaming container..."
docker-compose down -v 2>/dev/null || true
docker-compose build --quiet
docker-compose up -d

# Wait for container to stabilize
echo ""
echo "Waiting for container to fully initialize..."
sleep 5

# Verify container is running
if docker ps | grep -q steam-gaming; then
    echo "✓ Container is running successfully!"
else
    echo "⚠ Container may not be running. Check logs:"
    docker-compose logs
    exit 1
fi

# Display info
echo ""
echo "=============================================="
echo "✓ Setup Complete!"
echo "=============================================="
echo ""
echo "Container Status:"
docker-compose ps

echo ""
echo "GPU Information:"
docker exec steam-gaming nvidia-smi --query-gpu=name,driver_version,memory.total --format=csv,noheader

echo ""
echo "Streaming Information:"
echo "  RTSP Stream: rtsp://$(hostname -I | awk '{print $1}'):8554/stream"
echo "  VNC Access: $(hostname -I | awk '{print $1}'):5900"
echo ""
echo "Container is ready for remote access!"
echo ""
