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
- **11th Gen Intel Graphics (Iris Xe):** Support on macOS is still experimental, so heavy graphics apps or protected HD video playback (such as streaming in Safari) may not work flawlessly.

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
