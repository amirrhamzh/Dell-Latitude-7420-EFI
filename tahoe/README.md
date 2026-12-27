# Dell Latitude 7420 — macOS Tahoe 26.7+ EFI

[← Back to Overview](../README.md) | **English** | [Bahasa Indonesia](README.id.md)

OpenCore **1.0.8** EFI for running **macOS Tahoe 26.7+** *(tested on `26.7.4`)* on a **Dell Latitude 7420** (Intel Core i5-1145G7, Intel Iris Xe Graphics).
*(Looking for macOS Sequoia 15.8.3? See [`sequoia/`](../sequoia/README.md).)*

---

## What Works Well Here

- **Intel Iris Xe Graphics:** Full hardware acceleration via `WhateverXe 0.8.7 (tgl-s0-csb)` *(includes the Tiger Lake S0ix sleep hook that fixes AC sleep freezes)*.
- **Ultra-Low-Power `S0i3.0` Sleep & Instant Wake:**
  - Verified **`98.1% SLP_S0` residency** with **`97.0% S0i3.0`** deep standby (`PC10 = 99%`, `CC7 = 99%`) via `S0ixStandby 0.10.15`.
  - **Auto-wake when you open the lid** (`SSDT-LID-PRW0.aml`) and **wake from keyboard** (`DeepIdleInputWake 1.1.1`).
  - **No freeze when sleeping on AC power** (`WhateverXe tgl-s0-csb` + `-wex-tgl-s0-csb-resync -nodisplaysleepDC6`).
  - **Windows dual-boot safe:** You do **not** have to disable the Realtek SD Card Reader in BIOS — `-s0ixrtsxpm` powers down the RTS525A chip automatically in macOS.
- **Native Audio Without Root Patches:** Speakers, mic, and headphone jack work out of the box via `SimpleHDA 1.0.3` *(Apple removed `AppleHDA` in Tahoe; `SimpleHDA` restores native audio cleanly through OpenCore)*.
- **Wi-Fi & Bluetooth:** Intel AX201 via `ForbiddenItlwm 0.8.0-alpha.2` & `BTLEAdvFixup 0.9.15` (Tahoe builds).
- **Battery & Thermal Tuning:** `CPUFriendDataProvider.kext` tuned for quiet, battery-friendly idle (`LFM = 400 MHz`, `CPUFloor = 600 MHz`, `EPP = 0xA0`).
- **Keyboard & Touchpad:** Full multitouch gestures, working brightness keys, and `Fn + S` (Scroll Lock) disabled so pressing it no longer dims your screen.

---

## Step-by-Step Post-Install Checklist (Do This After First Boot!)

### Step 1: Install the Intel Iris Xe Graphics Package
Right after reaching the macOS Tahoe desktop, install **`WhateverXe-Graphics-0.4.6.pkg`** (from the WhateverXe release) and **restart**. Without it, macOS will run without graphics acceleration.
> *(For a fresh USB clean install, pair with `AutoPkg-Assets.pkg`, `AutoPkgInstaller 1.0.4`, `-autopkgbeta`, and `csr-active-config = 030A0000`.)*

### Step 2: Enable Battery-Saving S0ix Sleep
Open **Terminal** and run this single command, then **Shut Down** and power back on:
```bash
sudo pmset -a disablesleep 0 lidwake 1 sleep 15 displaysleep 10 hibernatemode 0 standby 0 autopoweroff 0 powernap 0 proximitywake 0 tcpkeepalive 0
```
- **Why a full Shut Down once?** It lets the Intel Sensor Hub (`ISH`) initialize cleanly so macOS reaches full **`S0i3.0`** sleep (~4 minutes after turning on, `S0ixStandby` automatically arms `S0i3.0` for all subsequent sleeps).
- *(Optional)* Install the `S0ixStandby` menu bar app from [S0ixStandby Releases](https://github.com/labrouss/S0ixStandby/releases) to monitor `SLP_S0` / `S0i3.0` sleep health.

### Step 3: *(Optional)* Fix Green Lines on the Very First Login Screen
In Tahoe, Apple's default HEVC wallpaper can show green lines on the initial boot login screen before you sign in (once logged in and locked, the issue disappears).
1. Change your desktop wallpaper in **System Settings → Wallpaper** to any normal image (PNG/JPG).
2. Run this in **Terminal** so the login screen is allowed to read your chosen wallpaper:
```bash
sudo chmod 755 /var/db/Wallpapers /var/db/Wallpapers/* && sudo chmod 644 /var/db/Wallpapers/*/Wallpaper.png
```
*(If you change your wallpaper again later, re-run that command — or automate it with a small root `LaunchDaemon` watching `/var/db/Wallpapers`.)*

### Step 4: How to Safely Upgrade or Update macOS Tahoe
Before running a macOS upgrade (Sequoia → Tahoe) or Tahoe point update:
1. Temporarily back up `EFI/OC/config.plist` and rename **`EFI/OC/config-upgrade.plist`** → `config.plist`.
2. Boot once with it and run the macOS installer/update (this safely disables Bluetooth/sleep helper kexts during the update).
3. Once you're back on the desktop, restore your regular `config.plist` and reinstall `WhateverXe-Graphics-0.4.6.pkg` if needed.

---

## Known Limitations (Good to Know)

- **Built-in SD Card Reader (`Realtek RTS525A`):** Intentionally disabled in macOS so the laptop reaches ultra-low-power `S0i3.0` sleep while keeping the reader enabled in BIOS for Windows. Use a USB card reader if you need SD cards in macOS.
- **External Monitors (USB-C / DisplayPort):** Always unplug external monitors before putting the laptop to sleep; hot-plugging them under `WhateverXe` can cause a black screen or freeze.
- **Heavy Graphics / Video Previews:** Playing multiple videos at once or certain image-conversion tasks can occasionally stall `WhateverXe`.
- **Apple Wireless Continuity (`ForbiddenItlwm`):** Wireless Sidecar *(USB Sidecar works)*, Universal Control, Wi-Fi Internet Sharing *(USB/BT works)*, Instant Hotspot, and iPhone Mirroring are not supported. **Never** mix OCLP Wi-Fi patches with this EFI.
- **Apple Services (iCloud, iMessage, FaceTime, AirDrop):** Not tested on this laptop — always generate a fresh unique SMBIOS (`MacBookPro16,2`) before signing in.

---

## Troubleshooting & Fallback Options

<details>
<summary><strong>Click to expand: Verify S0i3.0 sleep, disable sleep fallback, or turn on Verbose Boot / Debug Logs</strong></summary>

### 1. Check That `S0i3.0` Sleep & Lid Auto-Wake Are Working
Run these in **Terminal** after sleeping for ~2 minutes (at least 5 minutes after cold boot):
```bash
# Confirm Deep Idle is enabled (should show IOPMDeepIdleSupported = Yes)
ioreg -rd1 -c IOPMrootDomain | grep DeepIdle

# Confirm native lid auto-wake is armed (should show acpi-wake-s0-gpe = 110)
ioreg -p IOACPIPlane -r -n LID0 -lw0 | grep acpi-wake

# Check S0ix / S0i3.0 residency and RTS525A / ISH status
ioreg -rd1 -c S0ixStandby -w0 | grep -E 'RTS525A|ISH PCI|Last LPM|Last residency|Last halt C-state'
```

### 2. Fallback: Disable System Sleep (Display Sleep Only)
If your unit ever has trouble waking from sleep, you can disable system sleep so only the screen turns off while idle:
```bash
sudo pmset -a disablesleep 1 sleep 0 standby 0 hibernatemode 0 powernap 0 proximitywake 0 tcpkeepalive 0 displaysleep 10
```

### 3. Enable Verbose Boot (`-v`) & OpenCore Debug Logs
Verbose boot text and debug logs are disabled by default for a clean Apple-style boot. To troubleshoot boot errors in `EFI/OC/config.plist`:
- **Show boot text:** add `-v` to `NVRAM → Add → 7C436110-AB2A-4BBB-A880-FE41995C9F82 → boot-args`.
- **Save OpenCore logs to EFI:** under `Misc → Debug`, set `AppleDebug = True`, `ApplePanic = True`, and `Target = 67`.

</details>

---

## Technical Reference (Folder Structure, Boot-Args & Kext Versions)

<details>
<summary><strong>Click to expand: Full EFI structure, boot-args, and 31 kext versions</strong></summary>

### Active `boot-args`
```text
debug=0x100 keepsyms=1 -vi2c-force-polling -ibtcompatbeta -allow3d -disablegfxfirmware alcid=13 shda-lang=en -wex-tgl-edp-keep -wex-tgl-s0-csb-resync -nodisplaysleepDC6 -btleadv -s0ixd3 -s0ixrtsxpm -s0ixwifipm -s0ixhdapm s0ixhdapg=0 -s0ixishpm s0ixishdelay=240 -s0ixacnortc -diwnotp
```

### Disabled Kexts in `config.plist`
`AppleALC.kext` *(handled internally by `SimpleHDA.kext`)*, `HoRNDIS.kext`, `Sinetek-rtsx.kext`, `IntelBTPatcher.kext`, `SMCDellSensors.kext`, `SMCSuperIO.kext`, `VoodooPS2Mouse.kext`, and `VoodooPS2Trackpad.kext`.

### EFI Layout
```text
EFI
├── BOOT/BOOTx64.efi
└── OC
    ├── ACPI
    │   ├── SSDT-ALS0.aml
    │   ├── SSDT-DEEPIDLE.aml
    │   ├── SSDT-EC.aml
    │   ├── SSDT-GPI0.aml
    │   ├── SSDT-LID-PRW0.aml
    │   ├── SSDT-MCHC.aml
    │   ├── SSDT-PEPFWD.aml
    │   ├── SSDT-PLUG.aml
    │   ├── SSDT-PNLF.aml
    │   ├── SSDT-RTCAWAC.aml
    │   ├── SSDT-SBUS.aml
    │   ├── SSDT-USB-Reset.aml
    │   ├── SSDT-USBX.aml
    │   └── SSDT-XOSI.aml
    ├── Drivers (HfsPlus, OpenCanopy, OpenRuntime, ResetNvramEntry)
    ├── Kexts (31 kexts — table below)
    ├── Resources
    ├── OpenCore.efi
    ├── config.plist
    ├── config-upgrade.plist
    └── config-recovery.plist
```

### Kext Versions
| Kext | Version | Notes |
| --- | --- | --- |
| `AMFIAnchor.kext` | 0.1.2 | Tahoe graphics support |
| `AMFIAnchorInjector.kext` | 1.0.0 | Tahoe graphics support |
| `AppleALC.kext` | 1.9.8 | Disabled (replaced by `SimpleHDA`) |
| `BTLEAdvFixup.kext` | 0.9.15 | Tahoe build (`25.0.0`–`25.99.99`) |
| `BlueToolFixup.kext` | 2.7.3 | Bluetooth stack fix |
| `BrightnessKeys.kext` | 1.0.4 | Native brightness keys |
| `CPUFriend.kext` | 1.3.0 | CPU power management |
| `CPUFriendDataProvider.kext` | 1.0.1 | Battery-tuned (`LFM 400`, `Floor 600`, `EPP 0xA0`) |
| `DeepIdleInputWake.kext` | 1.1.1 | Keyboard wake from Deep Idle |
| `ForbiddenItlwm.kext` | 0.8.0-alpha.2 | Tahoe build (`25.0.0`–`25.99.99`) |
| `HoRNDIS.kext` | 9.2 | Disabled |
| `IntelBTPatcher.kext` | 2.5.0 | Disabled |
| `IntelBluetoothFirmware.kext` | 2.5.0 | Intel AX201 BT firmware |
| `Lilu.kext` | 1.7.2 | Core patcher |
| `NVMeFix.kext` | 1.1.4 | NVMe power management |
| `RestrictEvents.kext` | 1.1.7 | Platform compatibility |
| `S0ixStandby.kext` | 0.10.15 *(upstream, incl. RTS525A PR #32)* | Modern Standby `S0i3.0` + RTS525A BAR1 fix |
| `SMCBatteryManager.kext` | 1.3.9 | Battery readout |
| `SMCDellSensors.kext` | 1.3.9 | Disabled |
| `SMCLightSensor.kext` | 1.3.9 | Ambient light sensor |
| `SMCProcessor.kext` | 1.3.9 | CPU sensors |
| `SMCSuperIO.kext` | 1.3.9 | Disabled |
| `SimpleHDA.kext` | 1.0.3 | Native Tahoe audio (`alcid=13`, `shda-lang=en`) |
| `Sinetek-rtsx.kext` | 9.0.0 | Disabled (preserves `S0i3.0` sleep) |
| `USBMap.kext` | 1.0 | Tahoe USB port format |
| `VirtualSMC.kext` | 1.3.9 | SMC emulator |
| `VoodooI2C.kext` | 2.9.1 | I2C touchpad controller |
| `VoodooI2CHID.kext` | 1.0 | Precision touchpad |
| `VoodooPS2Controller.kext` | 2.3.8 | Keyboard (`Fn+S` Scroll Lock `46=0` fix) |
| `WhateverXe.kext` | 0.8.7 *(tgl-s0-csb)* | Intel Iris Xe + `TGLS0SleepHookRouted` AC freeze fix |
| `XHCI-unsupported.kext` | 0.9.2 | USB controller support |

</details>

---

## Disclaimer & License
**DWYOR (Do With Your Own Risk).** Back up your data before applying any changes. Licensed under the [MIT License](../LICENSE).
