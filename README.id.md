# Penilaian Keamanan Jaringan dan Hardening

Proyek penilaian keamanan jaringan dan hardening yang dilakukan pada lab VMware terkontrol. Pengujian mencakup penemuan layanan, hardening SSH, konfigurasi firewall host, hardening Nginx, dan verifikasi setelah perubahan.

## Lingkungan lab

| Komponen | Detail |
|---|---|
| Mesin pengujian | Kali Linux — `192.168.82.130` |
| Target | Ubuntu Server — `192.168.82.129` |
| Jaringan lab | `192.168.82.0/24` |
| Virtualisasi | VMware |
| Layanan yang dinilai | OpenSSH, Nginx, UFW |

Lingkungan audit Ubuntu melaporkan Ubuntu `26.04.1 LTS` dan kernel `7.0.0-38-generic`, lihat [`evidence/environment.txt`](evidence/environment.txt).

## Tujuan

- Mengidentifikasi layanan TCP yang terbuka dan versi layanannya.
- Meninjau dan memperkuat pengaturan autentikasi SSH.
- Menerapkan aturan firewall host dengan kebijakan default menolak koneksi masuk.
- Mengurangi pengungkapan versi Nginx dan menambahkan header keamanan HTTP.
- Memvalidasi perubahan melalui pemeriksaan konfigurasi, status layanan, respons HTTP, autentikasi SSH, dan Nmap.

## Metodologi

`Reconnaissance → Penilaian Konfigurasi → Hardening → Validasi → Verifikasi Jaringan`

## Ringkasan hasil

| Area | Hasil berdasarkan bukti saat ini |
|---|---|
| SSH | Sintaks konfigurasi valid, layanan aktif, login root dan autentikasi password dinonaktifkan, autentikasi dengan SSH key berhasil untuk akun yang diuji |
| UFW | Aktif, kebijakan default koneksi masuk `deny`, koneksi keluar `allow`, aturan TCP/22, TCP/80, dan TCP/3000 diizinkan dari subnet lab |
| Nginx | Layanan aktif, `nginx -t` berhasil, `server_tokens off`, tiga header keamanan dikonfigurasi |
| HTTP | `200 OK`, `Server: nginx`, header `X-Content-Type-Options`, `X-Frame-Options`, dan `Referrer-Policy` dikembalikan |
| Pemindaian TCP | TCP/22 dan TCP/80 terbuka, TCP/3000 tertutup, 65.532 port TCP berstatus filtered |

Aturan allow TCP/3000 sengaja dipertahankan: port tersebut dicadangkan untuk proyek lanjutan yang direncanakan. Belum ada layanan yang menerima koneksi di port itu, sehingga pemindaian melaporkannya tertutup. Setelah ada aplikasi yang memakai port tersebut, port itu akan dapat dijangkau dari seluruh subnet lab. Status port `filtered` pada hasil pemindaian tidak dengan sendirinya membuktikan bahwa UFW adalah satu-satunya mekanisme penyaringan.

## Temuan

- [Hardening Keamanan SSH](findings/ssh-hardening.id.md)
- [Hardening Firewall UFW](findings/firewall-hardening.id.md)
- [Hardening Keamanan Nginx](findings/nginx-hardening.id.md)

## Bukti

Output teks, hasil Nmap, dan screenshot disimpan di [`evidence/`](evidence/). Screenshot utama ditampilkan di bawah dan disimpan pada folder [`Screenshots/`](evidence/Screenshots/).

### Konfigurasi SSH

![Konfigurasi SSH efektif](evidence/Screenshots/ssh-configuration.png)

### Autentikasi SSH key berhasil

![Autentikasi SSH key berhasil](evidence/Screenshots/ssh-key-authentication.png)

### Status firewall UFW

![Status UFW](evidence/Screenshots/ufw-status.png)

### Konfigurasi Nginx

![Konfigurasi Nginx](evidence/Screenshots/nginx-configuration.png)

### Verifikasi header HTTP

![Header HTTP](evidence/Screenshots/http-headers.png)

### Pemindaian layanan

![Pemindaian layanan Nmap](evidence/Screenshots/service-scan.png)

### Pemindaian seluruh port TCP

![Pemindaian seluruh port TCP](evidence/Screenshots/tcp-scan.png)

## Tools

Nmap, OpenSSH, UFW, Nginx, curl, utilitas command-line Linux, Kali Linux, Ubuntu Server, dan VMware.

## Ruang lingkup dan disclaimer

Pengujian dilakukan terhadap mesin virtual Ubuntu milik penulis dalam lab VMware terkontrol. Hasil menggambarkan kondisi lab yang diamati pada waktu pengujian dan tidak boleh digeneralisasi ke host atau lingkungan lain.
