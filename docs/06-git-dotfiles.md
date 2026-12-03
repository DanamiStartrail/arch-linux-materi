# 06 - Git untuk konfigurasi (dotfiles) yang aman

## 1. Masalahnya

`~/.config` bukan hanya berisi file pengaturan. Tergantung aplikasi yang terpasang, di dalamnya bisa ada sesi login (browser, aplikasi pesan), kunci perangkat, token, cache, dan data game. Menjalankan `git add -A` di akar `~/.config` bisa memasukkan semuanya ke Git, dan `git push` bisa membocorkannya.

## 2. Solusi: .gitignore daftar putih

Semua diabaikan, hanya folder yang sengaja diizinkan yang ikut Git.

```
cp configs/git/config.gitignore ~/.config/.gitignore
cd ~/.config
git init
git branch -M main
git add -A
git commit -m "konfigurasi awal"
```

Isi `.gitignore` (`configs/git/config.gitignore`):

```
/*
!/.gitignore
!/hypr/
!/waybar/
!/rofi/
!/kitty/
!/zed/
/zed/*
!/zed/settings.json
!/zed/keymap.json
```

### Cara kerja

- `/*` berarti abaikan semuanya di tingkat `~/.config`.
- Awalan `!` membatalkan aturan ignore sebelumnya, jadi `!/hypr/` berarti folder `hypr` ikut ter-commit.
- **Urutan penting:** pola paling akhir menang, jadi `/*` ditulis lebih dulu.
- Untuk mengizinkan satu file di dalam folder: izinkan foldernya (`!/zed/`), abaikan isinya (`/zed/*`), lalu izinkan filenya (`!/zed/settings.json`). Git tidak bisa mengizinkan file di dalam folder yang sudah diabaikan.
- `.gitignore` tidak berlaku untuk file yang sudah terlacak. Hentikan pelacakan dengan `git rm --cached nama-file`.

## 3. Verifikasi

```
cd ~/.config
git ls-files                                # hanya .gitignore dan folder yang diizinkan
git status --short
git check-ignore -v folder-lain             # harus menunjukkan aturan /*
```

Menambah folder ke daftar putih: tambahkan satu baris `!/nama/` di bawah baris folder lain, lalu `git add -A && git commit -m "tambah nama"`.

## 4. Jika riwayat sudah memuat data sensitif

Jika `git ls-files` menampilkan folder di luar daftar putih, mulai ulang repo **setelah** `.gitignore` dibuat. Konfigurasi aktif tidak terhapus:

```
cd ~/.config
rm -rf .git
git init
git branch -M main
git add -A
git commit -m "konfigurasi bersih"
```

Jika repo lama pernah di-push ke layanan online, anggap isinya terekspos: ganti token atau kunci, logout dan tautkan ulang sesi aplikasi pesan, dan buat ulang pairing perangkat.

## 5. Sebelum push ke GitHub

- Gunakan repo **privat** untuk konfigurasi pribadi.
- Tinjau `git ls-files` sebelum push.
- Jangan menaruh API key di berkas konfigurasi. Kredensial Zed disimpan di keyring sistem, bukan di `settings.json`.
- Untuk repositori publik berisi materi seperti ini, ganti nama user, hostname, SSID, dan data lain yang bersifat pribadi dengan placeholder.

## 6. Alternatif: GNU Stow

Repo terpisah di `~/Dotfiles`, dengan symlink ke `~/.config`. **Pindahkan** (bukan salin) folder ke `~/Dotfiles/.config/` lebih dulu, baru jalankan `stow`, karena Stow berhenti saat menemukan folder asli di tujuan. Semua perintah `cd ~/.config && git ...` lalu diganti menjadi `cd ~/Dotfiles`. Untuk satu pemakai dan konfigurasi sekecil ini, daftar putih sudah cukup.

Pintasan opsional di `~/.bashrc`:

```
cfgc() { git -C ~/.config add -A && git -C ~/.config commit -m "$1"; }
```

Pemakaian: `cfgc "ubah warna waybar"`.

Lanjut ke [07 - Perawatan](07-perawatan.md).
