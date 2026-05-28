#!/bin/bash
# ──────────────────────────────────────────────────────────────
#  start.sh  –  container entrypoint
# ──────────────────────────────────────────────────────────────
set -e

# Resolve display number from DISPLAY env (default :1 → port 5901)
DISPLAY_NUM="${DISPLAY_NUM:-1}"
export DISPLAY_NUM

# Allow overriding VNC / noVNC passwords at runtime via env vars
if [ -n "$VNC_PASSWD" ]; then
    printf '%s' "$VNC_PASSWD" | vncpasswd -f > /root/.vnc/passwd
    chmod 600 /root/.vnc/passwd
    echo "[start.sh] VNC password updated from environment."
fi

if [ -n "$SSH_PASSWD" ]; then
    echo "root:${SSH_PASSWD}" | chpasswd
    echo "[start.sh] SSH root password updated from environment."
fi

# Ensure SSH host keys exist (first boot)
if [ ! -f /etc/ssh/ssh_host_rsa_key ]; then
    ssh-keygen -A
    echo "[start.sh] SSH host keys generated."
fi

# Ensure log directory exists
mkdir -p /var/log/supervisor

# Kill any stale VNC lock files from a previous run
rm -f /tmp/.X${DISPLAY_NUM}-lock /tmp/.X11-unix/X${DISPLAY_NUM}

echo "──────────────────────────────────────────────"
echo "  Ubuntu Desktop in Docker"
echo "──────────────────────────────────────────────"
echo "  Browser (noVNC) : http://localhost:${NOVNC_PORT:-6080}/vnc.html"
echo "  Native VNC      : localhost:${VNC_PORT:-5901}"
echo "  SSH             : ssh root@localhost -p 2222  (map 22→2222)"
echo "  Resolution      : ${RESOLUTION:-1280x768}"
echo "──────────────────────────────────────────────"

exec /usr/bin/supervisord -c /etc/supervisor/supervisord.conf
