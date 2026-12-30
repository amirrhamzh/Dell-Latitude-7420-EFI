# Dell Latitude 7420 — OpenCore Hackintosh EFI

**English** | [Bahasa Indonesia](README.id.md)

![About This Mac](assets/Screenshot-01.png)
![System Information — Hardware Overview](assets/Screenshot-02.png)

Ready-to-reference **OpenCore 1.0.8** EFI configurations for running macOS on a **Dell Latitude 7420** (11th Gen Intel Tiger Lake + Intel Iris Xe Graphics).

Both macOS versions live neatly in separate folders on `main`. You can download them from the [Releases](https://github.com/amirrhamzh/backup-efi/releases/latest) page (`Source code (zip)`).

---

## Which Version Should I Pick?

| macOS Version | Folder | Status | Best For |
| --- | --- | --- | --- |
| **macOS Tahoe 26.7+** *(tested on 26.7.4)* | [`tahoe/`](tahoe/README.md) | **Latest (Recommended)** | Latest macOS with native audio (`SimpleHDA`), full `S0i3.0` deep sleep (~97%), AC sleep freeze fix, and an upgrade-safe config |
| **macOS Sequoia 15.8.5** *(15.8.x)* | [`sequoia/`](sequoia/README.md) | **Stable** | Users staying on macOS 15 with `AppleALC` audio, ControlVault 3 fingerprint support, and all the same `S0i3.0` sleep, battery, and AC sleep freeze fixes |

> Click into [`tahoe/README.md`](tahoe/README.md) or [`sequoia/README.md`](sequoia/README.md) for the step-by-step post-install guide and full technical details.

---

## What Works & What Doesn't (Quick Overview)

| Feature | Status | Plain-English Notes |
| --- | --- | --- |
| **Display & Intel Iris Xe Graphics** | ✅ Working | Full hardware acceleration via `WhateverXe` *(install `WhateverXe-Graphics-0.4.6.pkg` inside macOS)*. Avoid hot-plugging external USB-C/DP monitors. |
| **Wi-Fi & Bluetooth** | ✅ Working | Intel AX201 via `ForbiddenItlwm` & `BTLEAdvFixup`. Some Apple Continuity features (wireless Sidecar, Instant Hotspot, iPhone Mirroring) are not supported. |
| **Audio (Speakers, Mic, Headphone Jack)** | ✅ Working | Native audio via `SimpleHDA` on Tahoe (no root patching) and `AppleALC` on Sequoia. |
| **Keyboard, Touchpad & Brightness Keys** | ✅ Working | Smooth gestures, native brightness keys, and `Fn + S` Scroll Lock fixed so it won't dim the screen. |
| **Sleep / Wake & Battery Life** | ✅ Working | True Modern Standby **`S0i3.0` deep sleep (~97% of `SLP_S0`)** with **automatic wake when opening the lid**, keyboard wake, and **no freeze when sleeping on AC charger**. |
| **Windows Dual-Boot** | ✅ Working | **You do NOT need to disable the SD Card Reader in BIOS** — `S0ixStandby` powers it down automatically in macOS while keeping it working in Windows. |
| **USB Ports** | ✅ Working | Custom USB port map included (with internal `HS08` enabled for Dell ControlVault 3 fingerprint; re-map if your port layout differs). |
| **Fingerprint Reader (ControlVault 3)** | ✅ Working *(Sequoia)* | Broadcom 58200 (`0a5c:5843`) on `HS08` works in user-space via [amirrhamzh/controlvault3-fingerprint](https://github.com/amirrhamzh/controlvault3-fingerprint) (enroll, screen unlock, and sleep/wake sync — no impact on `S0i3.0` sleep). |
| **Built-in SD Card Reader (in macOS)** | ❌ Not working | Intentionally disabled in macOS so the laptop reaches ultra-low-power `S0i3.0` sleep without turning it off in BIOS. Use a USB card reader if needed. |
| **Apple Services (iCloud, iMessage, etc.)** | ⚠️ Untested | Not tested on this machine; generate your own unique SMBIOS before signing in. |

---

## Quick Start Guide (Beginner-Friendly)

New to Hackintosh? Follow these 4 steps in order:

### 1. Set Up Your BIOS (Dell Latitude 7420)
Press **F2** while turning on the laptop to enter BIOS Setup, then apply these settings:

| BIOS Menu | Setting | Recommended Value | Why? |
| --- | --- | --- | --- |
| **Boot Configuration** | Secure Boot | **Disabled** | Required to boot OpenCore |
| **Storage** | SATA/NVMe Operation | **AHCI/NVMe** *(not RAID On)* | macOS cannot see drives in RAID mode |
| **Pre-Boot Behavior** | Fastboot | **Minimal** or **Thorough** | Ensures hardware initializes cleanly |
| **Security** | Intel SGX / Absolute | **Disabled** | Avoids macOS boot & sleep conflicts |
| **Power** | Wake on LAN / WLAN | **Disabled** | Prevents random wake-ups during sleep |
| **Integrated Devices** | Audio, Camera, WLAN, Bluetooth, SD Card | **Enabled** | SD Card can stay **Enabled** for Windows dual-boot |

### 2. Download the Right EFI Folder
- Go to [Releases](https://github.com/amirrhamzh/backup-efi/releases/latest), download **`Source code (zip)`**, extract it, and take the `EFI` folder from **`tahoe/`** *(for macOS Tahoe 26.7+)* or **`sequoia/`** *(for macOS Sequoia 15.8.x)*.

### 3. Generate Your Own Mac Identity (SMBIOS) — Important!
The public `config.plist` uses dummy placeholder serial numbers (`W00000000001`, etc.) for privacy.
- Open `EFI/OC/config.plist` using **OCAuxiliaryTools (OCAT)** or **ProperTree + GenSMBIOS**.
- Under **`PlatformInfo → Generic`**, generate a fresh **`MacBookPro16,2`** identity (`SystemSerialNumber`, `MLB`, `SystemUUID`, and `ROM`).
- *(Recommended)* Create your own `USBMap.kext` if your laptop revision has different USB ports.

### 4. Copy to Your EFI Partition & Follow Post-Install Steps
- Copy the `EFI` folder to your USB installer or SSD's `EFI` partition.
- After reaching the macOS desktop, follow the short post-install checklist in **[`tahoe/README.md`](tahoe/README.md)** or **[`sequoia/README.md`](sequoia/README.md)** (installing `WhateverXe-Graphics-0.4.6.pkg` and enabling `pmset` sleep settings).

---

## Tested Hardware Specifications

| Component | Details |
| --- | --- |
| **Laptop** | Dell Latitude 7420 |
| **CPU** | Intel Core i5-1145G7 (11th Gen, Tiger Lake-LP) |
| **Graphics** | Intel Iris Xe Graphics (`8086:9a49`) |
| **Memory** | 16 GB LPDDR4X |
| **Storage** | 256 GB Intel NVMe SSD |
| **Wi-Fi / Bluetooth** | Intel Wi-Fi 6 AX201 CNVi (`8086:a0f0` / `8087:0026`) |
| **Card Reader** | Realtek RTS525A (`10ec:525a`) |
| **Bootloader** | OpenCore 1.0.8 (`MacBookPro16,2`) |

---

## Repository Structure

```text
.
├── tahoe/          # macOS Tahoe 26.7+ EFI & beginner/technical guides
│   ├── EFI/
│   ├── README.md
│   └── README.id.md
├── sequoia/        # macOS Sequoia 15.8.x EFI & beginner/technical guides
│   ├── EFI/
│   ├── README.md
│   └── README.id.md
├── assets/
└── LICENSE
```

---

## Credits
Huge thanks to the developers and Hackintosh community whose work makes Tiger Lake macOS possible:
- [Acidanthera](https://github.com/acidanthera) — OpenCore, Lilu, VirtualSMC, AppleALC, and core kexts
- [b00t0x](https://github.com/b00t0x/WhateverXe) & [labrouss](https://github.com/labrouss/WhateverXe) — WhateverXe & Tiger Lake S0ix sleep hook (`tgl-s0-csb`)
- [labrouss](https://github.com/labrouss/S0ixStandby) — S0ixStandby & DeepIdleInputWake
- [retropineaple](https://github.com/retropineaple/ForbiddenItlwm) — ForbiddenItlwm & BTLEAdvFixup
- [laobamac](https://github.com/laobamac/SimpleHDA) — SimpleHDA
- [OpenIntelWireless](https://github.com/OpenIntelWireless) — IntelBluetoothFirmware
- [VoodooI2C](https://github.com/VoodooI2C/VoodooI2C) & all other kext authors
- [Amossella](https://github.com/Amossella/controlvault3-fingerprint) & ETH-4711 — ControlVault 3 user-space fingerprint support (`0a5c:5843`)

## Disclaimer (DWYOR)
**Do With Your Own Risk.** This EFI is shared as-is for educational and reference purposes. Always back up your important files before modifying your EFI partition or OS.

## License
Licensed under the [MIT License](LICENSE).
