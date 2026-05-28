# ─────────────────────────────────────────────────────────────────
#  ubuntu-desktop-novnc
#  Ubuntu 24.04 · Xfce4 desktop · TigerVNC · noVNC (port 6080)
#  SSH access (port 22 inside / map to 2222 on host)
#  Process manager: supervisord
# ─────────────────────────────────────────────────────────────────
FROM ubuntu:24.04

LABEL org.opencontainers.image.title="ubuntu-desktop-novnc" \
      org.opencontainers.image.description="Ubuntu 24.04 Xfce4 desktop in Docker — browser (noVNC) + SSH access" \
      org.opencontainers.image.licenses="MIT"

# ── Build-time defaults (override with --build-arg) ───────────────
ARG VNC_PASSWD=secret
ARG SSH_PASSWD=secret
ARG RESOLUTION=1280x768
ARG DISPLAY_NUM=1
ARG VNC_PORT=5901
ARG NOVNC_PORT=6080

# ── Runtime environment ──────────────────────────────────────────
ENV DEBIAN_FRONTEND=noninteractive \
    TZ=UTC \
    DISPLAY=:1 \
    DISPLAY_NUM=1 \
    VNC_PORT=5901 \
    NOVNC_PORT=6080 \
    RESOLUTION=1280x768 \
    HOME=/root

# ── 1. System packages ───────────────────────────────────────────
RUN apt-get update && apt-get install -y --no-install-recommends \
    # Lightweight Xfce4 desktop
    xfce4 \
    xfce4-terminal \
    xfce4-taskmanager \
    xterm \
    dbus-x11 \
    x11-utils \
    # TigerVNC server
    tigervnc-standalone-server \
    tigervnc-common \
    # noVNC web client + websockify bridge
    novnc \
    websockify \
    # Process supervisor
    supervisor \
    # SSH server
    openssh-server \
    # Fonts & general utilities
    fonts-liberation \
    netcat-openbsd \
    curl \
    wget \
    nano \
    python3 \
    python3-numpy \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# ── 2. noVNC — make vnc.html the root index ───────────────────────
RUN ln -sf /usr/share/novnc/vnc.html /usr/share/novnc/index.html

# ── 3. VNC password & xstartup ──────────────────────────────────
RUN mkdir -p /root/.vnc && \
    printf '%s' "${VNC_PASSWD}" | vncpasswd -f > /root/.vnc/passwd && \
    chmod 600 /root/.vnc/passwd

COPY xstartup /root/.vnc/xstartup
RUN chmod +x /root/.vnc/xstartup

# ── 4. SSH: allow root login with password ────────────────────────
RUN mkdir -p /run/sshd && \
    echo "root:${SSH_PASSWD}" | chpasswd && \
    sed -i 's/#PermitRootLogin.*/PermitRootLogin yes/' /etc/ssh/sshd_config && \
    sed -i 's/#PasswordAuthentication.*/PasswordAuthentication yes/' /etc/ssh/sshd_config && \
    sed -i 's/UsePAM yes/UsePAM no/' /etc/ssh/sshd_config

# ── 5. Helper scripts ────────────────────────────────────────────
COPY start-vnc.sh   /usr/local/bin/start-vnc.sh
COPY start-novnc.sh /usr/local/bin/start-novnc.sh
RUN chmod +x /usr/local/bin/start-vnc.sh /usr/local/bin/start-novnc.sh

# ── 6. supervisord config ────────────────────────────────────────
COPY supervisord.conf /etc/supervisor/conf.d/desktop.conf

# ── 7. Container entrypoint ──────────────────────────────────────
COPY start.sh /start.sh
RUN chmod +x /start.sh

# ── 8. Ports ─────────────────────────────────────────────────────
EXPOSE 5901    
# TigerVNC (native VNC client)
EXPOSE 6080    
# noVNC web UI  →  http://localhost:6080/vnc.html
EXPOSE 22      
# SSH

CMD ["/start.sh"]
