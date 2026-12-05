# Dell Latitude 7420 — macOS Sequoia EFI

**English** | [Bahasa Indonesia](README.id.md)

![About This Mac](assets/Screenshot-01.png)

EFI configuration for running **macOS Sequoia 15.8.3** on a **Dell Latitude 7420** laptop.

### Laptop Specifications
| Component | Details |
| --- | --- |
| **Laptop** | Dell Latitude 7420 |
| **Processor** | Intel Core i5-1145G7 (11th Gen, Tiger Lake) |
| **Graphics** | Intel Iris Xe Graphics (1536 MB) |
| **Memory** | 16 GB LPDDR4X (3733 MHz) |
| **Storage** | 256 GB Intel NVMe SSD |
| **Operating System** | macOS Sequoia 15.8.3 |

### What Works
- Display & graphics acceleration (Intel Iris Xe)
- Wi-Fi & Bluetooth
- Built-in speakers & microphone
- Keyboard, touchpad, and brightness keys
- Battery indicator & power management
- USB ports

### Limitations & Untested Features
- **Sleep / Wake:** Does not work properly (the laptop may freeze, show a black screen, or restart when waking up). See the workaround below.
- **Apple Services (iCloud, Handoff, AirDrop, iMessage, FaceTime, etc.):** Not tested yet because I don't have an Apple account.
- **SD Card Reader:** Not tested yet.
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

### Sleep / Wake Workaround
To avoid crashes or black screens, disable system sleep and let only the display turn off when idle. Open **Terminal** and run:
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
