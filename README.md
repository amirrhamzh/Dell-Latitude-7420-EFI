# Dell Latitude 7420 — OpenCore Hackintosh EFI

**English** | [Bahasa Indonesia](README.id.md)

![About This Mac](assets/Screenshot-01.png)

OpenCore **1.0.8** EFI configurations for running macOS on a **Dell Latitude 7420** (11th Gen Intel Tiger Lake + Intel Iris Xe). Both macOS versions live in separate folders on `main`.

### Available EFI Configurations
| macOS Version | Folder | Status | Highlights |
| --- | --- | --- | --- |
| **macOS Tahoe 26.7+** *(tested on 26.7.4)* | [`tahoe/`](tahoe/README.md) | Latest | `SimpleHDA 1.0.3` native audio, `ForbiddenItlwm` & `BTLEAdvFixup` Tahoe builds, battery-tuned `CPUFriendDataProvider`, `S0ixStandby` (`PC10`/`CC7` 99%), native lid auto-wake, `config-upgrade.plist` |
| **macOS Sequoia 15.8.3** | [`sequoia/`](sequoia/README.md) | Stable | `AppleALC 1.9.8`, `WhateverXe 0.9.0`, `ForbiddenItlwm 0.7.0-beta.4`, `S0ixStandby 0.10.8`, native lid auto-wake, `Fn+S` Scroll Lock fix |

> Open the folder matching your macOS version ([`tahoe/README.md`](tahoe/README.md) or [`sequoia/README.md`](sequoia/README.md)) for full documentation, kext versions, sleep/wake commands, and post-install notes.

### Laptop Specifications
| Component | Details |
| --- | --- |
| **Laptop** | Dell Latitude 7420 |
| **Processor** | Intel Core i5-1145G7 (11th Gen, Tiger Lake) |
| **Graphics** | Intel Iris Xe Graphics |
| **Memory** | 16 GB LPDDR4X |
| **Storage** | 256 GB Intel NVMe SSD |
| **Bootloader** | OpenCore 1.0.8 |

### Repository Structure
```text
.
├── sequoia/        # macOS Sequoia 15.8.3 EFI & documentation
│   ├── EFI/
│   ├── README.md
│   └── README.id.md
├── tahoe/          # macOS Tahoe 26.7+ EFI & documentation
│   ├── EFI/
│   ├── README.md
│   └── README.id.md
├── assets/
└── LICENSE
```

### Before Using / Cloning This EFI
1. **Pick the right folder** (`tahoe/EFI` for macOS Tahoe 26.7+ or `sequoia/EFI` for macOS Sequoia 15.8.3).
2. **Generate your own SMBIOS** (create your own serial number, MLB, ROM, and SystemUUID before booting).
3. **Create your own USB Map** so all USB ports on your laptop work properly.

### Recommended BIOS Settings (Dell Latitude 7420)
| Section | Setting | Value |
| --- | --- | --- |
| **Boot Configuration** | Secure Boot | **Disabled** |
| **Storage** | SATA/NVMe Operation | **AHCI/NVMe** *(not RAID On)* |
| **Pre-Boot Behavior** | Fastboot | **Minimal** or **Thorough** |
| **Security** | Intel SGX / Absolute | **Disabled** |
| **Power** | Wake on LAN / WLAN | **Disabled** |
| **Integrated Devices** | Audio, Camera, WLAN, Bluetooth | **Enabled** |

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
Licensed under the [MIT License](LICENSE).
