# Droidian Joyeuse (Xiaomi Redmi Note 9 Pro) Configuration

Device-specific configuration, patches, and fixes for running **Droidian** on **Xiaomi Redmi Note 9 Pro** (codename: `joyeuse`, platform: `miatoll` / `sm7125`).

## Contents

### Waydroid
- `waydroid/waydroid.prop` - Waydroid Android properties
- `waydroid/waydroid.cfg` - Waydroid container config
- `waydroid/waydroid_base.prop` - Base Android properties
- `waydroid/overlay/` - Vendor overlay (camera HAL symlinks)

### ofono (Telephony)
- `ofono/90-miatoll.conf` - Binder plugin slot config
- `ofono/debug.conf` - ofono debug service override
- `ofono/0001-fix-4g-lte-data.patch` - Fix 4G/LTE data connectivity
- `ofono/ofono-binder-plugin-changes.patch` - Binder plugin patches
- `ofono/ofono-binder-plugin-patched.tar.gz` - Pre-built patched plugin

### ModemManager
- `ModemManager/10-ofono2mm.conf` - ofono2mm ModemManager replacement

### Droidian Config
- `droidian-config/droidian-camera.conf` - Camera app settings
- `droidian-config/waydroid_shared_folder` - Shared folder config

## Camera Fix

The camera HAL is provided via the Android vendor blobs. The Waydroid overlay
symlinks point to the host vendor partition:

```bash
# /var/lib/waydroid/overlay/vendor/lib64/hw/camera.qcom.so
# /var/lib/waydroid/overlay/vendor/lib/hw/camera.qcom.so
```

These are relative symlinks -> `../vendor_extra/lib(64)/hw/camera.qcom.so`

Set `ro.hardware.camera=qcom` in `waydroid.prop`.

## ADSP Stutter Fix

The ADSP (Audio DSP) crashes every ~1.6s on certain miatoll devices running
Android 10 firmware, causing LPASS SSR (SubSystem Restart) and audio/video
stutter in both Droidian host and Waydroid.

**Root cause:** Corrupted sensor calibration data in the persist partition
causes `sensor_pd` to crash with a firmware CPU exception on the Sensor
Execution Environment (`SNS_SEE_I_0`).

This triggers SubSystem Restart (SSR), which resets the entire ADSP —
taking LPASS (audio) offline for ~500ms each time.

**Fix:** Clear the sensor registry and regenerate from scratch.

```bash
sudo bash fix-adsp-stutter.sh
sudo reboot
```

## Applying Patches

```bash
# ofono binder fix
cd /usr/src/ofono-binder-plugin
patch -p1 < ofono/0001-fix-4g-lte-data.patch

# Or use pre-built
tar xzf ofono/ofono-binder-plugin-patched.tar.gz -C /
```
