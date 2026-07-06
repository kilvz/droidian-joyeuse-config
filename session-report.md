# Session Report: 4G/LTE Data Fix for Droidian Xiaomi Redmi Note 9 Pro/S

## Date
July 6, 2026

## Device
- Xiaomi Redmi Note 9 Pro/S (miatoll)
- Droidian with LXC Android container
- SIM: Three Indonesia (IMSI 510897079892809, MNC 89)
- SIM in physical slot 1, empty tray in physical slot 2

## Root Causes Found & Fixed

### 1. Radio State Never Reported as ON
**File**: `src/binder_radio.c`
- **Issue**: qcrild never sends `RADIO_STATE_CHANGED` with `RADIO_STATE_ON` after a successful `setRadioPower(true)` response. The `radio_state_cb` only fires with OFF/UNAVAILABLE, never ON.
- **Fix**: In `binder_radio_power_request_cb()`, after successful power response with `RADIO_ERROR_NONE`, force `self->last_known_state = self->next_state ? RADIO_STATE_ON : RADIO_STATE_OFF`.

### 2. Initial Attach APN Never Set
**File**: `src/binder_network.c`
- **Issue**: `set_initial_attach_apn` was initialized using `binder_network_need_initial_attach_apn(self)` which calls `binder_network_actual_pref_modes(self)`. That function returns 0 for LTE when radio is OFF (filters through `really_allowed = OFONO_RADIO_ACCESS_MODE_GSM` when `radio->state != RADIO_STATE_ON`). At init time, radio is OFF, so the APN was never flagged for sending.
- **Fix**: Changed init at line 2237 to: `self->set_initial_attach_apn = !!(settings->techs & OFONO_RADIO_ACCESS_MODE_LTE)` — a static check of the configured techs, independent of runtime radio state.

### 3. No PS Attach Without Data Role
**File**: `src/binder_data.c` / slot manager integration
- **Issue**: Without `SetDefaultDataSim` D-Bus call, the slot never receives `OFONO_SLOT_DATA_INTERNET` role. Without this role, `binder_plugin_slot_data_role_changed` never fires with role=2, so `setPreferredDataModem` is never sent, `binder_data_is_allowed()` returns FALSE, and PS attach never completes.
- **Workaround**: Call `dbus-send --system --print-reply --dest=org.ofono /ril_0 org.ofono.ConnectionContext.SetProperty string:"Active" variant:boolean:true` to manually activate context1 after ofono starts.
- **Note**: ofono-core should ideally auto-assign the data role on startup.

### 4. Slot-to-RIL Name Mismatch
**File**: `src/binder_plugin.c`
- **Issue**: The code used `slot->name` (config section name, e.g. "slot1") as the RIL instance name for service lookup and radio instance creation. This forces config section names to match RIL instance names exactly.
- **Fix**: Added `binder_ril_instance_name(slot)` helper that maps `slot->config.slot == 0` → `"slot1"`, `slot->config.slot == 1` → `"slot2"`. Updated all 3 usage sites:
  - `binder_plugin_slot_service_list_proc` (line ~1101)
  - `binder_plugin_slot_check_radio_client` (line ~1252)
  - `binder_plugin_detect_radio_interface` caller (line ~1562)

## Configuration Change
`/etc/ofono/binder.d/90-miatoll.conf` corrected from swapped slot workaround:
```ini
[Settings]
ExpectSlots = slot1,slot2

[slot1]
path = /ril_0
slot = 0
radioInterface = 1.4
extPlugin = qti

[slot2]
path = /ril_1
slot = 1
radioInterface = 1.4
extPlugin = qti
```

## Current Status
- **ofono**: Modem registered on LTE (MNC 89, Three Indonesia), PS Attached=true
- **Data context**: context1 active on `rmnet_data1`
  - IP: `10.88.204.148/29`
  - Gateway: `10.88.204.149`
  - DNS: `10.0.37.76`, `10.0.27.146`
- **Android container**: `lxc.net.0.type = none` — no network interface configured, so Android UI (Settings, status bar) shows blank despite working host-side data

## Remaining Issue
The LXC Android container has no network config. The host has working LTE data, but the container can't use it. Need to configure `lxc.net.0.type = veth` (or macvlan) in `/var/lib/lxc/android/config` and set up bridging/NAT between `rmnet_data1` and the container's virtual interface.

## Relevant Files
| File | Notes |
|------|-------|
| `/tmp/opencode/ofono-binder-plugin/src/binder_radio.c` | Patched — force RADIO_STATE_ON after successful power |
| `/tmp/opencode/ofono-binder-plugin/src/binder_network.c` | Patched — fix APN init, added GINFO tracing |
| `/tmp/opencode/ofono-binder-plugin/src/binder_data.c` | Patched — added GINFO tracing |
| `/tmp/opencode/ofono-binder-plugin/src/binder_plugin.c` | Patched — slot-to-RIL name fix + GINFO tracing |
| `/etc/ofono/binder.d/90-miatoll.conf` | Corrected slot params |
| `/etc/systemd/system/ofono.service.d/debug.conf` | `--debug all`, `GLOG_binder_plugin_log=6` |
| `/var/lib/lxc/android/config` | `lxc.net.0.type = none` — needs network config |
