# 00 - Persiapan

Bab ini menjelaskan apa yang perlu disiapkan sebelum memasang Arch Linux, beserta konsep dasar yang dipakai di bab berikutnya.

## 1. Perangkat contoh

Materi ini disusun dari pemasangan nyata pada ThinkPad L380 Yoga (Intel Core i5-8250U, iGPU UHD 620, RAM 16 GB, SSD NVMe 512 GB). Perintah yang bergantung pada perangkat keras ditandai jelas, misalnya driver grafis Intel dan konfigurasi TLP untuk ThinkPad. Untuk perangkat lain, ganti bagian itu.

Sebelum memulai, catat:

| Placeholder | Arti | Contoh |
|---|---|---|
| `NAMA_USER` | Nama akun Anda | `budi` |
| `NAMA_HOST` | Nama komputer | `arch-laptop` |
| `/dev/nvme0n1` | Disk tujuan | cek dengan `lsblk` |
| `SSID` | Nama Wi-Fi | - |

## 2. Konsep yang dipakai

| Istilah | Penjelasan singkat |
|---|---|
| **UEFI** | Firmware modern pengganti BIOS lama. Arch di panduan ini dipasang dalam mode UEFI |
| **systemd-boot** | Bootloader sederhana untuk UEFI |
| **UKI** | Unified Kernel Image: kernel, initramfs, dan parameter dalam satu berkas boot |
| **Btrfs** | Filesystem dengan kompresi dan snapshot. Layout bawaan archinstall membuat subvolume `@`, `@home`, `@log`, `@pkg` |
| **LUKS** | Enkripsi seluruh partisi. Tanpa passphrase, data tidak bisa dipulihkan |
| **zram** | Swap terkompresi di RAM, tanpa partisi swap |
| **PipeWire** | Server audio dan video modern |
| **Wayland / Hyprland** | Protokol tampilan modern dan compositor jendela bertipe tiling |
| **AUR** | Repositori paket buatan komunitas. Tidak diperiksa resmi, jadi baca PKGBUILD sebelum memasang |

## 3. Yang perlu disiapkan

1. **Cadangkan seluruh data penting.** Seluruh isi disk akan dihapus.
2. **Koneksi internet** (Wi-Fi atau kabel LAN) selama pemasangan.
3. **Flashdisk** minimal 4 GB.
4. **Perangkat kedua** (HP atau PC) untuk membaca panduan saat layar utama sedang terpakai.
5. **Waktu luang**: 1 sampai 2 jam untuk pemasangan dasar.

## 4. Mengunduh dan menulis ISO

1. Unduh ISO dari `archlinux.org/download`. Di bagian *HTTP Direct Downloads*, pilih mirror terdekat dan ambil `archlinux-x86_64.iso` beserta `sha256sums.txt`.
2. Verifikasi checksum (di folder yang sama):

```
sha256sum -c sha256sums.txt --ignore-missing
```

Hasil `archlinux-x86_64.iso: OK` berarti berkas utuh.

3. Tulis ke flashdisk. **Periksa nama perangkat dengan `lsblk`; salah target berarti data hilang.**

```
sudo dd if=archlinux-x86_64.iso of=/dev/sdX bs=4M status=progress oflag=sync
```

## 5. Pengaturan BIOS (contoh ThinkPad)

| Langkah | Keterangan |
|---|---|
| Masuk BIOS | Tekan `F1` saat boot |
| Mode boot | UEFI Only |
| Secure Boot | Disabled (systemd-boot bawaan archinstall tidak ditandatangani) |
| Boot menu | `F12` untuk memilih flashdisk |

## 6. Jika layar internal bermasalah

Live ISO menampilkan gambar di monitor eksternal selama kabel (HDMI) sudah terhubung **sebelum** laptop dinyalakan. Jika layar eksternal tetap hitam, di menu boot Arch tekan `e`, tambahkan `nomodeset` di akhir baris, lalu Enter. Menu boot memilih baris paling atas (*Arch Linux install medium*) secara otomatis setelah beberapa detik.

Lanjut ke [01 - Instalasi](01-instalasi.md).
