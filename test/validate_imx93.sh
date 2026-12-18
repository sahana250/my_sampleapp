#!/bin/sh
set -e

SERVICE_NAME="hello-telematics.service"
APP_PROCESS="hello-telematics"

echo "=== 1. Checking System & Boot Health ==="
uname -a
if systemctl --failed --no-legend | grep -q .; then
    echo "FAIL: One or more systemd units failed on boot:"
    systemctl --failed --no-legend
    exit 1
fi
echo "PASS: All systemd units booted cleanly."

echo "=== 2. Checking Telematics Hardware Interfaces ==="
if ! ip link show can0 > /dev/null 2>&1; then
    echo "FAIL: can0 interface not found!"
    exit 1
fi
echo "PASS: can0 interface detected."

echo "=== 3. Validating '$SERVICE_NAME' Daemon ==="
# Check if the service is enabled to start at boot
if ! systemctl is-enabled --quiet "$SERVICE_NAME"; then
    echo "FAIL: $SERVICE_NAME is not enabled!"
    exit 1
fi

# Check if the service is currently active (running)
if ! systemctl is-active --quiet "$SERVICE_NAME"; then
    echo "FAIL: $SERVICE_NAME is NOT active!"
    systemctl status "$SERVICE_NAME" --no-pager || true
    exit 1
fi

# Verify the C process has a valid PID and isn't crash-looping
PID_BEFORE=$(systemctl show -p MainPID --value "$SERVICE_NAME")
if [ -z "$PID_BEFORE" ] || [ "$PID_BEFORE" -eq 0 ]; then
    echo "FAIL: $SERVICE_NAME has no valid MainPID!"
    exit 1
fi

echo "Daemon running with PID $PID_BEFORE. Monitoring stability for 5 seconds..."
sleep 5

PID_AFTER=$(systemctl show -p MainPID --value "$SERVICE_NAME")
if [ "$PID_BEFORE" != "$PID_AFTER" ]; then
    echo "FAIL: Daemon restarted during check (PID changed from $PID_BEFORE to $PID_AFTER)!"
    journalctl -u "$SERVICE_NAME" -n 30 --no-pager
    exit 1
fi

# Check recent daemon logs for runtime errors or segfaults
if journalctl -u "$SERVICE_NAME" -n 50 --no-pager | grep -Eqi "segfault|fatal|error|core dumped"; then
    echo "FAIL: Error keywords detected in $SERVICE_NAME logs:"
    journalctl -u "$SERVICE_NAME" -n 50 --no-pager
    exit 1
fi

echo "=== ALL DAEMON & DEVICE VALIDATIONS PASSED ==="
exit 0
