# Penilaian Hardening Keamanan Nginx

## Ruang lingkup

Nginx pada Ubuntu Server `192.168.82.129`, dinilai dari Kali Linux `192.168.82.130` dalam lab VMware.

## Temuan historis

Catatan proyek awal menyebutkan bahwa header HTTP `Server` sebelumnya mengungkapkan `nginx/1.28.3 (Ubuntu)`. Audit saat ini memverifikasi kondisi setelah hardening. Respons HTTP mentah dari kondisi awal tidak terdapat dalam arsip audit saat ini, sehingga kondisi sebelum hardening dilaporkan sebagai dokumentasi historis proyek, bukan sebagai bukti yang divalidasi ulang.

## Validasi konfigurasi saat ini

Bukti audit [`../evidence/nginx-configuration.txt`](../evidence/nginx-configuration.txt) mencatat bahwa Nginx aktif dan `nginx -t` berhasil. Konfigurasi efektif mencakup `server_tokens off` serta header berikut:

- `X-Content-Type-Options: nosniff`
- `X-Frame-Options: SAMEORIGIN`
- `Referrer-Policy: Strict-origin-when-cross-origin`

![Konfigurasi Nginx dan validasi sintaks](../evidence/Screenshots/nginx-configuration.png)

## Verifikasi HTTP

Respons saat ini pada [`../evidence/http-headers.txt`](../evidence/http-headers.txt) mengembalikan `HTTP/1.1 200 OK`, `Server: nginx`, dan tiga header keamanan di atas. Ejaan dan kapitalisasi header dipertahankan sesuai hasil pengamatan.

![Verifikasi header respons HTTP](../evidence/Screenshots/http-headers.png)

## Penilaian

Bukti saat ini mendukung bahwa Nginx tetap tersedia, validasi sintaks konfigurasi berhasil, pengungkapan versi dikurangi pada header HTTP `Server`, dan header keamanan yang disebutkan tersedia. Header tersebut merupakan kontrol defense-in-depth dan tidak dengan sendirinya membuktikan bahwa seluruh aplikasi web aman.
