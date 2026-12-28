FROM nvidia/cuda:12.4.1-runtime-ubuntu22.04

ENV DEBIAN_FRONTEND=noninteractive
ENV DISPLAY=:99
ENV NVIDIA_VISIBLE_DEVICES=all
ENV NVIDIA_DRIVER_CAPABILITIES=graphics,compute

RUN apt-get update && apt-get install -y --no-install-recommends \
    xfce4 xfce4-terminal \
    xvfb x11-utils \
    ffmpeg \
    libgl1-mesa-glx libgl1-mesa-dri \
    vulkan-tools libvulkan1 \
    steam-devices \
    wget curl \
    sudo \
    pulseaudio \
    dbus \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

RUN useradd -m -s /bin/bash -G video,audio steam && \
    echo "steam ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers

RUN wget -O - https://repo.steampowered.com/steam/archive/precise/steam.gpg | apt-key add - && \
    echo "deb [arch=amd64] http://repo.steampowered.com/steam/ precise steam" > /etc/apt/sources.list.d/steam.list && \
    apt-get update && apt-get install -y --no-install-recommends steam && \
    rm -rf /var/lib/apt/lists/*

RUN mkdir -p /tmp/.X11-unix && chmod 1777 /tmp/.X11-unix

COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

USER steam
WORKDIR /home/steam

EXPOSE 5900 8554

ENTRYPOINT ["/entrypoint.sh"]
