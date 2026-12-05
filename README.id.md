# Dell Latitude 7420 — macOS Sequoia EFI

[English](README.md) | **Bahasa Indonesia**

![About This Mac](assets/Screenshot-01.png)

Folder EFI untuk menjalankan **macOS Sequoia 15.8.3** di laptop **Dell Latitude 7420**.

### Spesifikasi Laptop
| Komponen | Detail |
| --- | --- |
| **Laptop** | Dell Latitude 7420 |
| **Prosesor** | Intel Core i5-1145G7 (Generasi ke-11, Tiger Lake) |
| **Grafis** | Intel Iris Xe Graphics (1536 MB) |
| **RAM** | 16 GB LPDDR4X (3733 MHz) |
| **Penyimpanan** | SSD NVMe 256 GB (Intel) |
| **Sistem Operasi** | macOS Sequoia 15.8.3 |
| **Bootloader** | OpenCore 1.0.8 |

### Yang Sudah Berjalan
- Layar & tampilan grafis (Intel Iris Xe)
- Wi-Fi & Bluetooth
- Speaker & mikrofon bawaan
- Keyboard, touchpad, dan tombol kecerahan layar
- Indikator baterai & manajemen daya
- Port USB

### Kekurangan & Belum Dicoba
- **Sleep / Wake (Mode Tidur):** Belum berjalan dengan baik (laptop bisa freeze, layar hitam, atau restart saat dibangunkan). Lihat cara mengatasinya di bawah.
- **Layanan Apple (iCloud, Handoff, AirDrop, iMessage, FaceTime, dll.):** Belum dicoba karena tidak memiliki akun Apple.
- **Pembaca Kartu SD (SD Card Reader):** Belum dicoba.
- **Grafis ([WhateverXe](https://github.com/b00t0x/WhateverXe) — Intel Iris Xe):**
  - Mencabut dan memasang ulang monitor eksternal lewat DisplayPort atau USB-C bisa menyebabkan layar hitam atau sistem macet (*freeze*).
  - Beberapa proses konversi gambar bisa membuat aplikasi tiba-tiba tertutup (*crash*).
  - Beban grafis berat atau pemutaran beberapa video sekaligus (termasuk pratinjau video di App Store) kadang bisa membuat tampilan macet.
- **Wi-Fi & Fitur Nirkabel Apple ([ForbiddenItlwm](https://github.com/retropineaple/ForbiddenItlwm)):**
  - **Sidecar & Universal Control lewat Wi-Fi** belum didukung (Sidecar lewat kabel USB tetap bisa dipakai).
  - **Berbagi Koneksi Internet (Internet Sharing) lewat Wi-Fi** belum didukung (berbagi lewat USB atau Bluetooth tetap bisa).
  - **Instant Hotspot & iPhone Mirroring** belum didukung.
  - **AirDrop** (belum dicoba di sini) kadang perlu dicoba ulang di percobaan pertama atau kecepatannya lebih lambat tergantung jaringan Wi-Fi setempat.
  - Sangat bergantung pada versi macOS tertentu — **jangan** memasang patch Wi-Fi dari OCLP bersamaan dengan EFI ini.

### Cara Mengatasi Bug Sleep / Wake
Agar laptop tidak freeze atau layar hitam, nonaktifkan mode tidur sistem dan biarkan hanya layarnya saja yang mati saat tidak dipakai. Buka **Terminal**, lalu jalankan perintah berikut:
```bash
sudo pmset -a disablesleep 1
sudo pmset -a sleep 0 standby 0 hibernatemode 0 powernap 0 proximitywake 0 tcpkeepalive 0
sudo pmset -a displaysleep 10
```
*(Angka `10` adalah waktu dalam menit sebelum layar mati otomatis dan bisa diubah sesuai selera. Jika laptop tidak dipakai dalam waktu lama, sebaiknya langsung **Shut Down** saja daripada ditutup dalam mode sleep.)*

### Sebelum Menggunakan / Clone EFI Ini
Jika kamu ingin memakai atau meng-clone EFI ini, pastikan untuk melakukan 2 hal berikut terlebih dahulu:
1. **Buat SMBIOS sendiri** (generate nomor seri baru sebelum digunakan).
2. **Buat USB Map sendiri** agar semua port USB di laptop kamu terbaca dengan optimal.

### Pengaturan BIOS yang Disarankan (Dell Latitude 7420)
| Menu | Pengaturan | Nilai |
| --- | --- | --- |
| **Boot Configuration** | Secure Boot | **Disabled** |
| **Storage** | SATA/NVMe Operation | **AHCI/NVMe** *(bukan RAID On)* |
| **Pre-Boot Behavior** | Fastboot | **Minimal** atau **Thorough** |
| **Security** | Intel SGX / Absolute | **Disabled** |
| **Power** | Wake on LAN / WLAN | **Disabled** |
| **Integrated Devices** | Audio, Camera, WLAN, Bluetooth | **Enabled** |

### Mengaktifkan Mode Verbose & Debug
Tampilan teks boot (*verbose*) dan pencatatan log debug OpenCore sengaja dimatikan di EFI ini agar proses menyala terlihat bersih. Jika mengalami kendala saat boot dan ingin menampilkan pesan error atau menyimpan log, ubah `EFI/OC/config.plist`:

1. **Menampilkan teks proses boot (Verbose Mode):** tambahkan `-v` di `NVRAM → Add → 7C436110-AB2A-4BBB-A880-FE41995C9F82 → boot-args`:
   ```text
   -v debug=0x100 keepsyms=1 -vi2c-force-polling -ibtcompatbeta -allow3d -disablegfxfirmware alcid=13 -wex-tgl-edp-keep -btleadv -btleadvnodupfilter
   ```
2. **Menyimpan file log debug OpenCore ke partisi EFI:** ubah nilai berikut di bagian `Misc → Debug`:
   ```text
   AppleDebug : True
   ApplePanic : True
   Target     : 67
   ```

### Struktur Folder EFI
```text
EFI
├── BOOT
│   └── BOOTx64.efi
└── OC
    ├── ACPI
    │   ├── SSDT-ALS0.aml
    │   ├── SSDT-EC.aml
    │   ├── SSDT-GPI0.aml
    │   ├── SSDT-MCHC.aml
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
    ├── Kexts (28 kext — lihat tabel di bawah)
    ├── Resources
    ├── OpenCore.efi
    └── config.plist
```

### Daftar & Versi Kext
| Kext | Versi |
| --- | --- |
| `AMFIAnchor.kext` | 0.1.2 |
| `AMFIAnchorInjector.kext` | 1.0.0 |
| `AppleALC.kext` | 1.9.8 |
| `BTLEAdvFixup.kext` | 0.9.11 |
| `BlueToolFixup.kext` | 2.7.3 |
| `BrightnessKeys.kext` | 1.0.4 |
| `CPUFriend.kext` | 1.3.0 |
| `CPUFriendDataProvider.kext` | 1.0.1 |
| `ForbiddenItlwm.kext` | 0.7.0 |
| `HoRNDIS.kext` | 9.2 |
| `IntelBTPatcher.kext` | 2.5.0 |
| `IntelBluetoothFirmware.kext` | 2.5.0 |
| `Lilu.kext` | 1.7.2 |
| `NVMeFix.kext` | 1.1.4 |
| `RestrictEvents.kext` | 1.1.7 |
| `SMCBatteryManager.kext` | 1.3.9 |
| `SMCDellSensors.kext` | 1.3.9 |
| `SMCLightSensor.kext` | 1.3.9 |
| `SMCProcessor.kext` | 1.3.9 |
| `SMCSuperIO.kext` | 1.3.9 |
| `Sinetek-rtsx.kext` | 9.0.0 |
| `USBMap.kext` | 1.0 |
| `VirtualSMC.kext` | 1.3.9 |
| `VoodooI2C.kext` | 2.9.1 |
| `VoodooI2CHID.kext` | 1.0 |
| `VoodooPS2Controller.kext` | 2.3.8 |
| `WhateverXe.kext` | 0.8.7 |
| `XHCI-unsupported.kext` | 0.9.2 |

### Terima Kasih
Terima kasih kepada seluruh pengembang dan komunitas Hackintosh yang memungkinkan EFI ini berjalan:
- [Acidanthera](https://github.com/acidanthera) — OpenCore, Lilu, VirtualSMC, AppleALC, dan kext penting lainnya
- [b00t0x](https://github.com/b00t0x/WhateverXe) — WhateverXe
- [retropineaple](https://github.com/retropineaple/ForbiddenItlwm) — ForbiddenItlwm
- [OpenIntelWireless](https://github.com/OpenIntelWireless) — IntelBluetoothFirmware
- [VoodooI2C](https://github.com/VoodooI2C/VoodooI2C) & seluruh pengembang kext lainnya

### Disclaimer (DWYOR)
**DWYOR (Do With Your Own Risk).** EFI ini dibagikan apa adanya sebagai referensi. Segala risiko penggunaan ditanggung sendiri — pastikan selalu backup data penting sebelum mencoba.

### Lisensi
Dirilis di bawah [MIT License](LICENSE).
