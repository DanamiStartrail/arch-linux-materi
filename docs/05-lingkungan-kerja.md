# 05 - Lingkungan kerja: development, editor, Flatpak, BlackArch

## 1. Development

```
sudo pacman -S --needed git github-cli python python-pip python-pipx python-virtualenv nodejs npm docker docker-compose docker-buildx
sudo pacman -S --needed texlive-basic texlive-latex texlive-latexrecommended texlive-latexextra texlive-fontsrecommended texlive-binextra texlive-bibtexextra biber
sudo systemctl enable --now docker.socket
```

- **Docker:** jalankan dengan `sudo docker ...`. Menambahkan user ke grup `docker` setara memberi akses root. Alternatif lebih aman: Docker rootless atau Podman.
- **Python** di Arch mengikuti PEP 668: pasang tool CLI dengan `pipx`, proyek dengan `python -m venv .venv`.
- **Node.js:** untuk banyak versi, pakai `nvm` dari AUR.
- **LaTeX:** paket di atas ringkas. Grup `texlive` penuh bisa beberapa GB.
- Kesehatan dasar: `python --version`, `node --version`, `sudo docker run --rm hello-world`, `pdflatex --version`.

## 2. Editor: Zed

Zed ringan, dirender dengan GPU, dan punya panel Git, terminal, serta mode Vim.

```
pacman -Si zed
sudo pacman -S zed
pacman -Ql zed | grep bin/     # cek nama perintah (mis. zeditor)
vkcube                         # pastikan bukan llvmpipe
```

Pengaturan ada di `configs/zed/`:

```
mkdir -p ~/.config/zed
cp configs/zed/settings.json configs/zed/keymap.json ~/.config/zed/
```

Pasang ekstensi tema dari command palette (`Ctrl + Shift + P`, ketik `zed: extensions`): **Catppuccin**, **Catppuccin Icons**, **LaTeX**, **Dockerfile**, **TOML**. Pilih nama tema persis seperti di pemilih tema. Untuk LaTeX pasang juga `texlab`, dan untuk Python `ruff`.

| Pintasan | Fungsi |
|---|---|
| `Ctrl + P` | Cari file |
| `Ctrl + Shift + P` | Command palette |
| `Ctrl + Shift + F` | Cari di proyek |
| `Ctrl + Shift + G` | Panel Git |
| `Ctrl + backtick` | Terminal |

Pintasan dan nama aksi dapat berbeda antar versi; periksa di command palette. File root di `/etc` diedit dengan `sudoedit` (`export EDITOR=nvim`), bukan dari Zed.

Dasar mode Vim: `Esc` normal, `i` mengetik, `v`/`V`/`Ctrl-v` seleksi, `w b 0 $ gg G` bergerak, `dd yy p u` mengedit, `ciw` mengganti kata, `:w :q :wq` perintah. Latihan: `nvim +Tutor`. Panduan lengkap mode Vim ada di dokumentasi Zed.

> Catatan: konfigurasi Zed disusun dari dokumentasi dan belum diuji menyeluruh oleh penyusun materi.

## 3. Flatpak

```
sudo pacman -S flatpak
flatpak remote-add --user --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
```

Logout lalu login ulang agar aplikasi muncul di peluncur. Pemakaian:

```
flatpak search nama
flatpak install --user flathub ID.APLIKASI
flatpak run ID.APLIKASI
flatpak update
flatpak uninstall --user ID.APLIKASI
```

Aplikasi Flatpak tidak ikut `pacman -Syu`, jadi tambahkan `flatpak update` ke rutinitas. Izin file diatur dengan `flatpak override --user --filesystem=~/Folder ID.APLIKASI` atau aplikasi Flatseal.

## 4. BlackArch (selektif)

BlackArch adalah repositori tool keamanan. Pasang hanya repositorinya, lalu pilih tool satu per satu.

```
cd /tmp
curl -O https://blackarch.org/strap.sh
sha1sum strap.sh
```

**Bandingkan hash `sha1sum` dengan nilai di halaman resmi `blackarch.org/downloads.html` sebelum menjalankan skrip.** Jika berbeda, hentikan. Jika sama:

```
chmod +x strap.sh
sudo ./strap.sh
sudo pacman -Syu
grep -nE "^\[" /etc/pacman.conf       # [blackarch] harus paling akhir
pacman -Sl blackarch | wc -l          # ribuan paket
pacman -Q blackarch-keyring blackarch-mirrorlist
```

Pasang tool per paket:

```
pacman -Si NAMA | grep -E "Repository|Download Size|Depends On"
sudo pacman -S --needed NAMA
```

- Jangan memasang group `blackarch` atau `blackarch-officials` sekaligus; itu penyebab konflik dependensi.
- Banyak tool umum (misalnya `nmap`) ada di repo resmi Arch, jadi **bukan bukti** BlackArch bekerja. Uji dengan paket yang `Repository`-nya `blackarch`.
- Uji tool berisiko di VM atau container, dan hanya pada sistem milik sendiri atau yang Anda miliki izin tertulisnya.

## 5. Keamanan AUR

AUR tidak diperiksa secara resmi. Biasakan memeriksa sebelum memasang:

1. **Halaman paket** (`aur.archlinux.org/packages/NAMA`): umur, votes, tanggal update, komentar terbaru, URL upstream yang cocok dengan situs resmi.
2. **Baca isi paket sebelum membangun:**

```
git clone https://aur.archlinux.org/NAMA.git && cd NAMA
git log --oneline | head
ls
less PKGBUILD
```

Yang perlu dilihat di PKGBUILD:
- `source=` berasal dari rilis upstream resmi lewat `https`.
- `sha256sums=` atau `sha512sums=` berisi hash, bukan `SKIP`.
- `prepare()`, `build()`, `package()` tidak memuat `curl ... | sh`, `base64`, `eval`, atau unduhan tersembunyi.
- Periksa semua berkas tambahan, terutama `.install` karena berjalan sebagai root.
- Paket `-bin` (program siap pakai) lebih berisiko daripada yang dibangun dari kode sumber.

3. **Bangun tanpa memasang, lalu lihat hasilnya:**

```
makepkg -s
pacman -Qip *.pkg.tar.zst
pacman -Qlp *.pkg.tar.zst
sudo pacman -U *.pkg.tar.zst
```

Jangan menjalankan `makepkg` sebagai root. Membaca PKGBUILD hanya memastikan skrip pembangunnya wajar, bukan mengaudit seluruh kode program. Urutan prioritas: repo resmi, lalu AUR yang dibangun dari kode sumber dan populer, lalu paket `-bin` atau yang baru dan sepi.

Lanjut ke [06 - Git untuk konfigurasi](06-git-dotfiles.md).
