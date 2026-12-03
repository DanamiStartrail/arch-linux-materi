# 08 - Pemulihan darurat

## 1. Konfigurasi Hyprland rusak

Dari TTY (`Ctrl + Alt + F2`, login):

```
cd ~/.config
git restore hypr/hyprland.lua      # kembali ke versi terakhir yang di-commit
```

Tanpa Git: `mv ~/.config/hypr/hyprland.lua ~/.config/hypr/hyprland.lua.rusak`, lalu `start-hyprland`. Hyprland membuat konfigurasi bawaan baru dengan pintasan standar (`Super + Q` terminal, `Super + C` tutup jendela, `Super + M` keluar).

## 2. Masalah umum

| Gejala | Tindakan |
|---|---|
| Layar kunci tidak mau terbuka | `Ctrl + Alt + F2`, login, `pkill Hyprland` |
| Tidak ada tampilan | `hyprctl monitors all`; lihat bab 04 bagian Monitor |
| Wi-Fi mati | `nmcli device wifi list`, `nmcli device wifi connect "SSID" --ask`, `nmtui`, `rfkill list` |
| Tidak ada suara | `wpctl status`, `systemctl --user restart pipewire pipewire-pulse wireplumber`, `pavucontrol` |
| Error keyring saat update | `sudo pacman -S archlinux-keyring`, lalu ulangi `sudo pacman -Syu` |
| Konflik file saat update | Baca file yang bermasalah; jangan langsung memakai `--overwrite` |
| Paket AUR gagal build | Baca pesan error, periksa `PKGBUILD`, cek komentar di halaman AUR |
| Variabel di shell hilang | Container atau sesi baru memulai dari kosong; isi ulang atau simpan di file |

## 3. Kembali ke versi paket sebelumnya

```
ls /var/cache/pacman/pkg | grep nama-paket
sudo pacman -U /var/cache/pacman/pkg/nama-paket-versi.pkg.tar.zst
```

Cegah paket yang diturunkan ter-update sementara dengan `IgnorePkg` di `/etc/pacman.conf`. Untuk berkas konfigurasi sistem, gunakan juga `snapper undochange`.

## 4. Tidak bisa boot: pulihkan dari live ISO

Boot dari flashdisk Arch, sambungkan jaringan, lalu:

```
cryptsetup open /dev/nvme0n1p2 root
mount -o subvol=@ /dev/mapper/root /mnt
mount /dev/nvme0n1p1 /mnt/boot
arch-chroot /mnt
```

Di dalam chroot: `pacman -Syu`, `mkinitcpio -P` (membangun ulang kernel dan UKI), `bootctl install` (pasang ulang systemd-boot bila perlu), lalu `exit` dan `reboot`. Nama subvolume dicek dengan `lsblk` dan `btrfs subvolume list /mnt`; bawaan archinstall adalah `@`, `@home`, `@log`, `@pkg`. Sesuaikan nama partisi dengan hasil `lsblk` Anda.

## 5. Lupa passphrase LUKS

Tidak ada jalan memulihkan data tanpa passphrase, termasuk dengan cadangan header. Satu-satunya jalan adalah memasang ulang sistem dari awal.

Lanjut ke [09 - Lab OpenSCAP](09-lab-openscap-docker.md).
