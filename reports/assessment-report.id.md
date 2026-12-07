# Laporan Network Security Assessment & Hardening

## 1. Lingkungan

| Item | Detail |
|---|---|
| Target | Ubuntu Server 26.04.1 LTS (`Falen-Vmware`), `192.168.82.129` di `ens37` |
| Interface lain | `ens33`, `192.168.61.129`, jaringan VMware terpisah yang memegang default route |
| Penguji | Kali Linux, `192.168.82.130` |
| Jaringan | `192.168.82.0/24`, lab VMware terisolasi |
| Tools | Nmap 7.99, curl, OpenSSH, UFW, Nginx, Lynis 3.1.6 |

Yang diperiksa: layanan TCP, autentikasi SSH, rule UFW, response header Nginx dan audit Lynis.

## 2. Cara pengujian

Baseline F-01 dan F-03 dibuat sengaja. Password SSH dinyalakan sementara untuk akun `nsa_test`, `server_tokens` diubah ke `on` dengan tiga header dikomentari, dan HTTP server Python dijalankan sementara di port 3000. Itu bukan setelan asli server. Rule UFW di F-02 sudah ada sebelumnya.

Setelah itu setelan SSH dan Nginx dikembalikan ke hardened, rule UFW dipersempit, lalu pengujian diulang. Opsi Nmap sama di kedua tahap ([`scripts/scan.sh`](../scripts/scan.sh)): scan TCP penuh `-p- -T4`, deteksi versi di port 22, 80 dan 3000, skrip algoritma dan metode autentikasi SSH, serta header HTTP lewat curl.

| Waktu (UTC+7) | Kegiatan |
|---|---|
| 4 Des, 20:41 sampai 22:12 | Capture baseline: UFW, SSH, Nginx, uji port 3000, Nmap, Lynis, login password, header HTTP |
| 5 Des, 07:29 sampai 08:12 | VM menyala, `unattended-upgrade` memasang update (transaksi terakhir selesai 08:12:17) |
| 5 Des, 10:55 sampai 10:56 | Setelan SSH dan Nginx hardened dicatat setelah dikembalikan |
| 5 Des, 14:16 sampai 14:17 | Rule UFW setelah perubahan, Lynis retest |
| 5 Des, 14:36 sampai 14:43 | Retest: port 3000, login SSH, header HTTP, Nmap |
| 5 Des, 14:56 | Capture kondisi akhir |
| 5 Des, 15:32 sampai 15:45 | Reboot, pengecekan sesudahnya, Lynis setelah reboot |

Jam kedua VM selisih sekitar 78 detik (Ubuntu lebih maju). Waktu dari VM yang berbeda perlu dibaca dengan selisih itu.

## 3. Hasil

Hasil tiap temuan ada di [F-01](../findings/ssh-hardening.id.md), [F-02](../findings/firewall-hardening.id.md) dan [F-03](../findings/nginx-hardening.id.md). Tabel ringkasnya ada di [README](../README.id.md).

![Hasil Nmap retest](../evidence/Screenshots/07-network-retest.png)

Severity adalah nilai proyek dari likelihood dan impact, bukan skor CVSS.

## 4. Perubahan antara baseline dan retest

Paket sistem ter-update antara Lynis baseline (4 Des, 22:05) dan Lynis retest (5 Des, 14:17). Riwayat apt mencatat transaksi `unattended-upgrade` pada 5 Des dan yang terakhir selesai pukul 08:12:17. Update otomatis dibiarkan menyala selama pengujian.

- Lynis menandai 152 paket sebagai vulnerable di baseline (PKGS-7392) dan 0 di retest. Tanda itu bukan bukti ada kerentanan yang bisa dieksploitasi.
- 155 paket berubah versi, termasuk Nginx `1.28.3-2ubuntu1.11` ke `1.28.3-2ubuntu1.14` dan paket kernel (`7.0.0-44` masuk, `7.0.0-34` keluar).
- Pukul 15:32 VM masih memakai kernel `7.0.0-38-generic` dan menunggu reboot. Setelah reboot (15:44) kernel jadi `7.0.0-44-generic`, SSH dan Nginx aktif, rule UFW sama, tidak ada listener di port 3000, dan Lynis tidak lagi meminta reboot.

| Lynis | Hardening index | Saran |
|---|---:|---:|
| Baseline, 4 Des | 64 | 47 |
| Retest, 5 Des | 68 | 45 |
| Setelah reboot, 5 Des | 69 | 45 |

Kenaikan indeks datang dari update paket dan perubahan konfigurasi sekaligus, jadi skor ini hanya konteks. Retest F-03 juga berjalan di paket Nginx yang sudah baru. Bukti: [`apt-history-tail.txt`](../evidence/comparison/apt-history-tail.txt), [`package-changes.txt`](../evidence/comparison/package-changes.txt), [`lynis-index.txt`](../evidence/comparison/lynis-index.txt), [`reboot-validation/`](../evidence/retest/reboot-validation/).

## 5. Kondisi akhir

Dari [`final-state.txt`](../evidence/retest/final-state.txt) (5 Des, 14:56):

- SSH dan Nginx aktif. UFW aktif dengan incoming default `deny`, port 22 dan 80 hanya dari `192.168.82.130`.
- SSH: password dan keyboard-interactive mati, root login mati, public key aktif, `MaxAuthTries 3`.
- Tidak ada listener di port 3000. Akun `nsa_test` dihapus pukul 14:54.
- Layanan lain yang listening tidak masuk tiga temuan dan tidak diperiksa: `cupsd` (loopback), `avahi-daemon` (UDP 5353), `chronyd` dan `systemd-resolved` (loopback).

## 6. Batasan

- Satu host di lab VMware, bukan pentest produksi.
- Hanya TCP. UDP tidak dipindai, padahal `avahi-daemon` listening di UDP 5353.
- Tanpa eksploitasi, tes aplikasi web atau validasi CVE per paket. Saran Lynis hanya rekomendasi.
- Retest F-02 tidak dijalankan dengan listener aktif, lihat [F-02](../findings/firewall-hardening.id.md).
- Update otomatis aktif selama pengujian dan memasang paket di antara dua tahap (bagian 4).

[English](assessment-report.md)
