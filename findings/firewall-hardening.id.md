# Penilaian Hardening Firewall UFW

## Ruang lingkup

UFW pada Ubuntu Server `192.168.82.129`, diverifikasi dari jaringan lab VMware terisolasi. Kali Linux `192.168.82.130` digunakan sebagai mesin pengujian.

## Kondisi historis dan perbaikan

Catatan proyek awal menyebutkan bahwa UFW sebelumnya tidak aktif. Audit saat ini memverifikasi kondisi firewall setelah hardening, output asli yang menunjukkan status tidak aktif tidak terdapat di arsip bukti audit saat ini.

## Konfigurasi firewall saat ini

[`../evidence/ufw-configuration.txt`](../evidence/ufw-configuration.txt) mencatat bahwa UFW aktif, logging berada pada level rendah, kebijakan default koneksi masuk adalah `deny`, koneksi keluar `allow`, dan trafik routing dinonaktifkan. Aturan saat ini mengizinkan TCP port 22, 80, dan 3000 dari `192.168.82.0/24`.

| Port | Aturan saat ini | Konteks layanan |
|---|---|---|
| TCP/22 | Izinkan dari `192.168.82.0/24` | SSH |
| TCP/80 | Izinkan dari `192.168.82.0/24` | HTTP/Nginx |
| TCP/3000 | Izinkan dari `192.168.82.0/24` | Sengaja diizinkan untuk proyek lanjutan yang direncanakan, tidak ada layanan yang terhubung saat pemindaian |

![Status dan aturan UFW](../evidence/Screenshots/ufw-status.png)

## Verifikasi jaringan

Pemindaian layanan menemukan TCP/22 dan TCP/80 terbuka. Pemindaian seluruh port TCP menemukan 65.532 port berstatus filtered, TCP/22 dan TCP/80 terbuka, serta TCP/3000 tertutup. Lihat [`../evidence/service-scan.nmap`](../evidence/service-scan.nmap) dan [`../evidence/tcp-scan.nmap`](../evidence/tcp-scan.nmap). Hasil ini konsisten dengan paparan layanan yang terbatas, tetapi pemindaian port saja tidak membuktikan bahwa seluruh port filtered diblokir hanya oleh UFW.

![Pemindaian layanan Nmap](../evidence/Screenshots/service-scan.png)

![Pemindaian seluruh port TCP](../evidence/Screenshots/tcp-scan.png)

## Temuan dan rekomendasi

**Temuan:** UFW dilaporkan tidak aktif sebelum hardening. **Status:** audit saat ini mengonfirmasi bahwa UFW aktif dan menerapkan kebijakan default menolak koneksi masuk.

**Rekomendasi:** pertahankan hanya aturan eksplisit untuk layanan yang diperlukan oleh lab. Tinjau aturan TCP/3000 dan hapus hanya setelah memastikan Juice Shop atau layanan lain tidak lagi membutuhkannya.

## Kesimpulan

Bukti saat ini memverifikasi konfigurasi UFW aktif dengan perilaku default inbound yang ketat dan aturan allow untuk subnet lab. Aturan allow TCP/3000 perlu ditinjau agar konfigurasi tetap sesuai dengan ruang lingkup layanan yang dimaksud.
