#!/bin/bash

# Deploy Steam Gaming Docker to vast.ai instance
# Usage: ./deploy-vastai.sh <instance-ip> <ssh-port> [repo-url]

set -e

if [ -z "$1" ] || [ -z "$2" ]; then
    echo "Usage: $0 <instance-ip> <ssh-port> [repo-url]"
    echo ""
    echo "Example:"
    echo "  $0 1.2.3.4 22 https://github.com/user/gaming-docker.git"
    echo ""
    echo "Get these details from vast.ai dashboard:"
    echo "  - Instance IP: shown in 'SSH URL' or 'Connection' tab"
    echo "  - SSH Port: shown in 'SSH URL' (default 22)"
    echo ""
    exit 1
fi

INSTANCE_IP=$1
SSH_PORT=$2
REPO_URL=${3:-https://github.com/user/gaming-docker.git}
SSH_USER="root"

echo "=============================================="
echo "Deploying to vast.ai"
echo "=============================================="
echo "Instance: $SSH_USER@$INSTANCE_IP:$SSH_PORT"
echo "Repo: $REPO_URL"
echo ""

# Check SSH connectivity
echo "[1/5] Testing SSH connection..."
if ! ssh -p $SSH_PORT $SSH_USER@$INSTANCE_IP "echo 'Connected'" &>/dev/null; then
    echo "❌ Failed to connect via SSH"
    echo "   - Check instance IP and port"
    echo "   - Ensure SSH key is configured"
    exit 1
fi
echo "✓ SSH connection successful"

# Upload setup script
echo "[2/5] Uploading setup script..."
scp -P $SSH_PORT setup-vastai.sh $SSH_USER@$INSTANCE_IP:/tmp/
echo "✓ Setup script uploaded"

# Run remote setup
echo "[3/5] Running setup on vast.ai instance..."
ssh -p $SSH_PORT $SSH_USER@$INSTANCE_IP bash << EOF
set -e
export REPO_URL="$REPO_URL"
export INSTANCE_IP="\$(hostname -I | awk '{print \$1}')"
bash /tmp/setup-vastai.sh
EOF

INSTANCE_INTERNAL_IP=$(ssh -p $SSH_PORT $SSH_USER@$INSTANCE_IP "hostname -I | awk '{print \$1}'")

echo "✓ Setup complete"

echo ""
echo "[4/5] Getting connection details..."
echo "✓ Instance internal IP: $INSTANCE_INTERNAL_IP"

echo ""
echo "[5/5] Verifying container is running..."
CONTAINER_STATUS=$(ssh -p $SSH_PORT $SSH_USER@$INSTANCE_IP "docker ps --filter name=steam-gaming --format '{{.Status}}' 2>/dev/null || echo 'not running'")
if [[ $CONTAINER_STATUS == *"Up"* ]]; then
    echo "✓ Container is running!"
else
    echo "⚠ Container status: $CONTAINER_STATUS"
fi

echo ""
echo "=============================================="
echo "✓ Deployment Complete!"
echo "=============================================="
echo ""
echo "Connection Information:"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "Instance External IP: $INSTANCE_IP"
echo "Instance Internal IP: $INSTANCE_INTERNAL_IP"
echo "SSH Port: $SSH_PORT"
echo ""
echo "Access Methods:"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "1. H.264 Streaming (Recommended for Gaming):"
echo "   ./connect-stream.sh $INSTANCE_IP"
echo ""
echo "   Or with SSH tunnel (more secure):"
echo "   ssh -L 8554:localhost:8554 root@$INSTANCE_IP -p $SSH_PORT"
echo "   ffplay -rtsp_transport tcp rtsp://localhost:8554/stream"
echo ""
echo "2. VNC Remote Desktop:"
echo "   ./connect-vnc.sh $INSTANCE_IP"
echo ""
echo "   Or with SSH tunnel:"
echo "   ssh -L 5900:localhost:5900 root@$INSTANCE_IP -p $SSH_PORT"
echo "   vncviewer localhost:5900"
echo ""
echo "Container Management:"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "View logs:"
echo "   ssh -p $SSH_PORT root@$INSTANCE_IP docker-compose -f /root/gaming_docker/docker-compose.yml logs -f"
echo ""
echo "Check GPU status:"
echo "   ssh -p $SSH_PORT root@$INSTANCE_IP docker exec steam-gaming nvidia-smi"
echo ""
echo "Stop container:"
echo "   ssh -p $SSH_PORT root@$INSTANCE_IP docker-compose -f /root/gaming_docker/docker-compose.yml stop"
echo ""
echo "Tips:"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "• Use SSH tunneling for secure remote access"
echo "• Check vast.ai dashboard for bandwidth/uptime"
echo "• Container auto-starts on reboot"
echo "• Game saves persist in Docker volume"
echo ""
