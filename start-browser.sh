#!/bin/sh
set -e

export DISPLAY=:99

echo "[9Router] Starting Xvfb..."

rm -f /tmp/.X99-lock /tmp/.X11-unix/X99

Xvfb :99 \
    -screen 0 1280x800x24 \
    -nolisten tcp \
    -ac &

for i in $(seq 1 30); do
    if [ -S /tmp/.X11-unix/X99 ]; then
        break
    fi
    sleep 1
done

if [ ! -S /tmp/.X11-unix/X99 ]; then
    echo "[9Router] Xvfb failed to start"
    exit 1
fi

echo "[9Router] Xvfb is ready"

if [ -f /app/data/.vnc-pass ]; then
    echo "[9Router] Starting VNC..."

    x11vnc \
        -display :99 \
        -forever \
        -shared \
        -rfbauth /app/data/.vnc-pass \
        -rfbport 5900 &
fi

echo "[9Router] Starting application..."

exec /entrypoint.sh "$@"

