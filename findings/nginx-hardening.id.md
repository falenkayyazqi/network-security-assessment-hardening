# F-03: Versi Nginx terlihat dan header keamanan kosong

Severity: Low. Status: diperbaiki.

Versi lengkap memberi tahu pihak luar software apa yang jalan. Header yang kosong membuat beberapa perlindungan di sisi browser tidak aktif. Dampaknya terbatas dan tidak memberi akses langsung ke sistem.

## Sebelum (4 Des)

Dibuat sengaja untuk pengujian: `server_tokens on` dan tiga baris `add_header` dikomentari. Hasilnya `Server: nginx/1.28.3` tanpa `X-Content-Type-Options`, `X-Frame-Options` dan `Referrer-Policy`.

![Header sebelum perbaikan](../evidence/Screenshots/05-nginx-baseline-headers.png)

## Perbaikan

`server_tokens off`, ditambah tiga header: `X-Content-Type-Options: nosniff`, `X-Frame-Options: SAMEORIGIN` dan `Referrer-Policy: Strict-origin-when-cross-origin`.

## Retest (5 Des)

Respons tetap `200 OK` dengan `Server: nginx` dan ketiga header. `server_tokens off` hanya menyembunyikan versi, header `Server` tetap dikirim. Retest berjalan di Nginx `1.28.3-2ubuntu1.14`, sedangkan baseline di `.11` ([bagian 4 laporan](../reports/assessment-report.id.md#4-perubahan-antara-baseline-dan-retest)).

![Header setelah perbaikan](../evidence/Screenshots/06-nginx-retest-headers.png)

Evidence: [`http-headers`](../evidence/baseline/nginx/http-headers.txt) dan [`nginx-config`](../evidence/baseline/nginx/nginx-config.txt) (sebelum), [`http-headers`](../evidence/retest/nginx/http-headers.txt), [`nginx-config`](../evidence/retest/nginx/nginx-config.txt), [`final-state`](../evidence/retest/final-state.txt) dan [`http-headers-diff`](../evidence/comparison/http-headers-diff.txt) (sesudah).

[English](nginx-hardening.md)
