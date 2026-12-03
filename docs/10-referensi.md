# 10 - Referensi dan contekan perintah

## 1. Perintah Hyprland

| Tujuan | Perintah |
|---|---|
| Cek error konfigurasi | `hyprctl configerrors` |
| Daftar pintasan aktif | `hyprctl binds` |
| Daftar jendela dan class | `hyprctl clients` |
| Daftar layar | `hyprctl monitors all` |
| Daftar workspace | `hyprctl workspaces` |
| Nama tombol | `wev` |
| Muat ulang Waybar | `pkill waybar; waybar &` |

## 2. Perintah pacman dan sistem

| Tujuan | Perintah |
|---|---|
| Update sistem | `sudo pacman -Syu` |
| Cari paket | `pacman -Ss kata` |
| Info paket dan repo asal | `pacman -Si nama` |
| Info paket terpasang | `pacman -Qi nama` |
| Hapus beserta dependensi | `sudo pacman -Rns nama` |
| Pemilik berkas | `pacman -Qo /path/berkas` |
| Paket yatim | `pacman -Qdtq` |
| Layanan gagal | `systemctl --failed` |
| Log error | `journalctl -p 3 -b` |
| Daftar snapshot | `sudo snapper -c root list` |
| Simpan konfigurasi | `git -C ~/.config add -A && git -C ~/.config commit -m "pesan"` |

## 3. Pintasan bawaan konfigurasi

| Pintasan | Fungsi |
|---|---|
| `Super + Return` | Terminal |
| `Super + D` | Peluncur aplikasi |
| `Super + H` | Daftar pintasan |
| `Super + L` | Kunci layar |
| `Super + M` | Tampil/sembunyi Waybar |
| `Super + Q` | Tutup jendela |
| `Super + F` | Layar penuh |
| `Super + V` | Mengambang |
| `Super + 1..9` | Pindah workspace (9 = btop) |
| `Super + W` dan varian | Wallpaper dan animasi |
| `Super + Shift + E` | Keluar dari Hyprland |

## 4. Peta bab

| Bab | Isi |
|---|---|
| 00 | Persiapan, konsep, ISO, BIOS |
| 01 | Instalasi dengan archinstall |
| 02 | Driver, daya, TRIM, AUR, firewall, snapshot |
| 03 | Pemasangan Hyprland dan login grafis |
| 04 | Kustomisasi: pintasan, tampilan, tema, wallpaper, kunci layar |
| 05 | Development, Zed, Flatpak, BlackArch, keamanan AUR |
| 06 | Git untuk konfigurasi |
| 07 | Perawatan |
| 08 | Pemulihan |
| 09 | Lab OpenSCAP di Docker |

## 5. Sumber resmi

- Arch Linux: `wiki.archlinux.org`, berita di `archlinux.org/news`, panduan pemasangan di Arch Wiki (*Installation guide* dan *archinstall*).
- Hyprland: `wiki.hypr.land` dan berkas contoh `example/hyprland.lua` di repo `hyprwm/Hyprland`.
- Waybar: wiki di GitHub `Alexays/Waybar`. Rofi: `davatorium.github.io/rofi`. kitty: `sw.kovidgoyal.net/kitty`.
- Zed: `zed.dev/docs`. awww: halaman manual Arch (`man.archlinux.org`, paket `awww`).
- BlackArch: `blackarch.org`. OpenSCAP: `open-scap.org`.

## 6. Etika dan keamanan

Materi ini memuat tool keamanan (BlackArch, OpenSCAP). Gunakan hanya pada sistem milik sendiri atau dengan izin tertulis. Uji tool berisiko di VM atau container. Jangan mengunggah kredensial, token, atau data pribadi ke repositori.
