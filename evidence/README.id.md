# Indeks Evidence

Output mentah disimpan apa adanya. File di `comparison/` diturunkan dari file mentah, perintahnya ada di bagian atas tiap file.

| Lokasi | Isi |
|---|---|
| [`environment.md`](environment.md) | Host, alamat dan interface lab |
| `baseline/ssh/` | Setelan SSH efektif, login password `nsa_test`, pemeriksaan SSH Nmap |
| `baseline/firewall/` | Rule UFW, listener port 3000, uji akses dari Kali |
| `baseline/nginx/` | Header HTTP dan baris konfigurasi Nginx |
| `baseline/nmap/` | Scan TCP penuh, deteksi layanan, pemeriksaan SSH, header HTTP, run log |
| `baseline/lynis/` | Output konsol dan `report.dat` Lynis |
| `retest/ssh/` | Setelan SSH efektif, login key, percobaan password, jurnal Ubuntu untuk akun uji |
| `retest/firewall/` | Rule UFW setelah perubahan, probe port 3000 |
| `retest/nginx/` | Header HTTP dan baris konfigurasi Nginx |
| `retest/nmap/` | Pemeriksaan Nmap yang sama dengan baseline, run log |
| `retest/lynis/` | Output konsol dan `report.dat` Lynis |
| `retest/final-state.txt` | Interface, port listening, UFW, SSH, Nginx, akun uji dan kondisi port 3000 |
| `retest/reboot-validation/` | Kondisi sebelum dan sesudah reboot, plus Lynis setelah reboot |
| `comparison/` | Diff Nmap, header dan SSH, [`lynis-index.txt`](comparison/lynis-index.txt), [`package-changes.txt`](comparison/package-changes.txt) dan [`apt-history-tail.txt`](comparison/apt-history-tail.txt) |
| `Screenshots/` | Tujuh screenshot, daftarnya di bawah |

## Screenshot

Kotak merah ditambahkan setelah capture untuk menandai baris yang relevan. Teksnya tidak diubah.

| File | Isi |
|---|---|
| `01-ssh-baseline-password.png` | Login password sebelum perbaikan (isi `password-login.txt` dengan baris judul) |
| `02-ssh-retest-authentication.png` | Login key dan percobaan password saat retest |
| `03-firewall-baseline-port-3000.png` | Uji akses port 3000 sebelum perbaikan |
| `04-firewall-retest-port-3000.png` | Timeout dan `filtered` di port 3000 saat retest |
| `05-nginx-baseline-headers.png` | Header sebelum perbaikan (isi `http-headers.txt` dengan baris judul) |
| `06-nginx-retest-headers.png` | Header saat retest |
| `07-network-retest.png` | Port, metode SSH dan layanan dari Nmap retest |

## Catatan

- `baseline/ssh/` dan `baseline/nginx/` berisi capture manual pertama. `baseline/nmap/` berisi run lewat skrip beberapa menit kemudian, jadi file yang mirip hanya beda waktu.
- `baseline/nginx/nginx-config-before.txt` adalah dump lengkap `nginx -T` yang menampilkan `server_tokens off` dan tiga header, yaitu konfigurasi hardened sebelum baseline diubah.
- File `report.dat` Lynis memuat nama host, alamat dan daftar lengkap paket.

[English](README.md)
