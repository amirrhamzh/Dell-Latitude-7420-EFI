# Dell Latitude 7420 — macOS Tahoe 26.7+ EFI

[← Kembali ke Ringkasan](../README.id.md) | [English](README.md) | **Bahasa Indonesia**

EFI **OpenCore 1.0.8** untuk menjalankan **macOS Tahoe 26.7+** *(teruji di `26.7.4`)* di laptop **Dell Latitude 7420** (Intel Core i5-1145G7, Intel Iris Xe Graphics).
*(Mencari versi macOS Sequoia 15.8.3? Lihat [`sequoia/`](../sequoia/README.id.md).)*

---

## Apa Saja yang Sudah Berjalan Mulus?

- **Grafis Intel Iris Xe:** Akselerasi penuh lewat `WhateverXe 0.8.7 (tgl-s0-csb)` *(sudah termasuk patch sleep Tiger Lake yang mengatasi freeze saat tidur sambil di-charge)*.
- **Sleep Super Hemat Baterai (`S0i3.0`) & Bangun Instan:**
  - Teruji masuk **`SLP_S0` 98,1%** dengan **`S0i3.0` 97,0%** (`PC10 = 99%`, `CC7 = 99%`) lewat `S0ixStandby 0.10.15`.
  - **Otomatis bangun saat layar dibuka** (`SSDT-LID-PRW0.aml`) dan bisa **dibangunkan lewat keyboard** (`DeepIdleInputWake 1.1.1`).
  - **Bebas freeze saat tidur sambil colok charger** (`WhateverXe tgl-s0-csb` + `-wex-tgl-s0-csb-resync -nodisplaysleepDC6`).
  - **Aman untuk dual-boot Windows:** Tidak perlu mematikan SD Card Reader di BIOS — `-s0ixrtsxpm` otomatis menidurkan chip Realtek RTS525A saat di macOS sehingga tetap aktif normal di Windows.
- **Suara Native Tanpa Root-Patch:** Speaker, mikrofon, dan jack audio langsung jalan lewat `SimpleHDA 1.0.3` *(Apple menghapus `AppleHDA` di Tahoe; `SimpleHDA` mengembalikannya dengan bersih lewat OpenCore)*.
- **Wi-Fi & Bluetooth:** Intel AX201 lewat `ForbiddenItlwm 0.8.0-alpha.2` & `BTLEAdvFixup 0.9.15` (build Tahoe).
- **Optimasi Baterai & Suhu:** `CPUFriendDataProvider.kext` sudah dituning agar irit daya dan adem (`LFM = 400 MHz`, `CPUFloor = 600 MHz`, `EPP = 0xA0`).
- **Keyboard & Touchpad:** Gestur mulus, tombol kecerahan layar normal, dan tombol `Fn + S` (Scroll Lock) sudah diperbaiki agar tidak lagi menurunkan kecerahan layar.

---

## Panduan Wajib Setelah Berhasil Masuk Desktop Tahoe

### Langkah 1: Pasang Paket Driver Grafis Intel Iris Xe
Begitu pertama kali masuk desktop macOS Tahoe, pasang **`WhateverXe-Graphics-0.4.6.pkg`** (dari rilis WhateverXe) lalu **Restart**. Tanpa paket ini, tampilan akan terasa patah-patah karena akselerasi grafis belum aktif.
> *(Untuk clean install baru dari USB, gunakan juga `AutoPkg-Assets.pkg`, `AutoPkgInstaller 1.0.4`, `-autopkgbeta`, dan `csr-active-config = 030A0000`.)*

### Langkah 2: Aktifkan Mode Sleep Hemat Baterai (`S0i3.0`)
Buka aplikasi **Terminal**, jalankan satu perintah di bawah ini, lalu **Shut Down** laptop dan nyalakan kembali:
```bash
sudo pmset -a disablesleep 0 lidwake 1 sleep 15 displaysleep 10 hibernatemode 0 standby 0 autopoweroff 0 powernap 0 proximitywake 0 tcpkeepalive 0
```
- **Kenapa disarankan Shut Down sekali?** Agar sensor hub (`ISH`) mulai dari kondisi bersih sehingga sleep bisa turun penuh ke mode paling hemat **`S0i3.0`** *(sekitar 4 menit setelah laptop menyala, `S0ixStandby` otomatis mengaktifkan `S0i3.0` untuk semua sleep berikutnya)*.
- *(Opsional)* Kamu bisa memasang aplikasi menu bar `S0ixStandby` dari [Rilis S0ixStandby](https://github.com/labrouss/S0ixStandby/releases) untuk memantau status sleep.

### Langkah 3: *(Opsional)* Hilangkan Garis Hijau di Layar Login Pertama
Di Tahoe, wallpaper bawaan Apple (format HEVC) kadang menimbulkan garis hijau di layar login pertama sebelum masuk akun (begitu sudah login lalu layar dikunci, garisnya hilang).
1. Ganti wallpaper lewat **System Settings → Wallpaper** menggunakan gambar biasa (PNG/JPG).
2. Jalankan perintah berikut di **Terminal** agar layar login awal diizinkan membaca wallpaper pilihanmu:
```bash
sudo chmod 755 /var/db/Wallpapers /var/db/Wallpapers/* && sudo chmod 644 /var/db/Wallpapers/*/Wallpaper.png
```
*(Kalau nanti ganti wallpaper lagi, jalankan ulang perintah ini — atau buat otomasi `LaunchDaemon` untuk memantau `/var/db/Wallpapers`.)*

### Langkah 4: Cara Aman Upgrade atau Update macOS Tahoe
Sebelum melakukan upgrade (Sequoia → Tahoe) atau update versi kecil Tahoe:
1. Backup sementara `EFI/OC/config.plist`, lalu ganti nama **`EFI/OC/config-upgrade.plist`** menjadi `config.plist`.
2. Boot sekali dengan profil tersebut lalu jalankan installer/update macOS (profil ini mematikan sementara kext Bluetooth & sleep agar proses update tidak gagal).
3. Setelah selesai dan masuk desktop, kembalikan `config.plist` utama lalu pasang ulang `WhateverXe-Graphics-0.4.6.pkg` bila diperlukan.

---

## Yang Perlu Diketahui (Kekurangan)

- **Slot SD Card Bawaan (`Realtek RTS525A`):** Sengaja dinonaktifkan di macOS agar laptop bisa masuk mode tidur paling hemat baterai (`S0i3.0`) tanpa harus mematikannya di BIOS untuk Windows. Gunakan card reader USB eksternal jika butuh membaca SD Card di macOS.
- **Monitor Eksternal (USB-C / DisplayPort):** Selalu cabut monitor eksternal sebelum menidurkan laptop; mencabut/memasang ulang monitor saat menyala di `WhateverXe` bisa menyebabkan layar hitam atau hang.
- **Beban Grafis Berat / Pratinjau Video:** Memutar beberapa video sekaligus atau konversi gambar tertentu sesekali bisa membuat tampilan macet.
- **Fitur Nirkabel Continuity Apple (`ForbiddenItlwm`):** Sidecar lewat Wi-Fi *(pakai kabel USB tetap bisa)*, Universal Control, Berbagi Internet lewat Wi-Fi *(USB/Bluetooth tetap bisa)*, Instant Hotspot, dan iPhone Mirroring belum didukung. **Jangan** gabungkan patch Wi-Fi OCLP dengan EFI ini.
- **Layanan Apple (iCloud, iMessage, FaceTime, AirDrop):** Belum diuji di laptop ini — selalu buat identitas Mac (`MacBookPro16,2`) unik sendiri sebelum login akun Apple.

---

## Pemecahan Masalah & Alternatif

<details>
<summary><strong>Klik untuk buka: Cek status S0i3.0, alternatif matikan sleep, dan aktifkan teks boot (Verbose) / Debug Log</strong></summary>

### 1. Memastikan Sleep `S0i3.0` & Lid Auto-Wake Aktif
Jalankan di **Terminal** setelah sleep ~2 menit (minimal 5 menit sesudah menyala dari kondisi mati):
```bash
# Cek Deep Idle aktif (harus tampil IOPMDeepIdleSupported = Yes)
ioreg -rd1 -c IOPMrootDomain | grep DeepIdle

# Cek lid auto-wake aktif (harus tampil acpi-wake-s0-gpe = 110)
ioreg -p IOACPIPlane -r -n LID0 -lw0 | grep acpi-wake

# Cek status RTS525A, ISH, dan kedalaman S0i3.0
ioreg -rd1 -c S0ixStandby -w0 | grep -E 'RTS525A|ISH PCI|Last LPM|Last residency|Last halt C-state'
```

### 2. Alternatif Jika Ingin Mematikan Sleep Sistem (Layar Saja yang Mati)
Jika laptopmu masih bermasalah saat bangun tidur, jalankan perintah ini agar hanya layar yang mati saat idle:
```bash
sudo pmset -a disablesleep 1 sleep 0 standby 0 hibernatemode 0 powernap 0 proximitywake 0 tcpkeepalive 0 displaysleep 10
```

### 3. Mengaktifkan Teks Boot (`-v`) & Log Debug OpenCore
Teks proses boot (*verbose*) dan log debug sengaja dimatikan agar tampilan menyala bersih seperti Mac asli. Jika mengalami kendala boot, edit `EFI/OC/config.plist`:
- **Tampilkan teks boot:** tambahkan `-v` pada `NVRAM → Add → 7C436110-AB2A-4BBB-A880-FE41995C9F82 → boot-args`.
- **Simpan file log ke partisi EFI:** pada `Misc → Debug`, ubah `AppleDebug = True`, `ApplePanic = True`, dan `Target = 67`.

</details>

---

## Referensi Teknis (Struktur EFI, Boot-Args & Daftar Kext)

<details>
<summary><strong>Klik untuk buka: Daftar lengkap boot-args, struktur folder EFI, dan 31 versi kext</strong></summary>

### `boot-args` Aktif
```text
debug=0x100 keepsyms=1 -vi2c-force-polling -ibtcompatbeta -allow3d -disablegfxfirmware alcid=13 shda-lang=en -wex-tgl-edp-keep -wex-tgl-s0-csb-resync -nodisplaysleepDC6 -btleadv -s0ixd3 -s0ixrtsxpm -s0ixwifipm -s0ixhdapm s0ixhdapg=0 -s0ixishpm s0ixishdelay=240 -s0ixacnortc -diwnotp
```

### Kext yang Dinonaktifkan di `config.plist`
`AppleALC.kext` *(sudah ditangani `SimpleHDA.kext`)*, `HoRNDIS.kext`, `Sinetek-rtsx.kext`, `IntelBTPatcher.kext`, `SMCDellSensors.kext`, `SMCSuperIO.kext`, `VoodooPS2Mouse.kext`, dan `VoodooPS2Trackpad.kext`.

### Struktur Folder EFI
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
    │   ├── SSDT-USB-Reset.aml
    │   ├── SSDT-USBX.aml
    │   └── SSDT-XOSI.aml
    ├── Drivers (HfsPlus, OpenCanopy, OpenRuntime, ResetNvramEntry)
    ├── Kexts (31 kext — lihat tabel di bawah)
    ├── Resources
    ├── OpenCore.efi
    ├── config.plist
    ├── config-upgrade.plist
    └── config-recovery.plist
```

### Daftar & Versi Kext
| Kext | Versi | Keterangan |
| --- | --- | --- |
| `AMFIAnchor.kext` | 0.1.2 | Dukungan grafis Tahoe |
| `AMFIAnchorInjector.kext` | 1.0.0 | Dukungan grafis Tahoe |
| `AppleALC.kext` | 1.9.8 | Nonaktif (digantikan `SimpleHDA`) |
| `BTLEAdvFixup.kext` | 0.9.15 | Build Tahoe (`25.0.0`–`25.99.99`) |
| `BlueToolFixup.kext` | 2.7.3 | Perbaikan Bluetooth |
| `BrightnessKeys.kext` | 1.0.4 | Tombol kecerahan layar |
| `CPUFriend.kext` | 1.3.0 | Manajemen daya prosesor |
| `CPUFriendDataProvider.kext` | 1.0.1 | Profil irit baterai (`LFM 400`, `Floor 600`, `EPP 0xA0`) |
| `DeepIdleInputWake.kext` | 1.1.1 | Bangun sleep lewat keyboard |
| `ForbiddenItlwm.kext` | 0.8.0-alpha.2 | Build Tahoe (`25.0.0`–`25.99.99`) |
| `HoRNDIS.kext` | 9.2 | Nonaktif |
| `IntelBTPatcher.kext` | 2.5.0 | Nonaktif |
| `IntelBluetoothFirmware.kext` | 2.5.0 | Firmware Bluetooth Intel AX201 |
| `Lilu.kext` | 1.7.2 | Patcher inti |
| `NVMeFix.kext` | 1.1.4 | Manajemen daya SSD NVMe |
| `RestrictEvents.kext` | 1.1.7 | Kompatibilitas sistem |
| `S0ixStandby.kext` | 0.10.15 *(upstream, incl. RTS525A PR #32)* | Modern Standby `S0i3.0` + fix RTS525A BAR1 |
| `SMCBatteryManager.kext` | 1.3.9 | Pembacaan baterai |
| `SMCDellSensors.kext` | 1.3.9 | Nonaktif |
| `SMCLightSensor.kext` | 1.3.9 | Sensor cahaya |
| `SMCProcessor.kext` | 1.3.9 | Sensor suhu CPU |
| `SMCSuperIO.kext` | 1.3.9 | Nonaktif |
| `SimpleHDA.kext` | 1.0.3 | Audio native Tahoe (`alcid=13`, `shda-lang=en`) |
| `Sinetek-rtsx.kext` | 9.0.0 | Nonaktif (menjaga sleep `S0i3.0`) |
| `USBMap.kext` | 1.0 | Pemetaan port USB format Tahoe |
| `VirtualSMC.kext` | 1.3.9 | Emulator SMC |
| `VoodooI2C.kext` | 2.9.1 | Kontroler touchpad I2C |
| `VoodooI2CHID.kext` | 1.0 | Touchpad presisi |
| `VoodooPS2Controller.kext` | 2.3.8 | Keyboard (fix `Fn+S` Scroll Lock `46=0`) |
| `WhateverXe.kext` | 0.8.7 *(tgl-s0-csb)* | Intel Iris Xe + fix freeze AC `TGLS0SleepHookRouted` |
| `XHCI-unsupported.kext` | 0.9.2 | Dukungan USB |

</details>

---

## Disclaimer & Lisensi
**DWYOR (Do With Your Own Risk).** Selalu backup data penting sebelum mencoba. Dirilis di bawah [MIT License](../LICENSE).
