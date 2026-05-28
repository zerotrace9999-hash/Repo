#!/bin/bash
# start-novnc.sh — wait for VNC to be ready, then launch websockify
set -e

VNC_PORT="${VNC_PORT:-5901}"
NOVNC_PORT="${NOVNC_PORT:-6080}"

echo "[noVNC] Waiting for VNC on port ${VNC_PORT}..."
for i in $(seq 1 30); do
    if nc -z localhost "${VNC_PORT}" 2>/dev/null; then
        echo "[noVNC] VNC is up. Starting websockify on port ${NOVNC_PORT}..."
        break
    fi
    sleep 1
done

exec /usr/bin/websockify \
    --web /usr/share/novnc \
    "${NOVNC_PORT}" \
    "localhost:${VNC_PORT}"
