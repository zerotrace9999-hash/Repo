#!/bin/bash
# start-vnc.sh — wrapper so supervisord can expand env vars
set -e

DISPLAY_NUM="${DISPLAY_NUM:-1}"
RESOLUTION="${RESOLUTION:-1280x768}"
VNC_PORT="${VNC_PORT:-5901}"

# Clean up stale X lock / socket
rm -f "/tmp/.X${DISPLAY_NUM}-lock" "/tmp/.X11-unix/X${DISPLAY_NUM}"

exec /usr/bin/vncserver \
    ":${DISPLAY_NUM}" \
    -geometry "${RESOLUTION}" \
    -depth 24 \
    -rfbport "${VNC_PORT}" \
    -SecurityTypes VncAuth \
    -fg \
    -alwaysshared
