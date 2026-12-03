# 03 - Hyprland: pemasangan dan konfigurasi dasar

> **Peringatan versi.** Sejak Hyprland 0.55 format konfigurasi resmi adalah **Lua** (`hyprland.lua`). Format lama `hyprland.conf` (hyprlang) berstatus deprecated dan hanya dipakai bila file `.lua` tidak ada. `hyprlock.conf` dan `hypridle.conf` masih memakai sintaks hyprlang. Hyprland berubah cepat, jadi cocokkan sintaks dengan wiki versi yang terpasang (`Hyprland --version`).

## 1. Pasang paket

Ketik sebagai satu baris:

```
sudo pacman -S --needed hyprland kitty waybar rofi mako btop xdg-desktop-portal-hyprland xdg-desktop-portal-gtk hyprpolkitagent qt5-wayland qt6-wayland brightnessctl playerctl grim slurp wl-clipboard hyprlock hypridle ttf-jetbrains-mono-nerd noto-fonts noto-fonts-emoji firefox
```

- `rofi` versi 2.x sudah mendukung Wayland secara native. Jika repo Anda masih memisahkan paketnya, pakai `rofi-wayland`. Cek dengan `pacman -Si rofi`.
- Hyprland tidak punya tombol tutup/minimize/maksimalkan secara bawaan, jadi syarat "tanpa dekorasi jendela" terpenuhi selama plugin `hyprbars` tidak dipasang.
- Berbagi layar butuh PipeWire dan `xdg-desktop-portal-hyprland`.

## 2. Siapkan konfigurasi

```
mkdir -p ~/.config/hypr/scripts ~/.config/waybar ~/.config/rofi ~/.config/kitty
cp configs/hypr/hyprland.lua configs/hypr/hyprlock.conf configs/hypr/hypridle.conf configs/hypr/pintasan.txt ~/.config/hypr/
cp configs/waybar/* ~/.config/waybar/
cp configs/rofi/* ~/.config/rofi/
cp configs/kitty/kitty.conf ~/.config/kitty/
```

Jangan membuat `hyprland.lua` kosong. Jika file ada tetapi kosong, Hyprland tidak membuat konfigurasi bawaan dan Anda masuk ke layar tanpa pintasan sama sekali. Jika itu terjadi, dari TTY (`Ctrl + Alt + F2`) hapus file itu lalu jalankan ulang Hyprland.

Skrip wallpaper (`configs/hypr/scripts/wallpaper.sh`) butuh paket `awww`. Jika Anda tidak memasangnya, beri komentar pada baris `wallpaper.sh init` di bagian autostart dan keempat `bind` wallpaper (lihat bab 04).

## 3. Uji dari TTY dahulu

```
start-hyprland
```

Jika perintah itu tidak ada, jalankan `Hyprland`. Setelah masuk, periksa:

| Uji | Hasil yang benar |
|---|---|
| `hyprctl configerrors` | Kosong |
| `Super + Return` | Terminal kitty terbuka |
| `Super + D` | rofi muncul di tengah layar |
| `Super + M` | Waybar muncul/hilang (bar awalnya tersembunyi) |
| `Super + 9` | Layar penuh btop |
| `Super + Shift + E` | Keluar dari Hyprland |

Jika layar internal tidak dipakai (misalnya panel rusak) dan Anda hanya ingin monitor eksternal, lihat bab 04 bagian "Monitor".

## 4. Login grafis (greetd + tuigreet)

```
sudo pacman -S --needed greetd greetd-tuigreet
sudo cp configs/greetd/config.toml /etc/greetd/config.toml
cat /etc/greetd/config.toml
sudo systemctl enable greetd.service
```

`start-hyprland` adalah pembungkus resmi Hyprland. Jika tidak ada di versi Anda, ganti dengan `Hyprland` di `config.toml`. Setelah `reboot`: passphrase LUKS, layar tuigreet, lalu Hyprland.

Jika layar login bermasalah: `Ctrl + Alt + F2`, login, lalu `sudo systemctl disable greetd`.

## 5. Verifikasi menyeluruh

Setelah reboot, pastikan: tuigreet muncul, Hyprland berjalan tanpa banner error, Waybar tersembunyi, `Super + 9` menampilkan btop, dan `Super + L` mengunci layar (uji dulu bahwa password membuka kembali layar).

Lanjut ke [04 - Kustomisasi](04-kustomisasi-hyprland.md).
