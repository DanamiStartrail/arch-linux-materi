# 01 - Instalasi dengan archinstall

Pemasangan memakai skrip resmi `archinstall` dengan profil **Minimal**, Btrfs terenkripsi, zram, dan systemd-boot.

## 1. Di live ISO

Boot dari flashdisk dan pilih *Arch Linux install medium* (baris paling atas).

```
# Pastikan mode UEFI (harus keluar 64)
cat /sys/firmware/efi/fw_platform_size

# Wi-Fi (lewati jika memakai kabel LAN)
iwctl
[iwd]# device list
[iwd]# station wlan0 scan
[iwd]# station wlan0 get-networks
[iwd]# station wlan0 connect "SSID"
[iwd]# exit

ping -c 3 archlinux.org

# Sinkronisasi waktu
timedatectl set-ntp true
timedatectl status
```

- Nama perangkat Wi-Fi belum tentu `wlan0`; gunakan hasil `device list`.
- Pastikan `System clock synchronized: yes`.
- Periksa penulisan perintah dengan teliti. Salah ketik seperti `timedatecl` hanya menghasilkan `command not found`.

Opsional, perbarui archinstall:

```
pacman -Sy archinstall
```

## 2. Jalankan archinstall

```
archinstall
```

Navigasi dengan panah dan Enter. Dalam daftar panjang, ketik `/` lalu kata kunci untuk mencari. Tanda `Tab` menandai beberapa item. Nama menu bisa berbeda sedikit antar versi.

| Menu | Pilihan |
|---|---|
| Mirrors and repositories | Wilayah terdekat (misalnya Indonesia atau Singapore). Biarkan `multilib` dan `testing` nonaktif |
| Locales | Keyboard `us`, bahasa `en_US.UTF-8` |
| Disk configuration | *Best-effort default partition layout* pada **SSD internal** (periksa nama disk, bukan flashdisk) |
| Filesystem | **Btrfs**, pilih *Use compression* (zstd), *default subvolume structure* |
| Disk encryption | **LUKS** (disarankan untuk laptop) |
| Swap | **zram** aktif, algoritma `zstd` |
| Bootloader | **systemd-boot** (UKI aktif secara bawaan) |
| Hostname | `NAMA_HOST` |
| Authentication | Buat user biasa dengan hak **sudo**. Password root boleh dilewati |
| Profile | **Minimal** |
| Applications | Audio: **pipewire**. Bluetooth sesuai kebutuhan. Firewall bisa diaktifkan |
| Kernels | `linux` |
| Network configuration | **NetworkManager (default backend)** |
| Additional packages | `git base-devel neovim man-db` |
| Timezone | Zona waktu Anda (misalnya `Asia/Jakarta`), NTP aktif |

Tips pemilihan paket tambahan: ketik `/nama` untuk menyaring, tekan `Tab` untuk menandai, lalu Enter setelah semua tertandai. Daftar akhir di menu utama harus memuat keempat paket.

**Tentang "Custom repositories":** lewati. Repo tambahan seperti BlackArch lebih aman dipasang setelah sistem berjalan (lihat bab 05).

## 3. Periksa sebelum memulai

Layar ringkasan (*Ready to install*) harus menunjukkan:

- Disk `/dev/nvme0n1` (atau disk internal Anda), bukan flashdisk.
- Bootloader systemd-boot, kernel `linux`, zram `zstd`.
- Network: NetworkManager. Profile: Minimal. Audio: pipewire.
- Authentication: user sudah dikonfigurasi.

Jika enkripsi aktif, **kata sandi LUKS tidak bisa dipulihkan**. Simpan di password manager.

Pilih **Install**. Pada konfirmasi terakhir (*specified configuration will be applied*), sorotan bawaan ada di **No**; pindah ke **Yes** hanya jika Anda yakin. Setelah selesai:

1. Jawab **No** pada pertanyaan chroot.
2. `reboot`, lalu cabut flashdisk.
3. Masukkan passphrase LUKS, lalu login dengan user Anda.

## 4. Login pertama

```
nmcli device wifi list
nmcli device wifi connect "SSID" --ask
sudo pacman -Syu
```

Lanjut ke [02 - Pasca-instalasi](02-pasca-instalasi.md).
