# Dell Latitude 7420 — OpenCore Hackintosh EFI

[English](README.md) | **Bahasa Indonesia**

![About This Mac](assets/Screenshot-01.png)

Konfigurasi EFI OpenCore **1.0.8** untuk menjalankan macOS di laptop **Dell Latitude 7420** (Intel Generasi ke-11 Tiger Lake + Intel Iris Xe). Kedua versi macOS tersedia dalam folder terpisah di branch `main`.

### Daftar Konfigurasi EFI
| Versi macOS | Folder | Status | Ringkasan |
| --- | --- | --- | --- |
| **macOS Tahoe 26.7+** *(teruji di 26.7.4)* | [`tahoe/`](tahoe/README.id.md) | Terbaru | Audio native `SimpleHDA 1.0.3`, `ForbiddenItlwm` & `BTLEAdvFixup` build Tahoe, tuning baterai `CPUFriendDataProvider`, `S0ixStandby` (`PC10`/`CC7` 99%), lid auto-wake native, `config-upgrade.plist` |
| **macOS Sequoia 15.8.3** | [`sequoia/`](sequoia/README.id.md) | Stabil | `AppleALC 1.9.8`, `WhateverXe 0.9.0`, `ForbiddenItlwm 0.7.0-beta.4`, `S0ixStandby 0.10.8`, lid auto-wake native, perbaikan `Fn+S` Scroll Lock |

> Buka folder sesuai versi macOS yang digunakan ([`tahoe/README.id.md`](tahoe/README.id.md) atau [`sequoia/README.id.md`](sequoia/README.id.md)) untuk dokumentasi lengkap, daftar versi kext, perintah sleep/wake, dan catatan pasca-instalasi.

### Spesifikasi Laptop
| Komponen | Detail |
| --- | --- |
| **Laptop** | Dell Latitude 7420 |
| **Prosesor** | Intel Core i5-1145G7 (Generasi ke-11, Tiger Lake) |
| **Grafis** | Intel Iris Xe Graphics |
| **RAM** | 16 GB LPDDR4X |
| **Penyimpanan** | SSD NVMe 256 GB (Intel) |
| **Bootloader** | OpenCore 1.0.8 |

### Struktur Repository
```text
.
├── sequoia/        # EFI & dokumentasi macOS Sequoia 15.8.3
│   ├── EFI/
│   ├── README.md
│   └── README.id.md
├── tahoe/          # EFI & dokumentasi macOS Tahoe 26.7+
│   ├── EFI/
│   ├── README.md
│   └── README.id.md
├── assets/
└── LICENSE
```

### Sebelum Menggunakan / Clone EFI Ini
1. **Pilih folder yang sesuai** (`tahoe/EFI` untuk macOS Tahoe 26.7+ atau `sequoia/EFI` untuk macOS Sequoia 15.8.3).
2. **Buat SMBIOS sendiri** (generate nomor seri, MLB, ROM, dan SystemUUID baru sebelum digunakan).
3. **Buat USB Map sendiri** agar semua port USB di laptop kamu terbaca dengan optimal.

### Pengaturan BIOS yang Disarankan (Dell Latitude 7420)
| Menu | Pengaturan | Nilai |
| --- | --- | --- |
| **Boot Configuration** | Secure Boot | **Disabled** |
| **Storage** | SATA/NVMe Operation | **AHCI/NVMe** *(bukan RAID On)* |
| **Pre-Boot Behavior** | Fastboot | **Minimal** atau **Thorough** |
| **Security** | Intel SGX / Absolute | **Disabled** |
| **Power** | Wake on LAN / WLAN | **Disabled** |
| **Integrated Devices** | Audio, Camera, WLAN, Bluetooth | **Enabled** |

### Terima Kasih
Terima kasih kepada seluruh pengembang dan komunitas Hackintosh yang memungkinkan EFI ini berjalan:
- [Acidanthera](https://github.com/acidanthera) — OpenCore, Lilu, VirtualSMC, AppleALC, dan kext penting lainnya
- [b00t0x](https://github.com/b00t0x/WhateverXe) — WhateverXe
- [retropineaple](https://github.com/retropineaple/ForbiddenItlwm) — ForbiddenItlwm
- [labrouss](https://github.com/labrouss/S0ixStandby) — S0ixStandby & DeepIdleInputWake
- [laobamac](https://github.com/laobamac/SimpleHDA) — SimpleHDA
- [OpenIntelWireless](https://github.com/OpenIntelWireless) — IntelBluetoothFirmware
- [VoodooI2C](https://github.com/VoodooI2C/VoodooI2C) & seluruh pengembang kext lainnya

### Disclaimer (DWYOR)
**DWYOR (Do With Your Own Risk).** EFI ini dibagikan apa adanya sebagai referensi. Segala risiko penggunaan ditanggung sendiri — pastikan selalu backup data penting sebelum mencoba.

### Lisensi
Dirilis di bawah [MIT License](LICENSE).
