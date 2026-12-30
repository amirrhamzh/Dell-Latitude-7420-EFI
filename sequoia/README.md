# Dell Latitude 7420 — macOS Sequoia 15.8.5 EFI

[← Back to Overview](../README.md) | **English** | [Bahasa Indonesia](README.id.md)

![About This Mac](../assets/Screenshot-01.png)
![System Information — Hardware Overview](../assets/Screenshot-02.png)

OpenCore **1.0.8** EFI for running **macOS Sequoia 15.8.x** *(tested on 15.8.5, Darwin 24.6.0)* on a **Dell Latitude 7420** (Intel Core i5-1145G7, Intel Iris Xe Graphics).
*(Looking for macOS Tahoe 26.7+? See [`tahoe/`](../tahoe/README.md).)*

---

## What Works Well Here

- **Intel Iris Xe Graphics:** Full hardware acceleration via `WhateverXe 0.8.7 (tgl-s0-csb)` *(compatible with `WhateverXe-Graphics-0.4.6.pkg`, including the Tiger Lake S0ix sleep hook that fixes AC sleep freezes)*.
- **Ultra-Low-Power `S0i3.0` Sleep & Instant Wake:**
  - Configured with the same `S0ixStandby 0.13.0` + `-s0ixrtsxpm -s0ixishpm s0ixishdelay=240` setup verified for **`S0i3.0` deep standby** (`PC10 = 99%`, `CC7 = 99%`).
  - **Auto-wake when opening the lid** (`SSDT-LID-PRW0.aml`) and **wake from keyboard** (`DeepIdleInputWake 1.1.1`).
  - **No freeze when sleeping on AC charger** (`WhateverXe tgl-s0-csb` + `-wex-tgl-s0-csb-resync -nodisplaysleepDC6`).
  - **Windows dual-boot safe:** You do **not** need to disable the Realtek SD Card Reader in BIOS — `-s0ixrtsxpm` powers down the RTS525A chip automatically in macOS.
- **Native Audio:** Built-in speakers, mic, and headphone jack via `AppleALC 1.9.8` (`alcid=13`).
- **Wi-Fi & Bluetooth:** Intel AX201 via `ForbiddenItlwm 0.8.0-alpha.2` & `BTLEAdvFixup 0.9.15` (Sequoia builds).
- **Battery & Thermal Tuning:** Includes the battery-tuned `CPUFriendDataProvider.kext` (`LFM = 400 MHz`, `CPUFloor = 600 MHz`, `EPP = 0xA0`) and removes `-btleadvnodupfilter` to cut idle BLE wakeups.
- **Keyboard & Touchpad:** Smooth multitouch gestures, native brightness keys, and `Fn + S` (Scroll Lock) disabled so pressing it no longer dims your screen.
- **Fingerprint Reader (ControlVault 3):** Internal USB port `HS08` (`Broadcom 58200`, `0a5c:5843`) is enabled in `USBMap.kext` and verified working with [amirrhamzh/controlvault3-fingerprint](https://github.com/amirrhamzh/controlvault3-fingerprint) (enrollment, screen unlock, and sleep/wake sync — no impact on `S0i3.0` deep standby).

---

## Step-by-Step Post-Install Checklist

### Step 1: Install the Intel Iris Xe Graphics Package
After reaching the macOS Sequoia desktop, install **`WhateverXe-Graphics-0.4.6.pkg`** and **restart** so full graphics acceleration is active.

### Step 2: Enable Battery-Saving `S0i3.0` Sleep
Open **Terminal**, run this command, then **Shut Down** and turn the laptop back on:
```bash
sudo pmset -a disablesleep 0 lidwake 1 sleep 15 displaysleep 10 hibernatemode 0 standby 0 autopoweroff 0 powernap 0 proximitywake 0 tcpkeepalive 0
```
- **Why Shut Down once?** It lets the Intel Sensor Hub (`ISH`) initialize cleanly so macOS reaches full **`S0i3.0`** sleep (~4 minutes after powering on, `S0ixStandby` automatically arms `S0i3.0` for all subsequent sleeps).
- *(Optional)* Install the `S0ixStandby` menu bar app from [S0ixStandby Releases](https://github.com/labrouss/S0ixStandby/releases) to monitor `SLP_S0` / `S0i3.0` sleep status.

---

## Known Limitations (Good to Know)

- **Built-in SD Card Reader (`Realtek RTS525A`):** Intentionally disabled in macOS so the laptop reaches ultra-low-power `S0i3.0` sleep while staying enabled in BIOS for Windows dual-boot. Use a USB card reader if needed.
- **External Monitors (USB-C / DisplayPort):** Always unplug external monitors before sleeping; hot-plugging under `WhateverXe` can cause a black screen or freeze.
- **Heavy Graphics / Video Previews:** Playing multiple videos simultaneously or certain image-conversion tasks can occasionally stall `WhateverXe`.
- **Apple Wireless Continuity (`ForbiddenItlwm`):** Wireless Sidecar *(USB Sidecar works)*, Universal Control, Wi-Fi Internet Sharing *(USB/BT works)*, Instant Hotspot, and iPhone Mirroring are not supported. **Never** mix OCLP Wi-Fi patches with this EFI.
- **Apple Services (iCloud, iMessage, FaceTime, AirDrop):** Not tested on this laptop — always generate a fresh unique SMBIOS (`MacBookPro16,2`) before signing in.

---

## Troubleshooting & Fallback Options

<details>
<summary><strong>Click to expand: Verify S0i3.0 sleep, disable sleep fallback, or turn on Verbose Boot / Debug Logs</strong></summary>

### 1. Check That `S0i3.0` Sleep & Lid Auto-Wake Are Working
Run these in **Terminal** after sleeping for ~2 minutes (at least 5 minutes after cold boot):
```bash
ioreg -rd1 -c IOPMrootDomain | grep DeepIdle
ioreg -p IOACPIPlane -r -n LID0 -lw0 | grep acpi-wake
ioreg -rd1 -c S0ixStandby -w0 | grep -E 'RTS525A|ISH PCI|Last LPM|Last residency|Last halt C-state'
```

### 2. Fallback: Disable System Sleep (Display Sleep Only)
```bash
sudo pmset -a disablesleep 1 sleep 0 standby 0 hibernatemode 0 powernap 0 proximitywake 0 tcpkeepalive 0 displaysleep 10
```

### 3. Enable Verbose Boot (`-v`) & OpenCore Debug Logs
Edit `EFI/OC/config.plist`:
- **Show boot text:** add `-v` to `NVRAM → Add → 7C436110-AB2A-4BBB-A880-FE41995C9F82 → boot-args`.
- **Save OpenCore logs to EFI:** under `Misc → Debug`, set `AppleDebug = True`, `ApplePanic = True`, and `Target = 67`.

</details>

---

## Technical Reference (Folder Structure, Boot-Args & Kext Versions)

<details>
<summary><strong>Click to expand: Full EFI structure, boot-args, and 26 kext versions</strong></summary>

### Active `boot-args`
```text
-vi2c-force-polling -allow3d -disablegfxfirmware alcid=13 -wex-tgl-edp-keep -wex-tgl-s0-csb-resync -nodisplaysleepDC6 -btleadv -s0ixd3 -s0ixrtsxpm -s0ixwifipm -s0ixhdapm s0ixhdapg=0 -s0ixishpm s0ixishdelay=240 -s0ixacnortc -diwnotp
```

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
    │   ├── SSDT-USBX.aml
    │   └── SSDT-XOSI.aml
    ├── Drivers (HfsPlus, OpenCanopy, OpenRuntime, ResetNvramEntry)
    ├── Kexts (26 kexts — table below)
    ├── Resources
    ├── OpenCore.efi
    └── config.plist
```

### Kext Versions
| Kext | Version | Notes |
| --- | --- | --- |
| `AMFIAnchor.kext` | 0.1.2 | Graphics support |
| `AMFIAnchorInjector.kext` | 1.0.0 | Graphics support |
| `AppleALC.kext` | 1.9.8 | Native audio (`alcid=13`) |
| `BTLEAdvFixup.kext` | 0.9.15 | Sequoia build (`24.2.0`–`24.99.99`) |
| `BlueToolFixup.kext` | 2.7.3 | Bluetooth stack fix |
| `BrightnessKeys.kext` | 1.0.4 | Native brightness keys |
| `CPUFriend.kext` | 1.3.0 | CPU power management |
| `CPUFriendDataProvider.kext` | 1.0.1 | Battery-tuned (`LFM 400`, `Floor 600`, `EPP 0xA0`) |
| `DeepIdleInputWake.kext` | 1.1.1 | Keyboard wake from Deep Idle |
| `ForbiddenItlwm.kext` | 0.8.0-alpha.2 | Sequoia build (`24.2.0`–`24.99.99`) |
| `HoRNDIS.kext` | 9.2 | Android USB tethering |
| `IntelBluetoothFirmware.kext` | 2.5.0 | Intel AX201 BT firmware |
| `Lilu.kext` | 1.7.2 | Core patcher |
| `NVMeFix.kext` | 1.1.4 | NVMe power management |
| `OpenUSB4.kext` | 0.12.1 | USB4 / Thunderbolt driver (Tiger Lake) |
| `RestrictEvents.kext` | 1.1.7 | Platform compatibility |
| `S0ixStandby.kext` | 0.13.0 *(upstream)* | Modern Standby `S0i3.0` + RTS525A BAR1 fix |
| `SMCBatteryManager.kext` | 1.3.9 | Battery readout |
| `SMCProcessor.kext` | 1.3.9 | CPU sensors |
| `USBMap.kext` | 1.0 | USB port mapping (incl. `HS08` ControlVault 3) |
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
