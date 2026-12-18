# Dell Latitude 7420 — macOS Tahoe EFI

[← Back to Overview](../README.md) | **English** | [Bahasa Indonesia](README.id.md)

EFI configuration for running **macOS Tahoe 26.7+** (Darwin 25.x) on a **Dell Latitude 7420** laptop. *(For macOS Sequoia 15.8.3, see [`sequoia/`](../sequoia/README.md).)*

### Laptop Specifications
| Component | Details |
| --- | --- |
| **Laptop** | Dell Latitude 7420 |
| **Processor** | Intel Core i5-1145G7 (11th Gen, Tiger Lake) |
| **Graphics** | Intel Iris Xe Graphics |
| **Memory** | 16 GB LPDDR4X |
| **Storage** | 256 GB Intel NVMe SSD |
| **Operating System** | macOS Tahoe 26.7+ *(tested on 26.7.4)* |
| **Bootloader** | OpenCore 1.0.8 |

### What Works / Status on Tahoe
- Display & graphics acceleration (Intel Iris Xe via `WhateverXe 0.9.0` — requires installing `WhateverXe-Graphics-0.4.6.pkg` inside macOS Tahoe 26.7+)
- Wi-Fi & Bluetooth (`ForbiddenItlwm 0.7.0-beta.4` & `BTLEAdvFixup 0.9.13` Tahoe builds, `MinKernel 25.0.0`–`MaxKernel 25.99.99`)
- Onboard audio (`SimpleHDA 1.0.3` — restores native AppleHDA with embedded AppleALC using `alcid=13` & `shda-lang=en`, no root-patching needed)
- Keyboard, touchpad, and brightness keys (`VoodooPS2Keyboard` disables scancode `0x46` / `Fn+S` Scroll Lock via `Custom PS2 Map` so it no longer triggers brightness down while dedicated brightness keys stay handled by `BrightnessKeys.kext`)
- Battery indicator & power management (`CPUFriendDataProvider.kext` tuned for lower idle power: `LFM = 400 MHz`, `CPUFloor = 600 MHz`, `EPP = 0xA0`, plus `-btleadvnodupfilter` removed from `boot-args`)
- Sleep / Wake (S0ix Deep Idle via `S0ixStandby 0.10.8` + `-s0ixd3` — `PC10 = 99%`, `CC7 = 99%`, 0 dark wakes on battery & AC, native lid auto-wake via `SSDT-LID-PRW0.aml`, and keyboard wake via `DeepIdleInputWake 1.1.1`)
- USB ports (`USBMap.kext` with Tahoe `usb-port-type` / `usb-port-number` keys)

### Tahoe-Specific Notes & Limitations
- **Onboard Audio ([SimpleHDA](https://github.com/laobamac/SimpleHDA) `1.0.3`):** Apple removed `AppleHDA.kext` in macOS Tahoe. This EFI includes `SimpleHDA.kext` (`MinKernel 25.0.0`) with embedded AppleALC (`alcid=13`, `shda-lang=en`) and disables external `AppleALC.kext` so audio works via OpenCore without root patches. Optionally install `SimpleHDA-HAL-1.0.3.pkg` from SimpleHDA Releases for full AppleHDA HAL features, or add `-shdavd` to `boot-args` to fall back to the embedded generic VoodooHDA backend.
- **Upgrading from Sequoia or installing Tahoe incremental updates:** Use `EFI/OC/config-upgrade.plist` (temporarily rename to `config.plist`) and boot once **before** running the macOS upgrade/update. It disables `BlueToolFixup`, `BTLEAdvFixup`, `S0ixStandby`, `DeepIdleInputWake`, and `-btleadv*`/`-s0ix*` flags so macOS updates do not fail. Switch back to the full `config.plist` after reaching the Tahoe desktop.
- **Graphics post-install:** After installing/upgrading to macOS Tahoe 26.7+, install `WhateverXe-Graphics-0.4.6.pkg` (or newer) and restart. For a fresh USB installation, use `AutoPkg-Assets.pkg` + `AutoPkgInstaller 1.0.4` + `-autopkgbeta` + `csr-active-config = 030A0000`.
- **Disabled kexts in Tahoe `config.plist`:** `AppleALC.kext` *(handled by embedded ALC in `SimpleHDA.kext`)*, `HoRNDIS.kext`, `Sinetek-rtsx.kext`, `IntelBTPatcher.kext`, `SMCDellSensors.kext`, `SMCSuperIO.kext`, `VoodooPS2Mouse.kext`, and `VoodooPS2Trackpad.kext`.
- **Sleep / Wake (S0ix Deep Idle):** Tested working on both battery and AC using [S0ixStandby](https://github.com/labrouss/S0ixStandby) (`-s0ixd3 -s0ixwifipm -s0ixhdapm s0ixhdapg=0 -s0ixacnortc`), `SSDT-LID-PRW0.aml` (native `LID0` auto-wake via EC GPE `0x6E`, `acpi-wake-s0-gpe = 110`), and `DeepIdleInputWake` (keyboard wake). Reaches `PC10 = 99%` / `CC7 = 99%` without disabling the Realtek SD card reader in BIOS (Windows dual-boot safe). Always unplug external displays before sleeping. See the setup & fallback section below.
- **Boot Login Screen Green-Bars / Blue-Tint Fix (`WhateverXe-Graphics 0.4.6`):** On Tahoe, `DefaultDesktop.heic` (HEVC 4:4:4) renders with green horizontal bars on Metal. Even after selecting a custom wallpaper, `wallpaperexportd` saves `/var/db/Wallpapers/<UUID>/Wallpaper.png` as `0600` inside `0700` folders, so `SecurityAgent` (`euid=92`) falls back to `DefaultDesktop.heic` at the initial boot login screen. Fix by making the exported PNG readable (`sudo chmod 755 /var/db/Wallpapers /var/db/Wallpapers/<UUID> && sudo chmod 644 /var/db/Wallpapers/<UUID>/Wallpaper.png`) and optionally automate it with a root `LaunchDaemon` (`WatchPaths` on `/var/db/Wallpapers`).
- **Apple Services (iCloud, Handoff, AirDrop, iMessage, FaceTime, etc.):** Not tested yet because I don't have an Apple account.
- **SD Card Reader:** Not working — SD cards are not detected in macOS (`Sinetek-rtsx.kext` is disabled so S0ix Deep Idle reaches `PC10` without disabling the reader in BIOS; use an external USB card reader instead).
- **Graphics ([WhateverXe](https://github.com/b00t0x/WhateverXe) — Intel Iris Xe):**
  - Unplugging and reconnecting an external monitor via DisplayPort or USB-C can cause a black screen or system freeze.
  - Some image-conversion actions may cause apps to crash.
  - Heavy graphics workloads or playing multiple videos at once (including App Store video previews) can occasionally freeze the display.
- **Wi-Fi & Wireless Apple Features ([ForbiddenItlwm](https://github.com/retropineaple/ForbiddenItlwm)):**
  - **Sidecar & Universal Control over Wi-Fi** are not supported (Sidecar over USB still works).
  - **Internet Sharing over Wi-Fi** is not supported (sharing over USB or Bluetooth still works).
  - **Instant Hotspot & iPhone Mirroring** are not supported.
  - **AirDrop** (untested here) may occasionally need a retry on the first attempt or transfer slower depending on local Wi-Fi channels.
  - Tied closely to the specific macOS version — do **not** apply OCLP Wi-Fi patches on top of it.

### Sleep / Wake (S0ix Deep Idle) Setup & Fallback
To use S0ix Deep Idle sleep with `S0ixStandby`, run the following in **Terminal** (this re-enables sleep while keeping hibernation/standby/powernap off):
```bash
sudo pmset -a disablesleep 0 lidwake 1 sleep 15 displaysleep 10 hibernatemode 0 standby 0 autopoweroff 0 powernap 0 proximitywake 0 tcpkeepalive 0
```
After rebooting, verify Deep Idle and native lid wake are active (`ioreg -rd1 -c IOPMrootDomain | grep DeepIdle` shows `IOPMDeepIdleSupported = Yes`, and `ioreg -p IOACPIPlane -r -n LID0 -lw0 | grep acpi-wake` shows `acpi-wake-s0-gpe = 110` from the bundled `SSDT-LID-PRW0.aml`). Optionally install `S0ixStandby-0.10.8.pkg` from [S0ixStandby Releases](https://github.com/labrouss/S0ixStandby/releases) to inspect sleep depth (`PC10` / `CC7`).

If you encounter freezes or black screens on wake, disable system sleep as a fallback and let only the display turn off:
```bash
sudo pmset -a disablesleep 1
sudo pmset -a sleep 0 standby 0 hibernatemode 0 powernap 0 proximitywake 0 tcpkeepalive 0
sudo pmset -a displaysleep 10
```
*(You can change `10` to the number of minutes before the screen turns off. When not using the laptop for a long time, shut it down instead of closing the lid to sleep.)*

### Before Using / Cloning This EFI
If you plan to clone or use this EFI, please make sure to:
1. **Generate your own SMBIOS** (create your own serial number before booting).
2. **Create your own USB Map** so all USB ports on your laptop work properly.

### Recommended BIOS Settings (Dell Latitude 7420)
| Section | Setting | Value |
| --- | --- | --- |
| **Boot Configuration** | Secure Boot | **Disabled** |
| **Storage** | SATA/NVMe Operation | **AHCI/NVMe** *(not RAID On)* |
| **Pre-Boot Behavior** | Fastboot | **Minimal** or **Thorough** |
| **Security** | Intel SGX / Absolute | **Disabled** |
| **Power** | Wake on LAN / WLAN | **Disabled** |
| **Integrated Devices** | Audio, Camera, WLAN, Bluetooth | **Enabled** |

### Enabling Verbose & Debug Mode
Verbose boot text and OpenCore debug logging are disabled in this EFI for a cleaner boot. If you run into boot issues and want to see error messages or save logs, edit `EFI/OC/config.plist`:

1. **Show boot text (Verbose Mode):** add `-v` to `NVRAM → Add → 7C436110-AB2A-4BBB-A880-FE41995C9F82 → boot-args`:
   ```text
   -v debug=0x100 keepsyms=1 -vi2c-force-polling -ibtcompatbeta -allow3d -disablegfxfirmware alcid=13 shda-lang=en -wex-tgl-edp-keep -btleadv -s0ixd3 -s0ixwifipm -s0ixhdapm s0ixhdapg=0 -s0ixacnortc -diwnotp
   ```
2. **Save OpenCore debug log to the EFI partition:** change these values under `Misc → Debug`:
   ```text
   AppleDebug : True
   ApplePanic : True
   Target     : 67
   ```

### EFI Folder Structure
```text
EFI
├── BOOT
│   └── BOOTx64.efi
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
    ├── Drivers
    │   ├── HfsPlus.efi
    │   ├── OpenCanopy.efi
    │   ├── OpenRuntime.efi
    │   └── ResetNvramEntry.efi
    ├── Kexts (31 kexts — see table below)
    ├── Resources
    ├── OpenCore.efi
    ├── config.plist
    ├── config-upgrade.plist
    └── config-recovery.plist
```

### Kext Versions
| Kext | Version |
| --- | --- |
| `AMFIAnchor.kext` | 0.1.2 |
| `AMFIAnchorInjector.kext` | 1.0.0 |
| `AppleALC.kext` | 1.9.8 |
| `BTLEAdvFixup.kext` | 0.9.13 *(Tahoe)* |
| `BlueToolFixup.kext` | 2.7.3 |
| `BrightnessKeys.kext` | 1.0.4 |
| `CPUFriend.kext` | 1.3.0 |
| `CPUFriendDataProvider.kext` | 1.0.1 |
| `DeepIdleInputWake.kext` | 1.1.1 |
| `ForbiddenItlwm.kext` | 0.7.0-beta.4 *(Tahoe)* |
| `HoRNDIS.kext` | 9.2 |
| `IntelBTPatcher.kext` | 2.5.0 |
| `IntelBluetoothFirmware.kext` | 2.5.0 |
| `Lilu.kext` | 1.7.2 |
| `NVMeFix.kext` | 1.1.4 |
| `RestrictEvents.kext` | 1.1.7 |
| `S0ixStandby.kext` | 0.10.8 |
| `SMCBatteryManager.kext` | 1.3.9 |
| `SMCDellSensors.kext` | 1.3.9 |
| `SMCLightSensor.kext` | 1.3.9 |
| `SMCProcessor.kext` | 1.3.9 |
| `SMCSuperIO.kext` | 1.3.9 |
| `SimpleHDA.kext` | 1.0.3 |
| `Sinetek-rtsx.kext` | 9.0.0 |
| `USBMap.kext` | 1.0 |
| `VirtualSMC.kext` | 1.3.9 |
| `VoodooI2C.kext` | 2.9.1 |
| `VoodooI2CHID.kext` | 1.0 |
| `VoodooPS2Controller.kext` | 2.3.8 |
| `WhateverXe.kext` | 0.9.0 |
| `XHCI-unsupported.kext` | 0.9.2 |

### Credits
Thanks to all developers and the Hackintosh community who made this possible:
- [Acidanthera](https://github.com/acidanthera) — OpenCore, Lilu, VirtualSMC, AppleALC, and other essential kexts
- [b00t0x](https://github.com/b00t0x/WhateverXe) — WhateverXe
- [retropineaple](https://github.com/retropineaple/ForbiddenItlwm) — ForbiddenItlwm
- [labrouss](https://github.com/labrouss/S0ixStandby) — S0ixStandby & DeepIdleInputWake
- [laobamac](https://github.com/laobamac/SimpleHDA) — SimpleHDA
- [OpenIntelWireless](https://github.com/OpenIntelWireless) — IntelBluetoothFirmware
- [VoodooI2C](https://github.com/VoodooI2C/VoodooI2C) & all other kext authors

### Disclaimer (DWYOR)
**Do With Your Own Risk.** This EFI is shared as-is for reference. Always back up your important data before making any changes to your system.

### License
Licensed under the [MIT License](../LICENSE).
