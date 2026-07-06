#!/bin/bash
set -e

echo "=== ADSP Stutter Fix for Xiaomi Redmi Note 9S/Pro (miatoll/joyeuse) ==="
echo ""
echo "This script clears corrupted sensor calibration data from the persist"
echo "partition that causes the ADSP sensor_pd to crash every ~1.6s,"
echo "triggering SubSystem Restart (SSR) and audio/video stutter."
echo ""

# Check root
if [ "$EUID" -ne 0 ]; then
    echo "This script must be run as root (sudo)."
    exit 1
fi

SENSORS_DIR="/mnt/vendor/persist/sensors"
BACKUP_DIR="/mnt/vendor/persist/sensors.backup.$(date +%Y%m%d_%H%M%S)"

# Backup
echo "[*] Backing up $SENSORS_DIR to $BACKUP_DIR ..."
cp -a "$SENSORS_DIR" "$BACKUP_DIR"
echo "    Backup created at $BACKUP_DIR"

# Stop sscrpcd (managed by Android init, not systemd)
echo "[*] Stopping sscrpcd (sensor registry daemon)..."
kill -9 "$(pgrep -f sscrpcd)" 2>/dev/null || true
sleep 1

# Clear registry
echo "[*] Clearing sensor registry..."
rm -rf "$SENSORS_DIR/registry/registry/"*
rm -f "$SENSORS_DIR/registry/file1" "$SENSORS_DIR/registry/file2" 2>/dev/null || true
sync

echo ""
echo "[*] Done! Registry cleared."
echo ""
echo "    The corrupted calibration data has been removed."
echo "    A fresh backup was saved to: $BACKUP_DIR"
echo ""
echo "    A reboot is required for the fix to take effect."
echo "    Run: sudo reboot"
echo ""
echo "    To restore the backup:"
echo "      sudo rm -rf $SENSORS_DIR"
echo "      sudo cp -a $BACKUP_DIR $SENSORS_DIR"
echo "      sudo reboot"
