# Cloud gaming in Docker

Run Steam in a Docker container on a rented NVIDIA GPU and play it from your laptop's
browser. The game runs and is encoded on the remote GPU; video, audio, keyboard, mouse
and gamepads are streamed to and from the browser.

## Platforms

Each folder explains how to deploy on one cloud platform and contains everything needed
for it: its own README, scripts and Docker configuration.

| Folder | Platform |
|---|---|
| [vast.ai/](vast.ai/README.md) | [vast.ai](https://vast.ai) VM instances |

To get started, open the README in the folder for your platform.

## Adding a platform

Create a folder named after the platform, with a README covering how to deploy, connect
and stop, and add it to the table above.

`old-rtsp-version/` is not a platform: it holds the first, unused attempt.
