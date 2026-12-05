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
