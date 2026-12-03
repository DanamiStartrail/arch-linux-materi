# Materi Arch Linux: dari Instalasi sampai Desktop Hyprland

Materi langkah demi langkah memasang Arch Linux dengan `archinstall`, mengatur driver dan daya laptop, membangun desktop Hyprland (tema Catppuccin Mocha), menyiapkan lingkungan kerja untuk pengembangan dan keamanan siber, serta merawat dan memulihkan sistem. Semua file konfigurasi tersedia siap salin.

Disusun November 2026. Diuji pada ThinkPad L380 Yoga (Intel i5-8250U, RAM 16 GB, NVMe), Hyprland 0.57.x.

> **Peringatan.** Instalasi menghapus seluruh isi disk dan memakai enkripsi LUKS. Cadangkan data, dan simpan passphrase di tempat aman. Hyprland dan beberapa paket berubah cepat: selalu cocokkan sintaks dengan dokumentasi resmi versi yang terpasang.

## Daftar isi

| Bab | Isi |
|---|---|
| [00 - Persiapan](docs/00-persiapan.md) | Konsep, ISO, flashdisk, BIOS |
| [01 - Instalasi](docs/01-instalasi.md) | archinstall: Btrfs, LUKS, zram, systemd-boot |
| [02 - Pasca-instalasi](docs/02-pasca-instalasi.md) | Driver, audio, TLP, TRIM, paru, firewall, snapper |
| [03 - Hyprland dasar](docs/03-hyprland-dasar.md) | Paket, konfigurasi Lua, greetd |
| [04 - Kustomisasi](docs/04-kustomisasi-hyprland.md) | Pintasan, aturan jendela, tema, wallpaper, kunci layar |
| [05 - Lingkungan kerja](docs/05-lingkungan-kerja.md) | Docker, Python, Node, LaTeX, Zed, Flatpak, BlackArch, keamanan AUR |
| [06 - Git untuk konfigurasi](docs/06-git-dotfiles.md) | `.gitignore` daftar putih, pencegahan kebocoran |
| [07 - Perawatan](docs/07-perawatan.md) | Update, snapshot, jadwal, cadangan |
| [08 - Pemulihan](docs/08-pemulihan.md) | Konfigurasi rusak, chroot dari live ISO |
| [09 - Lab OpenSCAP](docs/09-lab-openscap-docker.md) | Audit kepatuhan di dalam container |
| [10 - Referensi](docs/10-referensi.md) | Contekan perintah dan sumber |

## Struktur repositori

```
.
├── README.md
├── docs/            Bab materi (00 sampai 10)
├── configs/         Konfigurasi siap salin
│   ├── hypr/        hyprland.lua, hyprlock.conf, hypridle.conf, pintasan.txt, scripts/wallpaper.sh
│   ├── waybar/      config.jsonc, style.css
│   ├── rofi/        config.rasi, help.rasi, wallpaper.rasi
│   ├── kitty/       kitty.conf
│   ├── zed/         settings.json, keymap.json
│   ├── tlp/         01-thinkpad.conf
│   ├── greetd/      config.toml
│   ├── systemd/     lid.conf
│   ├── bin/         tambah-pintasan
│   └── git/         config.gitignore
└── lab/openscap/    Dockerfile dan env.sh
```

## Cara memakai konfigurasi

```
git clone URL_REPO_ANDA
cd NAMA_REPO
mkdir -p ~/.config/hypr/scripts ~/.config/waybar ~/.config/rofi ~/.config/kitty
cp configs/hypr/hyprland.lua configs/hypr/hyprlock.conf configs/hypr/hypridle.conf configs/hypr/pintasan.txt ~/.config/hypr/
cp configs/hypr/scripts/wallpaper.sh ~/.config/hypr/scripts/
cp configs/waybar/* ~/.config/waybar/
cp configs/rofi/* ~/.config/rofi/
cp configs/kitty/kitty.conf ~/.config/kitty/
hyprctl configerrors
```

Sesuaikan sebelum memakai: nama monitor (`hyprctl monitors all`), nama disk dan mapper LUKS (`lsblk`), zona waktu, dan paket driver untuk GPU Anda. File di folder `configs/` memakai placeholder, bukan data pribadi.

## Status pengujian

| Bagian | Status |
|---|---|
| Instalasi, driver Intel, audio, TLP, TRIM+LUKS, paru, snapper | Diuji di perangkat contoh |
| Hyprland, Waybar, rofi, kitty, greetd, hyprlock | Diuji di perangkat contoh |
| BlackArch (`strap.sh`, uji pasang paket) | Diuji; **hash `strap.sh` harus Anda cocokkan sendiri dengan situs resmi** |
| Wallpaper awww dan pemilihnya | Disusun dari dokumentasi, belum diuji menyeluruh |
| Zed dan pintasannya | Disusun dari dokumentasi, belum diuji menyeluruh |
| Lab OpenSCAP di Docker | Diuji sebagian (info, profil, pemindaian); langkah remediasi belum |

## Etika dan keamanan

Materi ini memuat tool keamanan. Gunakan hanya pada sistem milik sendiri atau dengan izin tertulis. Jangan mengunggah kredensial, token, atau data pribadi. Lihat bab 06 sebelum mendorong konfigurasi ke GitHub.

## Kontribusi dan lisensi

Tambahkan berkas `LICENSE` sesuai pilihan Anda. Pilihan umum: CC BY-SA 4.0 untuk teks materi dan MIT untuk berkas konfigurasi.
