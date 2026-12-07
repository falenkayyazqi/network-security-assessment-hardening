# Skrip Scan

`scan.sh` mengumpulkan evidence Nmap dan header respons HTTP untuk satu tahap (`baseline` atau `retest`) dengan opsi yang sama setiap kali.

Jalankan dari Kali. Skrip membutuhkan `nmap`, `curl`, `sudo`, dan username SSH:

```bash
TARGET="192.168.82.129" SSH_USER="user" bash scripts/scan.sh baseline
TARGET="192.168.82.129" SSH_USER="user" bash scripts/scan.sh retest
```

Atur `TARGET` ke alamat IPv4 host lab dan `SSH_USER` ke akun pengujian. Skrip memvalidasi alamat IPv4 sebelum melakukan pemindaian. Output masuk ke `~/nsa-work/evidence/<tahap>/nmap/` dan perlu disalin ke `evidence/<tahap>/nmap/` di repository.

Skrip menjalankan scan TCP penuh (`-p- -T4`), deteksi versi pada port 22, 80, dan 3000, skrip Nmap `ssh2-enum-algos` dan `ssh-auth-methods`, serta satu request `curl` untuk mengambil header HTTP.

Jalankan hanya terhadap sistem milik sendiri atau sistem yang pengujiannya telah diizinkan secara eksplisit.

[English](README.md)
