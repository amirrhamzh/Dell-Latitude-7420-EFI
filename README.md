# Dell Latitude 7420 — macOS Sequoia EFI

![About This Mac](assets/Screenshot-01.png)

> [Bahasa Indonesia](#bahasa-indonesia) | [English](#english)

---

## Bahasa Indonesia

Folder EFI untuk menjalankan **macOS Sequoia 15.8.3** di laptop **Dell Latitude 7420**.

### Spesifikasi Laptop
| Komponen | Detail |
| --- | --- |
| **Laptop** | Dell Latitude 7420 |
| **Prosesor** | Intel Core i5-1145G7 (Generasi ke-11) |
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
- **Layanan Apple (iCloud, Handoff, AirDrop, iMessage, FaceTime, dll.):** Belum dicoba karena tidak memiliki akun Apple.
- **Pembaca Kartu SD (SD Card Reader):** Belum dicoba.
- **Grafis Intel Generasi ke-11 (Iris Xe):** Dukungan grafis ini di macOS masih bersifat eksperimental, sehingga beberapa aplikasi berat atau pemutaran video berproteksi (seperti layanan streaming HD di Safari) mungkin belum berjalan sempurna.

### Sebelum Menggunakan / Clone EFI Ini
Jika kamu ingin memakai atau meng-clone EFI ini, pastikan untuk melakukan 2 hal berikut terlebih dahulu:
1. **Buat SMBIOS sendiri** (generate nomor seri baru sebelum digunakan).
2. **Buat USB Map sendiri** agar semua port USB di laptop kamu terbaca dengan optimal.

---

## English

EFI configuration for running **macOS Sequoia 15.8.3** on a **Dell Latitude 7420** laptop.

### Laptop Specifications
| Component | Details |
| --- | --- |
| **Laptop** | Dell Latitude 7420 |
| **Processor** | 11th Gen Intel Core i5-1145G7 |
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
- **Apple Services (iCloud, Handoff, AirDrop, iMessage, FaceTime, etc.):** Not tested yet because I don't have an Apple account.
- **SD Card Reader:** Not tested yet.
- **11th Gen Intel Graphics (Iris Xe):** Support on macOS is still experimental, so heavy graphics apps or protected HD video playback (such as streaming in Safari) may not work flawlessly.

### Before Using / Cloning This EFI
If you plan to clone or use this EFI, please make sure to:
1. **Generate your own SMBIOS** (create your own serial number before booting).
2. **Create your own USB Map** so all USB ports on your laptop work properly.
