# 02 - Pasca-instalasi: driver, daya, penyimpanan, keamanan dasar

## 1. Driver grafis dan audio (Intel UHD 620)

```
sudo pacman -S --needed mesa vulkan-intel intel-media-driver libva-utils vulkan-tools sof-firmware alsa-utils pipewire pipewire-alsa pipewire-pulse pipewire-jack wireplumber pavucontrol
```

Ketik perintah sebagai **satu baris** dan periksa ejaan. Satu nama paket yang salah (misalnya `pipwire-alsa`) membuat pacman membatalkan seluruh perintah.

- Jangan memasang `xf86-video-intel`; driver `modesetting` bawaan lebih stabil.
- Untuk GPU selain Intel, ganti paket driver sesuai perangkat (lihat Arch Wiki).

Verifikasi:

```
vainfo                  # driver iHD dan profil H264/HEVC
vulkaninfo --summary    # nama GPU
wpctl status            # sink audio dan WirePlumber
```

Daftar perangkat audio kadang baru muncul beberapa detik setelah login. Pesan kuning *RTKit* tidak berbahaya; hilangkan dengan `sudo pacman -S rtkit`.

## 2. Daya laptop (TLP)

```
sudo pacman -S --needed tlp thermald lm_sensors fwupd
sudo systemctl enable --now tlp.service thermald.service
sudo systemctl mask systemd-rfkill.service systemd-rfkill.socket
```

Jangan memasang TLP bersamaan dengan `power-profiles-daemon`. Salin konfigurasinya:

```
sudo cp configs/tlp/01-thinkpad.conf /etc/tlp.d/01-thinkpad.conf
sudo tlp start
sudo tlp-stat -s
```

Batas pengisian baterai hanya berfungsi bila `sudo tlp-stat -b` menunjukkan fitur *Battery Care* didukung. Jika muncul `No batteries detected`, baterai tidak terbaca oleh sistem (masalah perangkat keras, bukan instalasi).

## 3. SSD: TRIM dengan LUKS

```
lsblk                   # cari entri bertipe crypt (mis. root)
sudo cryptsetup --allow-discards --persistent refresh root
sudo systemctl enable --now fstrim.timer
sudo fstrim -v /
```

Ganti `root` dengan nama mapper yang tampil di `lsblk`. Mengizinkan discard pada disk terenkripsi memiliki trade-off kecil: pola blok yang terpakai bisa terlihat.

## 4. Firmware

```
fwupdmgr refresh
fwupdmgr get-updates
```

## 5. AUR helper (paru)

```
cd /tmp
git clone https://aur.archlinux.org/paru-bin.git
cd paru-bin
less PKGBUILD        # baca dulu, keluar dengan q
makepkg -si
paru --version
```

Biasakan membaca PKGBUILD paket AUR apa pun (lihat bab 05, bagian "Keamanan AUR").

## 6. Firewall

```
sudo pacman -S --needed ufw
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw enable
sudo systemctl enable --now ufw
```

Port yang dipublikasikan Docker bisa melewati ufw, jadi jangan menganggap container otomatis terlindungi.

## 7. Snapshot Btrfs (snapper)

```
sudo pacman -S --needed snapper snap-pac
sudo snapper -c root create-config /
sudo snapper -c root set-config "NUMBER_LIMIT=10" "TIMELINE_LIMIT_HOURLY=3" "TIMELINE_LIMIT_DAILY=5" "TIMELINE_LIMIT_WEEKLY=2" "TIMELINE_LIMIT_MONTHLY=0" "TIMELINE_LIMIT_YEARLY=0"
sudo systemctl enable --now snapper-timeline.timer snapper-cleanup.timer
sudo snapper -c root create -d "kondisi awal bersih"
sudo snapper -c root list
```

`snap-pac` membuat snapshot pre dan post otomatis di setiap transaksi pacman. Snapshot ini hanya mencakup `/` (bukan `/home`, `/var/log`, atau cache pacman) dan melindungi berkas sistem. Rollback boot penuh dengan systemd-boot dan LUKS memerlukan langkah manual dari live ISO.

## 8. Perilaku penutup laptop (opsional)

Untuk memakai monitor eksternal dengan penutup tertutup:

```
sudo mkdir -p /etc/systemd/logind.conf.d
sudo cp configs/systemd/lid.conf /etc/systemd/logind.conf.d/lid.conf
```

Berlaku setelah reboot. Pantau suhu karena pembuangan panas berkurang.

## 9. Perawatan otomatis

```
sudo pacman -S --needed pacman-contrib
sudo systemctl enable --now paccache.timer
```

Lanjut ke [03 - Hyprland dasar](03-hyprland-dasar.md).
