# 04 - Kustomisasi Hyprland

Bab ini mengajarkan cara mengubah pintasan, tampilan, tema, wallpaper, dan layar. File acuan ada di folder `configs/`.

## 1. Alur kerja yang aman

Gunakan urutan ini setiap kali mengubah konfigurasi:

1. **Simpan titik aman** (lihat bab 06): `cd ~/.config && git add -A && git commit -m "sebelum ubah X"`.
2. Buka **terminal kedua** sebagai cadangan, lalu edit dengan `nvim`.
3. Simpan. Hyprland memuat ulang `hyprland.lua` otomatis.
4. Jalankan `hyprctl configerrors`. Kosong berarti aman.
5. Rusak? `cd ~/.config && git restore hypr/hyprland.lua`. Bagus? `git commit -am "ubah X"`.

Perintah nvim minimal: `i` (mengetik), `Esc`, `:wq` (simpan dan keluar), `:q!` (keluar tanpa simpan), `/kata` (cari), `dd` (hapus baris), `u` (urungkan).

Cara memuat ulang per program:

| Program | Cara |
|---|---|
| Hyprland | Otomatis saat file disimpan |
| Waybar | `pkill waybar; waybar &` |
| kitty | `Ctrl + Shift + F5` atau jendela baru |
| rofi | Langsung (dibaca tiap dibuka) |
| hypridle | `pkill hypridle; hypridle &` |

## 2. Anatomi hyprland.lua

```lua
local mainMod = "SUPER"                          -- variabel
hl.monitor({ ... })                              -- layar
hl.env("NAMA", "nilai")                          -- environment
hl.on("hyprland.start", function() ... end)      -- autostart
hl.config({ general = {...}, decoration = {...} })
hl.curve(...); hl.animation({...})               -- animasi
hl.window_rule({...})                            -- aturan jendela
hl.bind("SUPER + Q", ...)                        -- pintasan
```

Aturan Lua: komentar diawali `--`, teks dalam tanda kutip, tabel dalam `{ }` dengan koma antar item, `..` menyambung teks. Kurung atau koma yang kurang bisa membuat file gagal dimuat.

## 3. Pintasan

Format: `hl.bind("MODIFIER + TOMBOL", aksi, { opsi })`

- **Modifier:** `SUPER`, `SHIFT`, `CTRL`, `ALT`.
- **Tombol:** huruf, `Return`, `space`, `Print`, `left/right/up/down`, `F1`..., `mouse:272` (kiri), `mouse:273` (kanan), `mouse_up/mouse_down`, serta tombol media seperti `XF86AudioMute`.
- **Cari nama tombol:** `sudo pacman -S wev`, jalankan `wev`, lalu tekan tombol dan lihat `sym`.
- **Opsi:** `{ locked = true }` (jalan saat terkunci), `{ repeating = true }` (tahan tombol), `{ mouse = true }` (drag).

Aksi yang dipakai di konfigurasi:

| Aksi | Fungsi |
|---|---|
| `hl.dsp.exec_cmd("perintah")` | Jalankan program |
| `hl.dsp.window.close()` | Tutup jendela |
| `hl.dsp.window.float({ action = "toggle" })` | Mengambang atau tidak |
| `hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" })` | Layar penuh |
| `hl.dsp.window.move({ workspace = 3 })` | Pindahkan jendela |
| `hl.dsp.window.drag()` / `.resize()` | Geser atau ubah ukuran (dengan `{ mouse = true }`) |
| `hl.dsp.focus({ direction = "left" })` | Pindah fokus |
| `hl.dsp.focus({ workspace = 3 })` | Pindah workspace |

Contoh menambah pintasan (tempel di akhir `hyprland.lua`):

```lua
hl.bind(mainMod .. " + B", hl.dsp.exec_cmd("firefox"))
hl.bind(mainMod .. " + Print", hl.dsp.exec_cmd("grim - | wl-copy"))
hl.bind(mainMod .. " + Tab", hl.dsp.exec_cmd("rofi -show window"))
```

Mengubah: ganti string tombol. Menghapus: hapus baris atau awali `--`. Cek bentrok: `hyprctl binds | grep -i "b"`.

### Daftar pintasan di Super + H

Daftar bantuan membaca file teks `~/.config/hypr/pintasan.txt` (satu baris per pintasan) dan menampilkannya lewat rofi dengan tema transparan `help.rasi`. Setiap pintasan baru harus ditambahkan ke dua tempat: `hyprland.lua` dan `pintasan.txt`.

Skrip bantu `configs/bin/tambah-pintasan` merapikan kolom dan menolak duplikat:

```
mkdir -p ~/.local/bin
cp configs/bin/tambah-pintasan ~/.local/bin/
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc
source ~/.bashrc
tambah-pintasan "Super + B" "Firefox"
```

Urutan empat langkah untuk pintasan baru: commit titik aman, tambah `hl.bind`, jalankan `hyprctl configerrors` lalu uji tombolnya, lalu `tambah-pintasan` dan commit. Jika daftar melebihi 20 baris, naikkan `lines` di `help.rasi`.

## 4. Aturan jendela

```lua
hl.window_rule({
    name = "nama-unik",
    match = { class = "^regex$" },
    float = true,
})
```

Cari `class` jendela dengan `hyprctl clients | grep -E "class|title"`. Efek yang dipakai di konfigurasi ini: `workspace`, `fullscreen`, `suppress_event`. Efek lain (`float`, `no_focus`, `move`, `border_size`, `rounding`) tersedia; daftar lengkap ada di halaman Window Rules di `wiki.hypr.land`. Setiap rule perlu `name` yang unik.

```lua
-- pavucontrol selalu mengambang
hl.window_rule({
    name = "float-pavucontrol",
    match = { class = "^org.pulseaudio.pavucontrol$" },
    float = true,
})

-- Firefox selalu di workspace 2
hl.window_rule({
    name = "firefox-ws2",
    match = { class = "^firefox$" },
    workspace = "2",
})
```

Rule btop di konfigurasi (`class` `btop-monitor`, workspace `9 silent`, layar penuh) adalah contoh nyata: kitty dijalankan dengan `--class btop-monitor`, lalu rule memindahkannya ke workspace 9 secara senyap.

## 5. Tampilan

| Opsi (di `hl.config`) | Nilai | Arti |
|---|---|---|
| `general.gaps_in` | 3 | Jarak antar jendela |
| `general.gaps_out` | 6 | Jarak ke tepi layar |
| `general.border_size` | 2 | Tebal border (px) |
| `decoration.rounding` | 0 | Sudut membulat |

Warna border memakai `rgba(RRGGBBAA)`. Gradien: `active_border = { colors = {"rgba(33ccffee)", "rgba(00ff99ee)"}, angle = 45 }`.

Blur, bayangan, dan transparansi dimatikan demi kinerja iGPU. Untuk menyalakan:

```lua
decoration = {
    rounding = 8,
    active_opacity = 0.95,
    inactive_opacity = 0.9,
    blur   = { enabled = true, size = 3, passes = 1 },
    shadow = { enabled = true, range = 4, render_power = 3, color = 0xee1a1a1a },
},
```

### Animasi

`speed` bersatuan desidetik: `speed = 2` berarti 0,2 detik.

```lua
hl.curve("snap", { type = "bezier", points = { {0.25, 1}, {0.5, 1} } })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 2, bezier = "snap", style = "popin 90%" })
```

`leaf` umum: `global`, `windows`, `windowsIn`, `windowsOut`, `fade`, `border`, `workspaces`, `layers`. `style` umum: `popin 90%`, `fade`, `slide`. Matikan semua dengan `animations = { enabled = false }`.

### Font

Ganti font di tiga tempat: `kitty.conf` (`font_family`), `style.css` (`font-family`), `config.rasi` (`font`). Cek nama font dengan `fc-list | grep -i nama`.

## 6. Monitor dan workspace

```lua
hl.monitor({ output = "eDP-1", disabled = true })
hl.monitor({ output = "HDMI-A-1", mode = "preferred", position = "0x0", scale = "1" })
```

- Nama layar: `hyprctl monitors all`. Resolusi manual: `mode = "1920x1080@60"`. Layar kedua di kanan: `position = "1920x0"`.
- Menghidupkan layar internal lagi: hapus baris `disabled`.
- **Darurat** (layar internal dimatikan dan monitor eksternal tidak ada): dari TTY, `sed -i '/eDP-1/d' ~/.config/hypr/hyprland.lua`, lalu mulai ulang Hyprland.
- Jika workspace tertentu (misalnya 9) tampak "kosong", periksa apakah jendelanya muncul di layar lain: kursor yang berpindah ke layar mati menandakan hal itu.

## 7. Autostart dan environment

Tambah program di dalam `hl.on("hyprland.start", ...)` dengan `hl.exec_cmd("perintah")`. Autostart hanya berjalan saat Hyprland dimulai, bukan saat konfigurasi dimuat ulang. Variabel lingkungan: `hl.env("NAMA", "nilai")`.

## 8. Tema dan palet

Palet Catppuccin Mocha yang dipakai:

| Peran | Hex |
|---|---|
| Latar | `#1e1e2e` |
| Permukaan | `#313244` |
| Permukaan 2 / border pasif | `#45475a` |
| Teks | `#cdd6f4` |
| Aksen (lavender) | `#b4befe` |
| Redup | `#6c7086` |
| Merah | `#f38ba8` |
| Kuning | `#f9e2af` |

Warna tersebar di `hyprland.lua`, `style.css`, `config.rasi`, `help.rasi`, `wallpaper.rasi`, `kitty.conf` (format hex), dan `hyprlock.conf` (format `rgb(r, g, b)` desimal).

### Contoh: ganti ke Nord

```
cd ~/.config && git add -A && git commit -m "sebelum tema nord"

sed -i 's/1e1e2e/2e3440/g; s/313244/3b4252/g; s/45475a/4c566a/g; s/cdd6f4/d8dee9/g; s/b4befe/88c0d0/g; s/6c7086/4c566a/g; s/f38ba8/bf616a/g; s/f9e2af/ebcb8b/g' hypr/hyprland.lua waybar/style.css rofi/config.rasi rofi/help.rasi rofi/wallpaper.rasi kitty/kitty.conf
```

Untuk `hyprlock.conf`, ubah angka desimal manual: `rgb(30, 30, 46)` menjadi `rgb(46, 52, 64)`, `rgb(205, 214, 244)` menjadi `rgb(216, 222, 233)`, `rgb(180, 190, 254)` menjadi `rgb(136, 192, 208)`. Muat ulang Waybar dan buka kitty baru. Kembali ke tema lama: `git restore .`.

Untuk tema lain, ambil delapan warna dari palet pilihan dan petakan hex lama ke hex baru dengan pola `sed` yang sama. Untuk kitty, `kitten themes` menyediakan banyak tema siap pakai.

## 9. Waybar

Modul diatur di `modules-left`, `modules-center`, `modules-right`. Modul umum: `clock`, `cpu`, `memory`, `network`, `pulseaudio`, `battery`, `tray`, `temperature`, `backlight`, `disk`, `bluetooth`, `hyprland/workspaces`, `hyprland/window`.

```
"modules-right": ["temperature", "cpu", "memory", "network", "pulseaudio", "battery", "tray"],
"temperature": { "format": "{temperatureC} C" },
```

Bar di bawah: `"position": "bottom"`. Selalu tampil: hapus `"start_hidden": true`. Muat ulang: `pkill waybar; waybar &`. Debug: `waybar -l debug`. `Super + M` mengirim sinyal `SIGUSR1` untuk menampilkan atau menyembunyikan bar. Gaya diatur di `style.css` dengan selektor seperti `#cpu` dan `#battery.warning`. Perhatikan koma di JSON.

## 10. Rofi dan kitty

- `config.rasi`: `modi` (mode), `show-icons`, warna di blok `* { ... }`, ukuran di `window { width }` dan `listview { lines }`. Mode lain: `rofi -show run`, `rofi -show window`.
- `help.rasi`: tema daftar pintasan. Transparansi lewat akhiran alfa pada `bg: #1e1e2ed9` (`ff` buram penuh, `99` lebih transparan).
- kitty: `font_size`, `background_opacity 0.9` (tembus pandang), `window_padding_width`. `Ctrl + Shift + C/V` salin dan tempel, `Ctrl + Shift + T` tab baru, `Ctrl + Shift + F5` muat ulang konfigurasi.

## 11. Wallpaper dengan animasi (awww)

`awww` (penerus `swww`) adalah daemon wallpaper Wayland dengan banyak efek transisi. Skrip `configs/hypr/scripts/wallpaper.sh` membungkusnya: pilih gambar dengan thumbnail di rofi, pilih animasi pergantian dan animasi login, serta wallpaper acak. Pilihan tersimpan di `~/.config/hypr/wallpaper.conf`.

```
sudo pacman -S --needed awww libnotify imagemagick
mkdir -p ~/Pictures/Wallpapers ~/.config/hypr/scripts
cp configs/hypr/scripts/wallpaper.sh ~/.config/hypr/scripts/
chmod +x ~/.config/hypr/scripts/wallpaper.sh
magick -size 1920x1080 gradient:#1e1e2e-#b4befe ~/Pictures/Wallpapers/lavender.png
```

Pintasan (sudah ada di `hyprland.lua`):

| Pintasan | Fungsi |
|---|---|
| `Super + W` | Pilih wallpaper (grid thumbnail) |
| `Super + Shift + W` | Pilih animasi pergantian |
| `Super + Ctrl + W` | Wallpaper acak |
| `Super + Alt + W` | Pilih animasi saat login |

Efek transisi: `simple`, `fade`, `left`, `right`, `top`, `bottom`, `wipe`, `wave`, `grow`, `center`, `any`, `outer`, `random`, `none`. `simple` mengabaikan durasi. Saran: `grow` atau `wipe` untuk login, `fade` untuk pergantian. Atur kecepatan lewat `DURATION` di `wallpaper.conf`.

Masalah umum: grid kosong (folder `~/Pictures/Wallpapers` kosong atau format tidak didukung), animasi tidak terlihat (gambar sama dengan sebelumnya), daemon tidak jalan (`pgrep -x awww-daemon`, lalu jalankan `wallpaper.sh init`). Jangan menjalankan `swaybg` atau `hyprpaper` bersamaan dengan awww.

> Catatan: skrip ini disusun dari dokumentasi awww dan belum diuji menyeluruh oleh penyusun materi. Uji setiap pintasan setelah memasangnya.

## 12. Kunci layar dan idle

- `hyprlock.conf` berisi blok `background`, `label` (jam), dan `input-field` (kolom password). Gambar latar: tambahkan `path = /jalur/gambar.png` pada blok `background`.
- `hypridle.conf`: `listener { timeout = 300 ... }` mengunci setelah 300 detik. Tidur otomatis tersedia sebagai blok yang diberi komentar.
- Video yang sedang diputar menahan idle, jadi layar tidak terkunci otomatis selama itu.
- **Uji sebelum mengandalkannya:** jalankan `hyprlock`, ketik password, dan pastikan layar terbuka kembali.
- **Macet di layar kunci:** `Ctrl + Alt + F2`, login, `pkill Hyprland`.
- Perintah mematikan layar lewat `hyprctl dispatch dpms` berubah sintaksnya di era Lua; cek wiki sebelum memakainya.

Lanjut ke [05 - Lingkungan kerja](05-lingkungan-kerja.md).
