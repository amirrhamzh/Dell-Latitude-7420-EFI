# Dell Latitude 7420 — macOS Sequoia 15.8.5 EFI

[← Kembali ke Ringkasan](../README.id.md) | [English](README.md) | **Bahasa Indonesia**

![About This Mac](../assets/Screenshot-01.png)
![Informasi Sistem — Hardware Overview](../assets/Screenshot-02.png)

EFI **OpenCore 1.0.8** untuk menjalankan **macOS Sequoia 15.8.x** *(teruji di 15.8.5, Darwin 24.6.0)* di laptop **Dell Latitude 7420** (Intel Core i5-1145G7, Intel Iris Xe Graphics).
*(Mencari versi macOS Tahoe 26.7+? Lihat [`tahoe/`](../tahoe/README.id.md).)*

---

## Apa Saja yang Sudah Berjalan Mulus?

- **Grafis Intel Iris Xe:** Akselerasi penuh lewat `WhateverXe 0.8.7 (tgl-s0-csb)` *(kompatibel dengan `WhateverXe-Graphics-0.4.6.pkg`, sudah termasuk patch sleep Tiger Lake yang mengatasi freeze saat tidur sambil di-charge)*.
- **Sleep Super Hemat Baterai (`S0i3.0`) & Bangun Instan:**
  - Sudah disinkronkan dengan `S0ixStandby 0.13.0` + `-s0ixrtsxpm -s0ixishpm s0ixishdelay=240` untuk mode tidur hemat daya **`S0i3.0`** (`PC10 = 99%`, `CC7 = 99%`).
  - **Otomatis bangun saat layar dibuka** (`SSDT-LID-PRW0.aml`) dan bisa **dibangunkan lewat keyboard** (`DeepIdleInputWake 1.1.1`).
  - **Bebas freeze saat tidur sambil colok charger** (`WhateverXe tgl-s0-csb` + `-wex-tgl-s0-csb-resync -nodisplaysleepDC6`).
  - **Aman untuk dual-boot Windows:** Tidak perlu mematikan SD Card Reader di BIOS — `-s0ixrtsxpm` otomatis menidurkan chip Realtek RTS525A saat di macOS sehingga tetap berfungsi normal di Windows.
- **Suara Native:** Speaker, mikrofon, dan jack audio berjalan normal lewat `AppleALC 1.9.8` (`alcid=13`).
- **Wi-Fi & Bluetooth:** Intel AX201 lewat `ForbiddenItlwm 0.8.0-alpha.2` & `BTLEAdvFixup 0.9.15` (build Sequoia).
- **Optimasi Baterai & Suhu:** Sudah memakai profil hemat baterai `CPUFriendDataProvider.kext` (`LFM = 400 MHz`, `CPUFloor = 600 MHz`, `EPP = 0xA0`) dan menghapus `-btleadvnodupfilter` untuk mengurangi wakeup BLE saat idle.
- **Keyboard & Touchpad:** Gestur mulus, tombol kecerahan normal, dan tombol `Fn + S` (Scroll Lock) sudah diperbaiki agar tidak lagi menurunkan kecerahan layar.
- **Sensor Sidik Jari (ControlVault 3):** Port USB internal `HS08` (`Broadcom 58200`, `0a5c:5843`) sudah aktif di `USBMap.kext` dan teruji berjalan dengan [amirrhamzh/controlvault3-fingerprint](https://github.com/amirrhamzh/controlvault3-fingerprint) (enroll, unlock layar, dan sinkronisasi sleep/wake — tanpa mengganggu sleep `S0i3.0`).

---

## Panduan Wajib Setelah Berhasil Masuk Desktop Sequoia

### Langkah 1: Pasang Paket Driver Grafis Intel Iris Xe
Setelah masuk desktop macOS Sequoia, pasang **`WhateverXe-Graphics-0.4.6.pkg`** lalu **Restart** agar akselerasi grafis penuh langsung aktif.

### Langkah 2: Aktifkan Mode Sleep Hemat Baterai (`S0i3.0`)
Buka **Terminal**, jalankan satu perintah di bawah ini, lalu **Shut Down** laptop dan nyalakan kembali:
```bash
sudo pmset -a disablesleep 0 lidwake 1 sleep 15 displaysleep 10 hibernatemode 0 standby 0 autopoweroff 0 powernap 0 proximitywake 0 tcpkeepalive 0
```
- **Kenapa disarankan Shut Down sekali?** Agar sensor hub (`ISH`) mulai dari kondisi bersih sehingga sleep bisa turun penuh ke mode paling hemat **`S0i3.0`** *(sekitar 4 menit setelah menyala, `S0ixStandby` otomatis mengaktifkan `S0i3.0` untuk semua sleep berikutnya)*.
- *(Opsional)* Pasang aplikasi menu bar `S0ixStandby` dari [Rilis S0ixStandby](https://github.com/labrouss/S0ixStandby/releases) untuk memantau status sleep.

---

## Yang Perlu Diketahui (Kekurangan)

- **Slot SD Card Bawaan (`Realtek RTS525A`):** Sengaja dinonaktifkan di macOS agar laptop bisa masuk mode tidur paling hemat baterai (`S0i3.0`) tanpa harus mematikannya di BIOS untuk Windows. Gunakan card reader USB eksternal bila perlu membaca SD Card di macOS.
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
ioreg -rd1 -c IOPMrootDomain | grep DeepIdle
ioreg -p IOACPIPlane -r -n LID0 -lw0 | grep acpi-wake
ioreg -rd1 -c S0ixStandby -w0 | grep -E 'RTS525A|ISH PCI|Last LPM|Last residency|Last halt C-state'
```

### 2. Alternatif Jika Ingin Mematikan Sleep Sistem (Layar Saja yang Mati)
```bash
sudo pmset -a disablesleep 1 sleep 0 standby 0 hibernatemode 0 powernap 0 proximitywake 0 tcpkeepalive 0 displaysleep 10
```

### 3. Mengaktifkan Teks Boot (`-v`) & Log Debug OpenCore
Edit `EFI/OC/config.plist`:
- **Tampilkan teks boot:** tambahkan `-v` pada `NVRAM → Add → 7C436110-AB2A-4BBB-A880-FE41995C9F82 → boot-args`.
- **Simpan file log ke partisi EFI:** pada `Misc → Debug`, ubah `AppleDebug = True`, `ApplePanic = True`, dan `Target = 67`.

</details>

---

## Referensi Teknis (Struktur EFI, Boot-Args & Daftar Kext)

<details>
<summary><strong>Klik untuk buka: Daftar lengkap boot-args, struktur folder EFI, dan 26 versi kext</strong></summary>

### `boot-args` Aktif
```text
-vi2c-force-polling -allow3d -disablegfxfirmware alcid=13 -wex-tgl-edp-keep -wex-tgl-s0-csb-resync -nodisplaysleepDC6 -btleadv -s0ixd3 -s0ixrtsxpm -s0ixwifipm -s0ixhdapm s0ixhdapg=0 -s0ixishpm s0ixishdelay=240 -s0ixacnortc -diwnotp
```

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
    │   ├── SSDT-USBX.aml
    │   └── SSDT-XOSI.aml
    ├── Drivers (HfsPlus, OpenCanopy, OpenRuntime, ResetNvramEntry)
    ├── Kexts (26 kext — lihat tabel di bawah)
    ├── Resources
    ├── OpenCore.efi
    └── config.plist
```

### Daftar & Versi Kext
| Kext | Versi | Keterangan |
| --- | --- | --- |
| `AMFIAnchor.kext` | 0.1.2 | Dukungan grafis |
| `AMFIAnchorInjector.kext` | 1.0.0 | Dukungan grafis |
| `AppleALC.kext` | 1.9.8 | Audio native (`alcid=13`) |
| `BTLEAdvFixup.kext` | 0.9.15 | Build Sequoia (`24.2.0`–`24.99.99`) |
| `BlueToolFixup.kext` | 2.7.3 | Perbaikan Bluetooth |
| `BrightnessKeys.kext` | 1.0.4 | Tombol kecerahan layar |
| `CPUFriend.kext` | 1.3.0 | Manajemen daya prosesor |
| `CPUFriendDataProvider.kext` | 1.0.1 | Profil irit baterai (`LFM 400`, `Floor 600`, `EPP 0xA0`) |
| `DeepIdleInputWake.kext` | 1.1.1 | Bangun sleep lewat keyboard |
| `ForbiddenItlwm.kext` | 0.8.0-alpha.2 | Build Sequoia (`24.2.0`–`24.99.99`) |
| `HoRNDIS.kext` | 9.2 | USB tethering Android |
| `IntelBluetoothFirmware.kext` | 2.5.0 | Firmware Bluetooth Intel AX201 |
| `Lilu.kext` | 1.7.2 | Patcher inti |
| `NVMeFix.kext` | 1.1.4 | Manajemen daya SSD NVMe |
| `OpenUSB4.kext` | 0.12.1 | Driver USB4 / Thunderbolt (Tiger Lake) |
| `RestrictEvents.kext` | 1.1.7 | Kompatibilitas sistem |
| `S0ixStandby.kext` | 0.13.0 *(upstream)* | Modern Standby `S0i3.0` + fix RTS525A BAR1 |
| `SMCBatteryManager.kext` | 1.3.9 | Pembacaan baterai |
| `SMCProcessor.kext` | 1.3.9 | Sensor suhu CPU |
| `USBMap.kext` | 1.0 | Pemetaan port USB (termasuk `HS08` ControlVault 3) |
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
