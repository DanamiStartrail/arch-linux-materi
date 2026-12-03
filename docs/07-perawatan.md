# 07 - Perawatan sistem

## 1. Cara update yang benar

1. Baca `archlinux.org/news` sebelum update besar (kadang butuh langkah manual).
2. `sudo pacman -Syu` (snapshot pre dan post dibuat otomatis oleh snap-pac).
3. Periksa berkas `.pacnew`: `find /etc -name "*.pacnew"`.
4. Paket AUR (jika ada): `paru -Syu`.
5. `flatpak update` bila memakai Flatpak.
6. Reboot bila kernel, systemd, atau firmware ikut diperbarui.

**Jangan pernah:** `pacman -Sy` saja atau `pacman -Sy paket` (update parsial), mematikan laptop saat update, atau memakai `--overwrite` tanpa paham fungsinya.

## 2. Jadwal rutin

| Kapan | Tugas |
|---|---|
| Mingguan | `sudo pacman -Syu`, baca output, `systemctl --failed` |
| Bulanan | `sudo btrfs scrub start -B /`, `sudo pacman -Qdtq` (paket yatim), `df -h`, `journalctl -p 3 -b` |
| Setiap ubah konfigurasi | `git commit` di `~/.config` |
| Tiga bulanan | `fwupdmgr refresh && fwupdmgr get-updates` |
| Sebelum bepergian | Cadangkan `/home`, pastikan passphrase LUKS tercatat |

## 3. Snapshot (snapper)

```
sudo snapper -c root list                    # daftar
sudo snapper -c root create -d "keterangan"  # buat manual
sudo snapper -c root status 1..2             # perbedaan dua snapshot
sudo snapper -c root undochange 1..2         # kembalikan file ke kondisi snapshot 1
sudo snapper -c root delete 5                # hapus
sudo snapper -c root get-config              # batas jumlah snapshot
```

Snapshot hanya mencakup `/`. Rollback boot penuh perlu langkah manual dari live ISO.

## 4. Ruang disk dan kebersihan

```
sudo btrfs filesystem usage /
sudo journalctl --vacuum-size=200M
sudo docker system prune                     # baca peringatannya dulu
sudo pacman -Rns $(pacman -Qdtq)             # hapus paket yatim (periksa daftarnya dulu)
```

`paccache.timer` (bab 02) membersihkan cache paket otomatis.

## 5. Kesehatan sistem

```
systemctl --failed
journalctl -p 3 -b
sensors
sudo tlp-stat -s
lsblk -D
sudo systemctl status fstrim.timer
```

Kesehatan NVMe: `sudo pacman -S nvme-cli`, lalu `sudo nvme smart-log /dev/nvme0n1`.

## 6. Mirror

```
sudo cp /etc/pacman.d/mirrorlist /etc/pacman.d/mirrorlist.bak
sudo pacman -S reflector
sudo reflector --country Indonesia,Singapore --protocol https --sort rate --save /etc/pacman.d/mirrorlist
```

## 7. Cadangan

- **Konfigurasi:** repo Git di `~/.config` (bab 06), disalin berkala ke media atau remote privat.
- **Header LUKS:** `sudo cryptsetup luksHeaderBackup /dev/nvme0n1p2 --header-backup-file luks-header.img`. Simpan di flashdisk, bukan di laptop.
- **Data `/home`:** `rsync -aAXv --delete ~/ /mnt/backup/` ke disk eksternal.
- **Passphrase LUKS:** tidak ada cara memulihkannya. Simpan di password manager.

## 8. BlackArch dan Docker

- Pasang tool per paket. Urutan `/etc/pacman.conf` harus `[core]`, `[extra]`, lalu `[blackarch]` paling akhir.
- Docker: gunakan `sudo docker`; menambah user ke grup `docker` setara akses root.

Lanjut ke [08 - Pemulihan](08-pemulihan.md).
