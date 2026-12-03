# 09 - Lab keamanan: OpenSCAP di Docker

OpenSCAP memeriksa kepatuhan konfigurasi sistem terhadap standar (CIS, STIG, dan lainnya) dan menghasilkan laporan. Paket `openscap` di Arch hanya tersedia di AUR. Jalur yang lebih aman dan bersih adalah menjalankannya **di dalam container** distro yang didukung konten resminya, sehingga paket AUR tidak perlu dipasang di laptop.

Lab ini memindai image AlmaLinux 9, bukan sistem Arch Anda. Untuk mengaudit Arch sendiri, gunakan `lynis` dan `arch-audit` dari repo resmi.

## 1. Siapkan

```
mkdir -p ~/oscap-lab/hasil && cd ~/oscap-lab
cp /LOKASI/REPO/lab/openscap/Dockerfile .
cp /LOKASI/REPO/lab/openscap/env.sh hasil/
sudo docker build -t oscap-lab .
```

## 2. Jalankan container

```
sudo docker run -it --rm -v "$PWD/hasil":/hasil oscap-lab
```

Tanpa `--privileged` dan tanpa mount `docker.sock` atau folder sistem. Hanya folder `hasil` yang terhubung ke laptop. `--rm` menghapus container saat Anda keluar.

## 3. Mengenal konten

Di dalam container:

```
source /hasil/env.sh
oscap --version
ls /usr/share/xml/scap/ssg/content/
oscap info --profiles $CONTENT
```

Variabel shell **hilang** setiap container baru. Jika `$CONTENT` atau `$PROFIL` kosong, perintah `oscap` akan salah mengurai argumen (misalnya `--fix-type bash` dianggap nama file). Simpan di `env.sh` dan `source` setiap sesi baru.

**ID profil** adalah bagian *sebelum* tanda titik dua pada hasil `oscap info --profiles`, misalnya `xccdf_org.ssgproject.content_profile_cis_server_l1`. Untuk demo, CIS Level 1 Server adalah pilihan yang umum dikenal. Untuk waktu pindai singkat, pilih `anssi_bp28_minimal`. Hindari `stig_gui` (butuh antarmuka grafis) serta profil yang bergantung pada kernel atau partisi.

Pesan `WARNING ... --fetch-remote-resources` aman diabaikan. Itu berarti definisi kerentanan eksternal tidak diunduh.

## 4. Pemindaian

```
oscap xccdf eval --profile $PROFIL --results /hasil/hasil.xml --report /hasil/laporan.html $CONTENT
```

Status aturan: **pass** (sesuai), **fail** (belum sesuai), **notapplicable** (tidak relevan di sistem ini).

## 5. Laporan dan skrip perbaikan

```
oscap xccdf generate fix --profile $PROFIL --fix-type bash --output /hasil/perbaikan.sh $CONTENT
head -30 /hasil/perbaikan.sh
```

Setelah keluar dari container:

```
sudo chown -R $USER ~/oscap-lab/hasil
firefox ~/oscap-lab/hasil/laporan.html
```

Laporan HTML memuat skor, daftar aturan, serta deskripsi, alasan, dan langkah perbaikan tiap aturan. Jangan menjalankan skrip perbaikan di sistem sungguhan tanpa meninjaunya.

## 6. Bersihkan

```
sudo docker rmi oscap-lab
```

## Batasan

- Container berbagi kernel dengan laptop, sehingga aturan yang memeriksa kernel, bootloader, partisi, atau SELinux akan gagal atau tidak berlaku.
- Hasil memindai image, bukan keamanan laptop Anda.
- Konten pemindaian dibuat untuk keluarga RHEL; profil resmi untuk Arch tidak tersedia.

## Saran alur demonstrasi (video atau presentasi)

1. Tujuan dan gambaran OpenSCAP.
2. Dockerfile dan alasan memakai container.
3. `oscap info` dan daftar profil.
4. `oscap xccdf eval`.
5. Membaca laporan HTML (skor, aturan gagal, remediasi).
6. Skrip perbaikan dan penutup (sebutkan batasan container).

Siapkan image sebelum merekam, jalankan `sudo -v` agar password tidak diketik di depan kamera, dan latih sekali penuh untuk mencatat nama berkas konten dan ID profil.

Lanjut ke [10 - Referensi](10-referensi.md).
