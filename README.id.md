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
- **Layanan Apple (iCloud, Handoff, AirDrop, iMessage, FaceTime, dll.):** Belum dicoba karena tidak memiliki akun Apple.
- **Pembaca Kartu SD (SD Card Reader):** Belum dicoba.
- **Grafis Intel Generasi ke-11 (Iris Xe):** Dukungan grafis ini di macOS masih bersifat eksperimental, sehingga beberapa aplikasi berat atau pemutaran video berproteksi (seperti layanan streaming HD di Safari) mungkin belum berjalan sempurna.

### Sebelum Menggunakan / Clone EFI Ini
Jika kamu ingin memakai atau meng-clone EFI ini, pastikan untuk melakukan 2 hal berikut terlebih dahulu:
1. **Buat SMBIOS sendiri** (generate nomor seri baru sebelum digunakan).
2. **Buat USB Map sendiri** agar semua port USB di laptop kamu terbaca dengan optimal.
