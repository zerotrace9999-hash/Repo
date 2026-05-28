# 🖥️ ubuntu-desktop-novnc

> **Ubuntu 24.04 Xfce4 desktop inside Docker — accessible from any web browser, no VNC viewer needed.**

---

## Screenshot

```
┌──────────────────────────────────────────────────────────────────┐
│  Browser tab: http://localhost:6080/vnc.html                     │
│ ┌────────────────────────────────────────────────────────────┐   │
│ │  [noVNC toolbar]                              🔒 Connected │   │
│ │ ┌──────────────────────────────────────────────────────┐   │   │
│ │ │  Ubuntu 24.04 · Xfce4 Desktop                        │   │   │
│ │ │                                                      │   │   │
│ │ │  [Applications ▾]  [Places ▾]   ☐ ☐ ☐   12:34       │   │   │
│ │ │                                                      │   │   │
│ │ │        🗂  File Manager                              │   │   │
│ │ │        🖥  Terminal                                  │   │   │
│ │ │                                                      │   │   │
│ │ └──────────────────────────────────────────────────────┘   │   │
│ └────────────────────────────────────────────────────────┘   │   │
└──────────────────────────────────────────────────────────────────┘
```

> **Note:** Replace this block with an actual screenshot once you've built and run the container.  
> Suggested tool: `docker run --rm ... && sleep 5 && scrot screenshot.png`

---

## Features

| Feature | Detail |
|---|---|
| **Base image** | `ubuntu:24.04` |
| **Desktop** | Xfce4 (lightweight, snappy) |
| **VNC server** | TigerVNC |
| **Web access** | noVNC + websockify (port **6080**) |
| **Native VNC** | Port **5901** (optional) |
| **SSH access** | OpenSSH, port **22** inside / **2222** on host |
| **Process manager** | supervisord — all services start automatically |
| **Arch** | linux/amd64 (see Apple Silicon note below) |

---

## Quick Start

### Option A — Docker Compose (recommended)

```bash
# 1. Clone the repo
git clone https://github.com/YOUR_USERNAME/ubuntu-desktop-novnc.git
cd ubuntu-desktop-novnc

# 2. Build & start  (change passwords in docker-compose.yml first!)
docker compose up -d --build

# 3. Open your browser
open http://localhost:6080/vnc.html
# Password: secret  (or whatever you set)
```

### Option B — Plain Docker run

```bash
# Build locally
docker build -t ubuntu-desktop-novnc .

# Run  (adjust passwords as needed)
docker run -d \
  --name ubuntu-desktop \
  --shm-size=256m \
  -p 6080:6080 \
  -p 5901:5901 \
  -p 2222:22 \
  -e VNC_PASSWD=secret \
  -e SSH_PASSWD=secret \
  -e RESOLUTION=1280x768 \
  ubuntu-desktop-novnc

# Open browser
open http://localhost:6080/vnc.html
```

### Option C — Pull from Docker Hub (if published)

```bash
docker pull YOUR_DOCKERHUB_USERNAME/ubuntu-desktop-novnc:latest

docker run -d \
  --name ubuntu-desktop \
  --shm-size=256m \
  -p 6080:6080 \
  -p 5901:5901 \
  -p 2222:22 \
  YOUR_DOCKERHUB_USERNAME/ubuntu-desktop-novnc:latest
```

---

## Accessing the Desktop

### 🌐 Web Browser (noVNC) — primary method

1. Open `http://localhost:6080/vnc.html`
2. Click **Connect**
3. Enter password: `secret` (or your custom `VNC_PASSWD`)

The noVNC page has a toolbar on the left side for clipboard, fullscreen, and display settings.

### 🖥️ Native VNC Client (optional)

Connect your VNC client to `localhost:5901` with password `secret`.  
Works with TigerVNC Viewer, RealVNC, Remmina, etc.

### 🔐 SSH Access

```bash
ssh root@localhost -p 2222
# Password: secret  (or your SSH_PASSWD)
```

You can also use SSH tunnelling to forward graphical apps or copy files with `scp`.

---

## Configuration

All settings are controlled by environment variables at runtime:

| Variable | Default | Description |
|---|---|---|
| `VNC_PASSWD` | `secret` | VNC/noVNC login password |
| `SSH_PASSWD` | `secret` | SSH root password |
| `RESOLUTION` | `1280x768` | Desktop resolution (`WxH`) |
| `TZ` | `UTC` | Container timezone |

### Change resolution example

```bash
docker run -d \
  -e RESOLUTION=1920x1080 \
  -p 6080:6080 \
  ubuntu-desktop-novnc
```

### Change timezone

```bash
docker run -d -e TZ=America/New_York -p 6080:6080 ubuntu-desktop-novnc
```

---

## Building Locally

```bash
# Standard build
docker build -t ubuntu-desktop-novnc .

# Build with custom default passwords baked in
docker build \
  --build-arg VNC_PASSWD=MyV3ryS3cur3 \
  --build-arg SSH_PASSWD=MySSHP4ss \
  --build-arg RESOLUTION=1920x1080 \
  -t ubuntu-desktop-novnc .
```

---

## Publishing to Docker Hub

```bash
docker login

docker build -t YOUR_USERNAME/ubuntu-desktop-novnc:latest .
docker push YOUR_USERNAME/ubuntu-desktop-novnc:latest

# Tag a versioned release
docker tag YOUR_USERNAME/ubuntu-desktop-novnc:latest \
           YOUR_USERNAME/ubuntu-desktop-novnc:1.0.0
docker push YOUR_USERNAME/ubuntu-desktop-novnc:1.0.0
```

---

## Platform Notes

### ✅ Linux amd64 (native)
Runs natively with full performance. No extra flags required.

### 🍎 Apple Silicon (arm64) — Mac M1/M2/M3/M4
This image is built for `linux/amd64`. On Apple Silicon you must tell Docker
to emulate the amd64 platform:

```bash
docker run --platform linux/amd64 \
  -d --shm-size=256m \
  -p 6080:6080 -p 5901:5901 -p 2222:22 \
  ubuntu-desktop-novnc
```

Or in `docker-compose.yml`, add under the `desktop` service:

```yaml
    platform: linux/amd64
```

Performance is acceptable for light desktop use thanks to Docker Desktop's
Rosetta emulation layer. For best results on Apple Silicon you could rebuild
the image without `--platform` to get a native arm64 image — the packages used
(`xfce4`, `tigervnc`, `novnc`) are all available for arm64 on Ubuntu 24.04.

### 🪟 Windows (amd64)
Works with Docker Desktop for Windows using the WSL 2 backend.
No extra flags needed.

---

## Port Reference

| Port (host) | Port (container) | Protocol | Purpose |
|---|---|---|---|
| `6080` | `6080` | HTTP/WS | noVNC web interface |
| `5901` | `5901` | VNC | Native VNC client |
| `2222` | `22` | SSH | SSH access |

---

## Architecture

```
Browser
  │  HTTP + WebSocket
  ▼
noVNC (port 6080)          ← websockify proxy (included in novnc package)
  │  TCP
  ▼
TigerVNC (port 5901)       ← VNC server rendering the Xfce4 display
  │  X11 protocol
  ▼
Xfce4 desktop session      ← started by xstartup via vncserver

All managed by supervisord
SSH daemon runs independently on port 22
```

---

## Stopping & Cleanup

```bash
# Stop the container
docker compose down

# Stop and remove volume (wipes /root data)
docker compose down -v

# Remove the image
docker rmi ubuntu-desktop-novnc
```

---

## Security Warning

> ⚠️ The default password is `secret`. **Change it** before exposing this
> container to any network. For public-facing deployments, add a reverse proxy
> (e.g. Nginx or Caddy) with HTTPS and authentication in front of port 6080.

---

## Troubleshooting

**Black screen after connecting**  
Wait 5–10 seconds after the container starts before connecting. Xfce4 takes a
moment to initialise. If it persists, try refreshing the browser tab.

**"Cannot connect" in noVNC**  
Check that all services are running: `docker exec ubuntu-desktop supervisorctl status`

**SSH connection refused**  
Confirm the container is running and port 2222 is mapped:
`docker ps` then `ssh root@localhost -p 2222`

**High CPU on Apple Silicon**  
You are running under x86 emulation. Either add `--platform linux/amd64`
explicitly to enable Rosetta, or rebuild natively for arm64.

---

## License

MIT — see [LICENSE](LICENSE)
