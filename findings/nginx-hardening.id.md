# Nginx Hardening

Nginx pada Ubuntu Server `192.168.82.129` diuji dari Kali Linux `192.168.82.130`.

## Konfigurasi

Nginx aktif dan `nginx -t` berhasil. Konfigurasi menggunakan `server_tokens off` dan tiga HTTP security headers:

- `X-Content-Type-Options: nosniff`
- `X-Frame-Options: SAMEORIGIN`
- `Referrer-Policy: Strict-origin-when-cross-origin`

Detailnya ada di [`../evidence/nginx-configuration.txt`](../evidence/nginx-configuration.txt).

![Nginx configuration](../evidence/Screenshots/nginx-configuration.png)

## Uji HTTP

Endpoint mengembalikan `HTTP/1.1 200 OK`. Header yang terlihat:

```http
Server: nginx
X-Content-Type-Options: nosniff
X-Frame-Options: SAMEORIGIN
Referrer-Policy: Strict-origin-when-cross-origin
```

Hasil lengkap: [`../evidence/http-headers.txt`](../evidence/http-headers.txt).

![HTTP response headers](../evidence/Screenshots/http-headers.png)

## Hasil

`server_tokens off` menyembunyikan versi lengkap Nginx dari header `Server`. Ketiga security headers juga muncul pada respons yang diuji.

Catatan proyek menyebut versi Nginx sebelumnya tampil sebagai `nginx/1.28.3 (Ubuntu)`.

[English version](nginx-hardening.md)
