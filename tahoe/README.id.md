# Dell Latitude 7420 — macOS Tahoe EFI

[← Kembali ke Ringkasan](../README.id.md) | [English](README.md) | **Bahasa Indonesia**

Folder EFI untuk menjalankan **macOS Tahoe 26.7+** (Darwin 25.x) di laptop **Dell Latitude 7420**. *(Untuk macOS Sequoia 15.8.3, lihat [`sequoia/`](../sequoia/README.id.md).)*

### Spesifikasi Laptop
| Komponen | Detail |
| --- | --- |
| **Laptop** | Dell Latitude 7420 |
| **Prosesor** | Intel Core i5-1145G7 (Generasi ke-11, Tiger Lake) |
| **Grafis** | Intel Iris Xe Graphics |
| **RAM** | 16 GB LPDDR4X |
| **Penyimpanan** | SSD NVMe 256 GB (Intel) |
| **Sistem Operasi** | macOS Tahoe 26.7+ *(teruji di 26.7.4)* |
| **Bootloader** | OpenCore 1.0.8 |

### Status & Fitur di Tahoe
- Layar & akselerasi grafis (Intel Iris Xe via `WhateverXe 0.9.0` — wajib pasang `WhateverXe-Graphics-0.4.6.pkg` di dalam macOS Tahoe 26.7+)
- Wi-Fi & Bluetooth (`ForbiddenItlwm 0.7.0-beta.4` & `BTLEAdvFixup 0.9.13` build Tahoe, `MinKernel 25.0.0`–`MaxKernel 25.99.99`)
- Audio bawaan (`SimpleHDA 1.0.3` — mengembalikan native AppleHDA dengan AppleALC bawaan memakai `alcid=13` & `shda-lang=en`, tanpa root-patch)
- Keyboard, touchpad, dan tombol kecerahan layar (`VoodooPS2Keyboard` menonaktifkan scancode `0x46` / `Fn+S` Scroll Lock lewat `Custom PS2 Map` agar tidak lagi menurunkan kecerahan, sementara tombol kecerahan asli tetap ditangani `BrightnessKeys.kext`)
- Indikator baterai & manajemen daya (`CPUFriendDataProvider.kext` dioptimalkan untuk efisiensi baterai: `LFM = 400 MHz`, `CPUFloor = 600 MHz`, `EPP = 0xA0`, serta flag `-btleadvnodupfilter` dihapus dari `boot-args`)
- Sleep / Wake (S0ix Deep Idle via `S0ixStandby 0.10.8` + `-s0ixd3` — `PC10 = 99%`, `CC7 = 99%`, 0 dark wake di baterai & AC, lid auto-wake native via `SSDT-LID-PRW0.aml`, dan bangun lewat keyboard via `DeepIdleInputWake 1.1.1`)
- Port USB (`USBMap.kext` dengan key `usb-port-type` / `usb-port-number` format Tahoe)

### Catatan Khusus Tahoe & Kekurangan
- **Audio Bawaan ([SimpleHDA](https://github.com/laobamac/SimpleHDA) `1.0.3`):** Apple menghapus `AppleHDA.kext` bawaan di macOS Tahoe. EFI ini memasang `SimpleHDA.kext` (`MinKernel 25.0.0`) yang sudah menyertakan AppleALC bawaan (`alcid=13`, `shda-lang=en`) serta menonaktifkan `AppleALC.kext` eksternal agar suara langsung jalan lewat OpenCore tanpa root-patch. Opsional: pasang `SimpleHDA-HAL-1.0.3.pkg` dari rilis SimpleHDA untuk dukungan HAL penuh, atau tambahkan `-shdavd` di `boot-args` untuk fallback ke backend VoodooHDA bawaan.
- **Upgrade dari Sequoia atau Update Inkremental Tahoe:** Gunakan `EFI/OC/config-upgrade.plist` (sementara rename menjadi `config.plist`) lalu boot 1× **sebelum** menjalankan upgrade/update macOS. Profil ini mematikan sementara `BlueToolFixup`, `BTLEAdvFixup`, `S0ixStandby`, `DeepIdleInputWake`, dan flag `-btleadv*`/`-s0ix*` agar installer tidak gagal. Kembalikan ke `config.plist` penuh setelah masuk desktop Tahoe.
- **Grafis pasca-install:** Setelah masuk desktop macOS Tahoe 26.7+, install ulang `WhateverXe-Graphics-0.4.6.pkg` (atau versi terbaru) lalu restart. Untuk clean install USB, gunakan `AutoPkg-Assets.pkg` + `AutoPkgInstaller 1.0.4` + `-autopkgbeta` + `csr-active-config = 030A0000`.
- **Kext dinonaktifkan di `config.plist` Tahoe:** `AppleALC.kext` *(ditangani ALC bawaan `SimpleHDA.kext`)*, `HoRNDIS.kext`, `Sinetek-rtsx.kext`, `IntelBTPatcher.kext`, `SMCDellSensors.kext`, `SMCSuperIO.kext`, `VoodooPS2Mouse.kext`, dan `VoodooPS2Trackpad.kext`.
- **Sleep / Wake (S0ix Deep Idle):** Teruji berjalan baik di baterai maupun AC menggunakan [S0ixStandby](https://github.com/labrouss/S0ixStandby) (`-s0ixd3 -s0ixwifipm -s0ixhdapm s0ixhdapg=0 -s0ixacnortc`), `SSDT-LID-PRW0.aml` (lid auto-wake native `LID0` lewat EC GPE `0x6E`, `acpi-wake-s0-gpe = 110`), dan `DeepIdleInputWake` (bangun lewat keyboard). Mencapai `PC10 = 99%` / `CC7 = 99%` tanpa mematikan SD Card Reader Realtek di BIOS (aman untuk dual-boot Windows). Selalu cabut monitor eksternal sebelum masuk mode tidur. Lihat pengaturan & alternatif di bawah.
- **Perbaikan Garis Hijau / Kebiruan di Layar Login Awal (`WhateverXe-Graphics 0.4.6`):** Di Tahoe, `DefaultDesktop.heic` (HEVC 4:4:4) menghasilkan artefak garis hijau di Metal. Walau wallpaper sudah diganti, `wallpaperexportd` menyimpan `/var/db/Wallpapers/<UUID>/Wallpaper.png` dengan permission `0600` di dalam folder `0700` sehingga `SecurityAgent` (`euid=92`) gagal membacanya saat layar login awal boot dan jatuh kembali ke `DefaultDesktop.heic`. Solusinya: ubah permission agar bisa dibaca (`sudo chmod 755 /var/db/Wallpapers /var/db/Wallpapers/<UUID> && sudo chmod 644 /var/db/Wallpapers/<UUID>/Wallpaper.png`), dan opsional otomatisasi lewat root `LaunchDaemon` (`WatchPaths` pada `/var/db/Wallpapers`).
- **Layanan Apple (iCloud, Handoff, AirDrop, iMessage, FaceTime, dll.):** Belum dicoba karena tidak memiliki akun Apple.
- **Pembaca Kartu SD (SD Card Reader):** Tidak terbaca di macOS (`Sinetek-rtsx.kext` dinonaktifkan agar S0ix Deep Idle tetap mencapai `PC10` tanpa perlu mematikan SD Reader di BIOS; gunakan card reader USB eksternal sebagai gantinya).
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

### Pengaturan Sleep / Wake (S0ix Deep Idle) & Alternatif
Untuk memakai mode tidur S0ix Deep Idle bersama `S0ixStandby`, jalankan perintah berikut di **Terminal** (mengaktifkan kembali sleep sambil mematikan hibernasi/standby/powernap):
```bash
sudo pmset -a disablesleep 0 lidwake 1 sleep 15 displaysleep 10 hibernatemode 0 standby 0 autopoweroff 0 powernap 0 proximitywake 0 tcpkeepalive 0
```
Setelah restart, pastikan Deep Idle dan lid auto-wake native aktif (`ioreg -rd1 -c IOPMrootDomain | grep DeepIdle` menampilkan `IOPMDeepIdleSupported = Yes`, dan `ioreg -p IOACPIPlane -r -n LID0 -lw0 | grep acpi-wake` menampilkan `acpi-wake-s0-gpe = 110` dari `SSDT-LID-PRW0.aml` yang sudah disertakan). Opsional: pasang `S0ixStandby-0.10.8.pkg` dari [Rilis S0ixStandby](https://github.com/labrouss/S0ixStandby/releases) untuk memantau kedalaman sleep (`PC10` / `CC7`).

Jika masih mengalami freeze atau layar hitam saat bangun, gunakan alternatif menonaktifkan mode tidur sistem sehingga hanya layar saja yang mati saat idle:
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
   -v debug=0x100 keepsyms=1 -vi2c-force-polling -ibtcompatbeta -allow3d -disablegfxfirmware alcid=13 shda-lang=en -wex-tgl-edp-keep -btleadv -s0ixd3 -s0ixwifipm -s0ixhdapm s0ixhdapg=0 -s0ixacnortc -diwnotp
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
    ├── Kexts (31 kext — lihat tabel di bawah)
    ├── Resources
    ├── OpenCore.efi
    ├── config.plist
    ├── config-upgrade.plist
    └── config-recovery.plist
```

### Daftar & Versi Kext
| Kext | Versi |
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
Dirilis di bawah [MIT License](../LICENSE).
