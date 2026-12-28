# Deploy on vast.ai

Runs [linuxserver/steam](https://github.com/linuxserver/docker-steam) on a vast.ai
**VM** instance with an NVIDIA GPU. Video (H.264 encoded on the GPU), audio, keyboard,
mouse and gamepads all travel through one SSH tunnel to your browser.

## Use

```bash
cd vast.ai
./deploy.sh  <ip> <ssh-port>    # once per instance; running it again restarts Steam
./connect.sh <ip> <ssh-port>    # keep running while you play
```

Open <http://localhost:8080> in Chrome and log in to Steam. The first start takes a few
minutes while Steam updates itself.

- **Games with mouse look:** turn on Gaming Mode (crosshair icon, top right of the
  sidebar). Hold Esc for 3 seconds to leave it.
- **Gamepad:** in the game's Properties > Compatibility, force a Proton version, even for
  Linux games. Steam Input does not work.
- **Windows games:** Steam > Settings > Compatibility > enable Steam Play for all titles.

## Settings

Defaults are 1920x1080, 60 fps and 12 Mbps. To change them, create
`/root/steam-gaming/.env` on the instance, then run `docker compose up -d` there:

```
WIDTH=1280
HEIGHT=720
BITRATE_KBPS=8000
```

## Manage (on the instance, in /root/steam-gaming)

```bash
docker compose logs -f     # logs
docker compose restart     # restart Steam
docker compose down        # stop, keeps games and login
docker compose down -v     # stop and DELETE games and login
```

Games and the Steam login live in the `steam-gaming_steam-data` volume. Destroying the
vast.ai instance deletes it, so check that your saves are in Steam Cloud first.

## Security

The web desktop has no password and gives a root shell in the container, so it only
listens on the instance's loopback address. Do not publish port 8080; use the tunnel.

## Host requirements

- NVIDIA driver 580 or newer, Docker and nvidia-container-toolkit.
- Drivers 580-594 also need `nvidia-drm modeset=1 fbdev=1`; `deploy.sh` sets this.

`../old-rtsp-version/` holds the first attempt (Xvfb + ffmpeg RTSP), which is not used.
