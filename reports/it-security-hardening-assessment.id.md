# Laporan Network Security Assessment

## 1. Ringkasan

Penilaian dilakukan pada Ubuntu Server `192.168.82.129` menggunakan Kali Linux `192.168.82.130` dalam jaringan VMware `192.168.82.0/24`.

Fokus audit:
- Pemeriksaan port dan service yang terbuka.
- Review konfigurasi SSH dan UFW.
- Hardening Nginx dan pemeriksaan HTTP headers.
- Verifikasi setelah perubahan.

Pengujian utama dilakukan pada 24 Oktober 2026. Bukti konfigurasi dan hasil pengujian tersedia di folder [`../evidence/`](../evidence/).

## 2. Hasil Pemindaian

Reconnaissance pada 10 September 2026 menemukan SSH di TCP/22 dan mengidentifikasi OpenSSH `10.2p1 Ubuntu 2ubuntu3.6`. Hasil awal tersimpan di [`../recon/ssh-open-scan.txt`](../recon/ssh-open-scan.txt) dan [`../recon/ssh-version-scan.txt`](../recon/ssh-version-scan.txt).

Pemindaian pada 24 Oktober 2026 menunjukkan:

| Port | Hasil |
|---|---|
| TCP/22 | `open` — SSH |
| TCP/80 | `open` — HTTP/Nginx |
| TCP/3000 | `closed` |
| 65.532 port lainnya | `filtered` |

![Nmap service scan](../evidence/Screenshots/service-scan.png)

![Full TCP scan](../evidence/Screenshots/tcp-scan.png)

Output: [`service-scan.nmap`](../evidence/service-scan.nmap) dan [`tcp-scan.nmap`](../evidence/tcp-scan.nmap).

## 3. Hasil Hardening

### F-01 — SSH

Catatan awal proyek menyebut password authentication aktif, `PermitRootLogin prohibit-password`, dan `MaxAuthTries 6`.

Konfigurasi efektif setelah hardening:

| Parameter | Nilai |
|---|---|
| `PasswordAuthentication` | `no` |
| `KbdInteractiveAuthentication` | `no` |
| `PermitRootLogin` | `no` |
| `PubkeyAuthentication` | `yes` |
| `MaxAuthTries` | `3` |

`sshd -t` berhasil dan service SSH aktif. Uji public-key authentication dari Kali juga berhasil untuk akun `user`, dengan output `SSH_KEY_AUTH_SUCCESS` dan exit status `0`.

![SSH configuration](../evidence/Screenshots/ssh-configuration.png)

![SSH key authentication](../evidence/Screenshots/ssh-key-authentication.png)

Bukti: [`ssh-hardening.txt`](../evidence/ssh-hardening.txt). File `ssh-key-authentication.txt` memiliki exit-status field kosong; screenshot menjadi bukti login yang berhasil.

### F-02 — UFW

Catatan proyek menyebut UFW sebelumnya tidak aktif. Saat audit, UFW sudah aktif dengan incoming default `deny`, outgoing default `allow`, dan routed traffic `disabled`.

Aturan dari subnet `192.168.82.0/24`:

| Port | Service | Action |
|---|---|---|
| TCP/22 | SSH | Allow |
| TCP/80 | HTTP/Nginx | Allow |
| TCP/3000 | Untuk proyek lanjutan | Allow |

TCP/3000 belum memiliki service yang listening, sehingga Nmap menandainya `closed`. Jika aplikasi dijalankan, port tersebut dapat diakses dari seluruh subnet lab.

![UFW status](../evidence/Screenshots/ufw-status.png)

Bukti: [`ufw-configuration.txt`](../evidence/ufw-configuration.txt).

### F-03 — Nginx

Catatan awal menyebut header `Server` menampilkan `nginx/1.28.3 (Ubuntu)`. Konfigurasi saat ini menggunakan `server_tokens off`. Nginx aktif dan `nginx -t` berhasil.

Respons HTTP menunjukkan `200 OK`, `Server: nginx`, serta tiga security headers:

- `X-Content-Type-Options: nosniff`
- `X-Frame-Options: SAMEORIGIN`
- `Referrer-Policy: Strict-origin-when-cross-origin`

![Nginx configuration](../evidence/Screenshots/nginx-configuration.png)

![HTTP response headers](../evidence/Screenshots/http-headers.png)

Bukti: [`nginx-configuration.txt`](../evidence/nginx-configuration.txt) dan [`http-headers.txt`](../evidence/http-headers.txt).

## 4. Prosedur Perubahan dan Validasi

Perintah berikut dapat digunakan untuk backup dan memvalidasi konfigurasi sebelum reload. Jalankan dari Ubuntu Server.

### SSH

```bash
sudo cp -a /etc/ssh/sshd_config "/etc/ssh/sshd_config.backup.$(date +%Y%m%d-%H%M%S)"
sudoedit /etc/ssh/sshd_config
sudo sshd -t
sudo systemctl reload ssh
sudo systemctl is-active ssh
sudo sshd -T | grep -E '^(permitrootlogin|maxauthtries|pubkeyauthentication|passwordauthentication|kbdinteractiveauthentication) '
```

Pastikan `sshd -t` berhasil sebelum reload. Saat menguji login baru, biarkan sesi SSH yang sedang aktif tetap terbuka.

### UFW

```bash
sudo tar -czf "$HOME/ufw-backup-$(date +%Y%m%d-%H%M%S).tar.gz" -C / etc/ufw
sudo ufw status numbered
sudo ufw show added
```

Jika TCP/3000 sudah tidak dibutuhkan:

```bash
sudo ufw delete allow from 192.168.82.0/24 to any port 3000 proto tcp
sudo ufw status verbose
```

### Nginx

```bash
sudo cp -a /etc/nginx "/etc/nginx.backup.$(date +%Y%m%d-%H%M%S)"
sudoedit /etc/nginx/nginx.conf
sudo nginx -t
sudo systemctl reload nginx
sudo systemctl is-active nginx
curl -sS -D - -o /dev/null http://127.0.0.1/
```

Jalankan reload hanya setelah `nginx -t` berhasil. Inventaris backup mencatat file backup SSH tersedia, sedangkan backup Nginx tidak ditemukan pada lokasi yang diperiksa.

## 5. Rekap Verifikasi

| Pemeriksaan | Hasil |
|---|---|
| SSH syntax | Lulus |
| SSH service | Aktif |
| SSH public-key login | Berhasil untuk `user` |
| TCP/22 | `open` |
| UFW | Aktif; incoming default `deny` |
| Nginx syntax | Lulus |
| Nginx service | Aktif |
| HTTP response | `200 OK` |
| HTTP security headers | Tiga header terdeteksi |
| TCP/3000 | `closed` |

## 6. Kesimpulan

Hardening mengubah konfigurasi SSH, mengaktifkan UFW dengan default incoming `deny`, dan mengurangi informasi versi Nginx pada HTTP response. Pengujian juga mengonfirmasi public-key login berhasil, Nginx melayani request dengan `200 OK`, dan hanya TCP/22 serta TCP/80 yang terdeteksi terbuka.

Aturan TCP/3000 masih ada untuk kebutuhan proyek lanjutan. Tinjau dan hapus aturan tersebut jika port sudah tidak digunakan.

[English version](it-security-hardening-assessment.md)
