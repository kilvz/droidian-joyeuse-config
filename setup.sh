#!/bin/bash
set -e

echo "=== Applying Droidian Joyeuse config ==="

# Waydroid config
echo "[*] Installing Waydroid config..."
sudo cp waydroid/waydroid.prop /var/lib/waydroid/waydroid.prop
sudo cp waydroid/waydroid.cfg /var/lib/waydroid/waydroid.cfg
sudo cp waydroid/waydroid_base.prop /var/lib/waydroid/waydroid_base.prop

# Waydroid camera overlay
echo "[*] Setting up camera HAL overlay..."
sudo mkdir -p /var/lib/waydroid/overlay/vendor/lib64/hw
sudo mkdir -p /var/lib/waydroid/overlay/vendor/lib/hw
sudo ln -sf ../vendor_extra/lib64/hw/camera.qcom.so /var/lib/waydroid/overlay/vendor/lib64/hw/camera.qcom.so
sudo ln -sf ../vendor_extra/lib/hw/camera.qcom.so /var/lib/waydroid/overlay/vendor/lib/hw/camera.qcom.so

# ofono config
echo "[*] Installing ofono config..."
sudo mkdir -p /etc/ofono/binder.d
sudo cp ofono/90-miatoll.conf /etc/ofono/binder.d/90-miatoll.conf
sudo mkdir -p /etc/systemd/system/ofono.service.d
sudo cp ofono/debug.conf /etc/systemd/system/ofono.service.d/debug.conf

# ModemManager
echo "[*] Installing ModemManager config..."
sudo mkdir -p /usr/lib/systemd/system/ModemManager.service.d
sudo cp ModemManager/10-ofono2mm.conf /usr/lib/systemd/system/ModemManager.service.d/10-ofono2mm.conf

# Droidian config
echo "[*] Installing Droidian config..."
mkdir -p ~/.config/Droidian
cp droidian-config/droidian-camera.conf ~/.config/Droidian/droidian-camera.conf
cp droidian-config/waydroid_shared_folder ~/.config/Droidian/waydroid_shared_folder 2>/dev/null || true

echo "[*] Done! Restart services:"
echo "  sudo systemctl daemon-reload"
echo "  sudo systemctl restart waydroid-container.service"
echo "  sudo systemctl restart ofono.service"
echo "  sudo systemctl restart ModemManager.service"
