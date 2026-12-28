#!/bin/bash
# Deploy the Steam container to a vast.ai VM instance.
# Usage: ./deploy.sh <ip> <ssh-port>
set -euo pipefail
[ $# -eq 2 ] || { echo "Usage: $0 <ip> <ssh-port>"; exit 1; }
cd "$(dirname "$0")"
TARGET="root@$1"; PORT="$2"

ssh -p "$PORT" "$TARGET" 'bash -s' <<'REMOTE'
set -euo pipefail
command -v docker >/dev/null || { echo "Docker is missing: rent a VM (not a container) template"; exit 1; }
docker info 2>/dev/null | grep -q 'Runtimes:.*nvidia' || {
    command -v nvidia-ctk >/dev/null || { echo "nvidia-container-toolkit is missing"; exit 1; }
    nvidia-ctk runtime configure --runtime=docker
    systemctl restart docker
}
# Drivers 580-594 need DRM modesetting for GPU rendering without a monitor
echo "options nvidia-drm modeset=1 fbdev=1" > /etc/modprobe.d/nvidia-drm-gaming.conf
if [ "$(cat /sys/module/nvidia_drm/parameters/modeset 2>/dev/null)" != "Y" ]; then
    modprobe -r nvidia_drm 2>/dev/null || true
    modprobe nvidia_drm
    [ "$(cat /sys/module/nvidia_drm/parameters/modeset)" = "Y" ] || {
        echo "nvidia_drm is in use: reboot the instance and run this again"; exit 1; }
fi
nvidia-modprobe --modeset 2>/dev/null || true
mkdir -p /root/steam-gaming/init

# 32-bit driver libraries for 32-bit games. They must match the running driver exactly,
# so take them from NVIDIA's installer. Nothing is installed on the host.
V=$(nvidia-smi --query-gpu=driver_version --format=csv,noheader | head -1)
LIB32=/root/steam-gaming/nvidia32
if [ "$(cat "$LIB32/VERSION" 2>/dev/null)" != "$V" ]; then
    echo "Fetching 32-bit libraries for driver $V..."
    TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT
    RUN="NVIDIA-Linux-x86_64-$V.run"
    URL="https://download.nvidia.com/XFree86/Linux-x86_64/$V/$RUN"
    cd "$TMP"
    curl -fsS -O "$URL"
    [ "$(curl -fsS "$URL.sha256sum" | awk '{print $1}')" = "$(sha256sum "$RUN" | awk '{print $1}')" ] || {
        echo "Checksum mismatch for $RUN"; exit 1; }
    sh "$RUN" --extract-only --target x >/dev/null </dev/null
    mkdir -p "$LIB32"
    rm -f "$LIB32"/libnvidia-* "$LIB32"/*_nvidia.so.* "$LIB32/VERSION"
    # Only NVIDIA's own files: the container already has the generic libGL/libEGL loaders
    cp x/32/libnvidia-*.so.* x/32/*_nvidia.so.* "$LIB32/"
    ldconfig -n "$LIB32"
    echo "$V" > "$LIB32/VERSION"
fi
cat > /root/steam-gaming/init/10-nvidia32 <<'INIT'
#!/bin/bash
echo /opt/nvidia32 > /etc/ld.so.conf.d/zz-nvidia32.conf
ldconfig
INIT
chmod +x /root/steam-gaming/init/10-nvidia32
REMOTE

scp -P "$PORT" docker-compose.yml "$TARGET:/root/steam-gaming/"
ssh -p "$PORT" "$TARGET" 'cd /root/steam-gaming && docker compose pull -q && docker compose up -d --force-recreate && docker compose ps'
echo "Done. Now run: $(dirname "$0")/connect.sh $1 $PORT"
