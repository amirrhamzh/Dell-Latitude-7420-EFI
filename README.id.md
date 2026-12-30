# Dell Latitude 7420 — OpenCore Hackintosh EFI

[English](README.md) | **Bahasa Indonesia**

![About This Mac](assets/Screenshot-01.png)
![Informasi Sistem — Hardware Overview](assets/Screenshot-02.png)

Konfigurasi EFI **OpenCore 1.0.8** untuk menjalankan macOS di laptop **Dell Latitude 7420** (Intel Generasi ke-11 Tiger Lake + Intel Iris Xe Graphics).

Kedua versi macOS tersedia rapi dalam folder terpisah di branch `main`. Kamu bisa mengunduhnya lewat halaman [Releases](https://github.com/amirrhamzh/backup-efi/releases/latest) (`Source code (zip)`).

---

## Pilih Versi macOS yang Mana?

| Versi macOS | Folder | Status | Cocok Untuk |
| --- | --- | --- | --- |
| **macOS Tahoe 26.7+** *(teruji di 26.7.4)* | [`tahoe/`](tahoe/README.id.md) | **Terbaru (Disarankan)** | Pengguna macOS terbaru dengan audio native (`SimpleHDA`), sleep super hemat baterai **`S0i3.0` (~97%)**, bebas freeze saat tidur sambil di-charge, serta profil khusus upgrade |
| **macOS Sequoia 15.8.5** *(15.8.x)* | [`sequoia/`](sequoia/README.id.md) | **Stabil** | Pengguna macOS 15 dengan audio `AppleALC`, dukungan fingerprint ControlVault 3, plus seluruh perbaikan sleep `S0i3.0`, baterai, dan bebas freeze AC yang sama |

> Buka [`tahoe/README.id.md`](tahoe/README.id.md) atau [`sequoia/README.id.md`](sequoia/README.id.md) untuk panduan langkah demi langkah setelah instalasi serta detail teknis lengkapnya.

---

## Ringkasan Fitur (Apa yang Jalan & Kekurangannya)

| Fitur | Status | Penjelasan Singkat |
| --- | --- | --- |
| **Layar & Grafis Intel Iris Xe** | ✅ Berjalan | Akselerasi penuh lewat `WhateverXe` *(wajib pasang `WhateverXe-Graphics-0.4.6.pkg` setelah masuk macOS)*. Hindari cabut-pasang monitor USB-C/DP saat menyala. |
| **Wi-Fi & Bluetooth** | ✅ Berjalan | Intel AX201 lewat `ForbiddenItlwm` & `BTLEAdvFixup`. Beberapa fitur Continuity Apple (Sidecar nirkabel, Instant Hotspot, iPhone Mirroring) belum didukung. |
| **Suara (Speaker, Mic, Jack Audio)** | ✅ Berjalan | Audio native via `SimpleHDA` di Tahoe (tanpa root-patch) dan `AppleALC` di Sequoia. |
| **Keyboard, Touchpad & Tombol Kecerahan** | ✅ Berjalan | Gestur mulus, tombol kecerahan normal, dan bug `Fn + S` yang dulu menurunkan kecerahan layar sudah diperbaiki. |
| **Sleep / Wake & Daya Tahan Baterai** | ✅ Berjalan | Modern Standby **`S0i3.0` (~97% dari `SLP_S0`)** yang sangat hemat baterai, **bangun otomatis saat layar dibuka**, bangun lewat keyboard, dan **tidak lagi freeze saat sleep sambil colok charger**. |
| **Dual-Boot Windows** | ✅ Berjalan | **Tidak perlu mematikan SD Card Reader di BIOS** — `S0ixStandby` otomatis menidurkannya saat di macOS sehingga tetap bisa dipakai normal di Windows. |
| **Port USB** | ✅ Berjalan | Sudah dipetakan lewat `USBMap.kext` (termasuk port internal `HS08` untuk fingerprint Dell ControlVault 3; disarankan buat ulang jika susunan port berbeda). |
| **Sensor Sidik Jari (ControlVault 3)** | ✅ Berjalan *(Sequoia)* | Broadcom 58200 (`0a5c:5843`) di `HS08` berjalan di user-space lewat [amirrhamzh/controlvault3-fingerprint](https://github.com/amirrhamzh/controlvault3-fingerprint) (enroll, unlock layar, sinkronisasi sleep/wake — tidak mengganggu sleep `S0i3.0`). |
| **Slot SD Card Bawaan (di macOS)** | ❌ Tidak terbaca | Sengaja dinonaktifkan di macOS agar sleep bisa masuk mode paling hemat daya (`S0i3.0`) tanpa mematikannya di BIOS. Gunakan card reader USB eksternal bila perlu. |
| **Layanan Apple (iCloud, iMessage, dll.)** | ⚠️ Belum dicoba | Belum diuji di laptop ini; pastikan membuat identitas Mac (SMBIOS) baru sebelum login akun Apple. |

---

## Panduan Singkat untuk Pemula

Baru pertama kali mencoba Hackintosh? Ikuti 4 langkah berurutan ini:

### 1. Atur BIOS Laptop (Dell Latitude 7420)
Tekan tombol **F2** saat laptop baru menyala untuk masuk menu BIOS, lalu sesuaikan pengaturan berikut:

| Menu BIOS | Pengaturan | Nilai Disarankan | Alasan |
| --- | --- | --- | --- |
| **Boot Configuration** | Secure Boot | **Disabled** | Wajib mati agar OpenCore bisa berjalan |
| **Storage** | SATA/NVMe Operation | **AHCI/NVMe** *(bukan RAID On)* | macOS tidak bisa membaca SSD pada mode RAID |
| **Pre-Boot Behavior** | Fastboot | **Minimal** atau **Thorough** | Memastikan semua perangkat terdeteksi rapi |
| **Security** | Intel SGX / Absolute | **Disabled** | Menghindari konflik saat boot & sleep |
| **Power** | Wake on LAN / WLAN | **Disabled** | Mencegah laptop bangun sendiri saat sleep |
| **Integrated Devices** | Audio, Camera, WLAN, Bluetooth, SD Card | **Enabled** | SD Card boleh tetap **Enabled** untuk dual-boot Windows |

### 2. Unduh Folder EFI yang Sesuai
- Buka halaman [Releases](https://github.com/amirrhamzh/backup-efi/releases/latest), unduh **`Source code (zip)`**, ekstrak, lalu ambil folder `EFI` di dalam **`tahoe/`** *(untuk macOS Tahoe 26.7+)* atau **`sequoia/`** *(untuk macOS Sequoia 15.8.x)*.

### 3. Buat Identitas Mac Sendiri (SMBIOS) — Wajib!
File `config.plist` di repo publik memakai nomor seri contoh (`W00000000001`, dst.) demi privasi.
- Buka `EFI/OC/config.plist` menggunakan **OCAuxiliaryTools (OCAT)** atau **ProperTree + GenSMBIOS**.
- Di bagian **`PlatformInfo → Generic`**, generate identitas baru untuk model **`MacBookPro16,2`** (`SystemSerialNumber`, `MLB`, `SystemUUID`, dan `ROM`).
- *(Disarankan)* Buat `USBMap.kext` sendiri agar seluruh port USB di laptopmu terbaca sempurna.

### 4. Salin ke Partisi EFI & Ikuti Langkah Setelah Instalasi
- Salin folder `EFI` ke partisi `EFI` flashdisk installer atau SSD laptopmu.
- Setelah berhasil masuk desktop macOS, ikuti daftar singkat di **[`tahoe/README.id.md`](tahoe/README.id.md)** atau **[`sequoia/README.id.md`](sequoia/README.id.md)** (memasang `WhateverXe-Graphics-0.4.6.pkg` dan menjalankan perintah pengaturan sleep `pmset`).

---

## Spesifikasi Laptop yang Diuji

| Komponen | Detail |
| --- | --- |
| **Laptop** | Dell Latitude 7420 |
| **Prosesor** | Intel Core i5-1145G7 (Generasi ke-11, Tiger Lake-LP) |
| **Grafis** | Intel Iris Xe Graphics (`8086:9a49`) |
| **RAM** | 16 GB LPDDR4X |
| **Penyimpanan** | SSD NVMe 256 GB (Intel) |
| **Wi-Fi / Bluetooth** | Intel Wi-Fi 6 AX201 CNVi (`8086:a0f0` / `8087:0026`) |
| **Card Reader** | Realtek RTS525A (`10ec:525a`) |
| **Bootloader** | OpenCore 1.0.8 (`MacBookPro16,2`) |

---

## Struktur Repository

```text
.
├── tahoe/          # EFI & panduan macOS Tahoe 26.7+
│   ├── EFI/
│   ├── README.md
│   └── README.id.md
├── sequoia/        # EFI & panduan macOS Sequoia 15.8.x
│   ├── EFI/
│   ├── README.md
│   └── README.id.md
├── assets/
└── LICENSE
```

---

## Terima Kasih
Terima kasih kepada seluruh pengembang dan komunitas Hackintosh yang memungkinkan macOS berjalan mulus di laptop Intel Generasi ke-11:
- [Acidanthera](https://github.com/acidanthera) — OpenCore, Lilu, VirtualSMC, AppleALC, dan kext inti lainnya
- [b00t0x](https://github.com/b00t0x/WhateverXe) & [labrouss](https://github.com/labrouss/WhateverXe) — WhateverXe & patch sleep Tiger Lake (`tgl-s0-csb`)
- [labrouss](https://github.com/labrouss/S0ixStandby) — S0ixStandby & DeepIdleInputWake
- [retropineaple](https://github.com/retropineaple/ForbiddenItlwm) — ForbiddenItlwm & BTLEAdvFixup
- [laobamac](https://github.com/laobamac/SimpleHDA) — SimpleHDA
- [OpenIntelWireless](https://github.com/OpenIntelWireless) — IntelBluetoothFirmware
- [VoodooI2C](https://github.com/VoodooI2C/VoodooI2C) & seluruh pengembang kext lainnya
- [Amossella](https://github.com/Amossella/controlvault3-fingerprint) & ETH-4711 — Dukungan fingerprint ControlVault 3 (`0a5c:5843`) di user-space

## Disclaimer (DWYOR)
**DWYOR (Do With Your Own Risk).** EFI ini dibagikan apa adanya sebagai referensi. Selalu backup data penting sebelum mengubah partisi EFI atau sistem operasi kamu.

## Lisensi
Dirilis di bawah [MIT License](LICENSE).
