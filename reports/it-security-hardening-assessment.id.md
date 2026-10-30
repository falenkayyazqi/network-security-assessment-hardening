# Laporan Penilaian Keamanan IT dan Hardening

Bahasa: Indonesia | [English version](it-security-hardening-assessment.md)

## 1. Ikhtisar

### Tujuan

Menilai konfigurasi keamanan yang dapat diamati pada mesin virtual Ubuntu Server, meninjau paparan layanan SSH dan HTTP, memvalidasi perilaku firewall host, serta mencatat kondisi setelah pekerjaan hardening yang didokumentasikan dalam proyek.

### Ruang lingkup dan lingkungan

| Item | Nilai |
|---|---|
| Target penilaian | Ubuntu Server `192.168.82.129` (`Falen-Vmware`) |
| Mesin pengujian | Kali Linux `192.168.82.130` |
| Subnet lab | `192.168.82.0/24` |
| Virtualisasi | VMware |
| Layanan dan kontrol | OpenSSH, Nginx, UFW |
| Tanggal audit saat ini | 24 Oktober 2026, dengan konfirmasi autentikasi SSH key yang diberikan sesudahnya |

Pengujian dibatasi pada host milik penulis di lab sendiri. Bukti audit disimpan di [`../evidence/`](../evidence/), dengan screenshot di [`../evidence/Screenshots/`](../evidence/Screenshots/). Temuan juga didokumentasikan secara terpisah: [SSH](../findings/ssh-hardening.id.md), [UFW](../findings/firewall-hardening.id.md), dan [Nginx](../findings/nginx-hardening.id.md).

### Pendekatan penilaian

Pekerjaan mengikuti urutan penemuan layanan, peninjauan konfigurasi, peninjauan hardening, dan verifikasi setelah perubahan. Catatan historis dibedakan dari bukti yang direkam langsung. Arsip tidak memuat bukti mentah untuk setiap kondisi sebelum hardening atau log perintah remediation secara lengkap, kekosongan tersebut dinyatakan secara terbuka dan bukan direkonstruksi seolah-olah fakta.

## 2. Penemuan Layanan

### Penemuan historis

Catatan reconnaissance bertanggal 10 September 2026 menunjukkan TCP/22 terbuka dan mengidentifikasi OpenSSH `10.2p1 Ubuntu 2ubuntu3.6`. Lihat [`../recon/ssh-open-scan.txt`](../recon/ssh-open-scan.txt) dan [`../recon/ssh-version-scan.txt`](../recon/ssh-version-scan.txt).

### Penemuan saat ini

Pemindaian layanan Nmap pada 24 Oktober 2026 mengidentifikasi TCP/22 sebagai SSH dan TCP/80 sebagai HTTP/Nginx. Pemindaian seluruh TCP menemukan kedua port itu terbuka, TCP/3000 tertutup, dan 65.532 port TCP berstatus filtered. Status `filtered` tidak mengidentifikasi kontrol spesifik yang menyebabkan penyaringan.

![Pemindaian layanan Nmap saat ini](../evidence/Screenshots/service-scan.png)

![Pemindaian seluruh port TCP saat ini](../evidence/Screenshots/tcp-scan.png)

Bukti mentah: [`service-scan.nmap`](../evidence/service-scan.nmap) dan [`tcp-scan.nmap`](../evidence/tcp-scan.nmap).

## 3. Penilaian Awal

Informasi baseline berikut berasal dari catatan proyek terdahulu, bukan tangkapan mentah lengkap di arsip saat ini:

- Catatan historis menyebut autentikasi password SSH sebelumnya aktif, `PermitRootLogin` diatur ke `prohibit-password`, dan `MaxAuthTries` bernilai `6`.
- Catatan proyek menyebut UFW sebelumnya tidak aktif.
- Header HTTP `Server` sebelumnya dicatat mengungkapkan `nginx/1.28.3 (Ubuntu)`.

Output konfigurasi efektif SSH awal, output asli UFW saat tidak aktif, serta respons HTTP mentah dari kondisi awal tidak terdapat dalam paket audit ini. Karena itu, kondisi baseline tersebut diperlakukan sebagai catatan historis proyek, bukan bukti yang diverifikasi ulang secara independen.

Paket saat ini secara langsung memverifikasi bahwa SSH dan Nginx aktif, sintaks konfigurasi SSH valid, UFW aktif, dan endpoint HTTP mengembalikan `200 OK`. Lihat file bukti terkait di [`../evidence/`](../evidence/).

## 4. Temuan dan Risiko

Label severity menjelaskan risiko dari kondisi yang dicatat, bukan klaim bahwa kondisi tersebut masih dapat dieksploitasi pada keadaan saat ini. Temuan historis ditandai secara jelas.

### F-01 — Hardening autentikasi SSH

**Severity:** Medium (baseline historis)  
**Status:** Konfigurasi saat ini terverifikasi, baseline historis didukung catatan proyek, bukan tangkapan konfigurasi awal mentah.

Catatan historis menyebut autentikasi password aktif, login root diatur ke `prohibit-password`, dan `MaxAuthTries` bernilai `6`. Konfigurasi efektif saat ini melaporkan `PasswordAuthentication no`, `KbdInteractiveAuthentication no`, `PermitRootLogin no`, `PubkeyAuthentication yes`, dan `MaxAuthTries 3`. Tes sintaks SSH berhasil dan layanan SSH aktif.

Autentikasi public key diuji dari Kali dengan autentikasi password dinonaktifkan pada pemanggilan klien SSH tersebut. Perintah menampilkan `SSH_KEY_AUTH_SUCCESS`, mengembalikan hostname `Falen-Vmware` dan username `user`, serta selesai dengan exit status `0`.

![Konfigurasi SSH efektif](../evidence/Screenshots/ssh-configuration.png)

![Autentikasi SSH key berhasil](../evidence/Screenshots/ssh-key-authentication.png)

Bukti: [`ssh-hardening.txt`](../evidence/ssh-hardening.txt), [`service-scan.nmap`](../evidence/service-scan.nmap), dan screenshot terminal yang lebih baru. File awal [`ssh-key-authentication.txt`](../evidence/ssh-key-authentication.txt) memiliki kolom exit status yang tidak lengkap, sehingga tidak digunakan sebagai bukti utama keberhasilan.

### F-02 — Aktivasi firewall host dan cakupan aturan

**Severity:** Medium (baseline historis)  
**Status:** UFW aktif dan terverifikasi, aturan TCP/3000 sengaja dipertahankan.

Catatan proyek sebelumnya melaporkan UFW tidak aktif sebelum hardening, tetapi output perintah asli tidak terdapat dalam arsip ini. Audit saat ini mengonfirmasi UFW aktif, kebijakan default trafik masuk `deny`, trafik keluar `allow`, dan trafik routed dinonaktifkan. TCP/22, TCP/80, dan TCP/3000 diizinkan dari `192.168.82.0/24`.

Aturan allow TCP/3000 sengaja dipertahankan untuk proyek lanjutan yang direncanakan. Pemindaian Nmap menemukan TCP/3000 tertutup karena belum ada layanan yang terhubung. Ini adalah paparan yang diterima dan didokumentasikan, bukan kerentanan: begitu ada aplikasi yang terhubung di port tersebut aturan ini mengizinkan akses dari seluruh subnet lab, sehingga paparannya perlu dinilai ulang saat itu.

![Aturan UFW saat ini](../evidence/Screenshots/ufw-status.png)

Bukti: [`ufw-configuration.txt`](../evidence/ufw-configuration.txt) dan [`tcp-scan.nmap`](../evidence/tcp-scan.nmap).

### F-03 — Pengurangan pengungkapan versi Nginx

**Severity:** Low (baseline historis)  
**Status:** Konfigurasi saat ini dan respons HTTP terverifikasi.

Catatan proyek terdahulu menyebut header HTTP `Server` mengungkapkan `nginx/1.28.3 (Ubuntu)`. Respons mentah asli tidak terdapat dalam arsip audit ini. Bukti saat ini menunjukkan `server_tokens off`, layanan Nginx aktif, tes `nginx -t` berhasil, dan respons HTTP berisi `Server: nginx` tanpa string versi lengkap.

Header respons berikut teramati:

- `X-Content-Type-Options: nosniff`
- `X-Frame-Options: SAMEORIGIN`
- `Referrer-Policy: Strict-origin-when-cross-origin`

![Validasi konfigurasi Nginx](../evidence/Screenshots/nginx-configuration.png)

![Header respons HTTP yang diamati](../evidence/Screenshots/http-headers.png)

Bukti: [`nginx-configuration.txt`](../evidence/nginx-configuration.txt) dan [`http-headers.txt`](../evidence/http-headers.txt).

## 5. Langkah Remediation

Bukti konfigurasi saat ini mengonfirmasi hasil akhir yang dijelaskan di atas. Arsip tidak menyimpan log perintah lengkap untuk remediation awal, sehingga perintah berikut adalah **prosedur tindak lanjut yang aman**, bukan klaim bahwa perintah persis ini telah dijalankan saat hardening sebelumnya.

### SSH — buat backup sebelum mengedit

```bash
sudo cp -a /etc/ssh/sshd_config "/etc/ssh/sshd_config.backup.$(date +%Y%m%d-%H%M%S)"
sudoedit /etc/ssh/sshd_config
sudo sshd -t
sudo systemctl reload ssh
sudo systemctl is-active ssh
sudo sshd -T | grep -E '^(permitrootlogin|maxauthtries|pubkeyauthentication|passwordauthentication|kbdinteractiveauthentication) '
```

Jangan reload SSH sebelum `sshd -t` berhasil. Pertahankan sesi yang sudah terautentikasi ketika menguji login baru. Inventaris saat ini mencatat `/etc/ssh/sshd_config.backup` tersedia, periksa isi backup secara tepat sebelum menggunakannya untuk rollback.

### UFW — simpan konfigurasi sebelum mengubah aturan

```bash
sudo tar -czf "$HOME/ufw-backup-$(date +%Y%m%d-%H%M%S).tar.gz" -C / etc/ufw
sudo ufw status numbered
sudo ufw show added
```

TCP/3000 sengaja dibiarkan terbuka untuk proyek lanjutan, jadi saat ini tidak perlu dihapus. Jika proyek itu dibatalkan, hapus aturan berdasarkan spesifikasinya, bukan nomornya, karena nomor aturan dapat berubah:

```bash
sudo ufw delete allow from 192.168.82.0/24 to any port 3000 proto tcp
sudo ufw status verbose
```

### Nginx — buat backup sebelum mengedit

```bash
sudo cp -a /etc/nginx "/etc/nginx.backup.$(date +%Y%m%d-%H%M%S)"
sudoedit /etc/nginx/nginx.conf
sudo nginx -t
sudo systemctl reload nginx
sudo systemctl is-active nginx
curl -sS -D - -o /dev/null http://127.0.0.1/
```

Reload Nginx hanya setelah tes sintaks berhasil. Inventaris audit saat ini tidak menemukan backup Nginx pada lokasi yang diperiksa, buat backup sebelum perubahan berikutnya.

## 6. Verifikasi Akhir

| Pemeriksaan | Hasil yang diamati | Bukti |
|---|---|---|
| Sintaks SSH | Lulus | [`ssh-hardening.txt`](../evidence/ssh-hardening.txt) |
| Layanan SSH | Aktif | [`ssh-hardening.txt`](../evidence/ssh-hardening.txt) |
| Login SSH public key | Berhasil untuk `user`, exit status `0` | [Screenshot SSH key](../evidence/Screenshots/ssh-key-authentication.png) |
| Paparan jaringan SSH | TCP/22 terbuka | [`service-scan.nmap`](../evidence/service-scan.nmap) |
| UFW | Aktif, default trafik masuk `deny` | [`ufw-configuration.txt`](../evidence/ufw-configuration.txt) |
| Sintaks dan layanan Nginx | Tes lulus, layanan aktif | [`nginx-configuration.txt`](../evidence/nginx-configuration.txt) |
| Ketersediaan HTTP | `HTTP/1.1 200 OK` | [`http-headers.txt`](../evidence/http-headers.txt) |
| Header HTTP | Tiga header keamanan yang tercantum berhasil dikembalikan | [`http-headers.txt`](../evidence/http-headers.txt) |
| TCP/3000 | Tertutup pada pemindaian saat ini | [`tcp-scan.nmap`](../evidence/tcp-scan.nmap), [`ufw-configuration.txt`](../evidence/ufw-configuration.txt) |

![Verifikasi konfigurasi SSH](../evidence/Screenshots/ssh-configuration.png)

![Verifikasi respons HTTP](../evidence/Screenshots/http-headers.png)

## 7. Tabel Ringkasan — Before vs After

Kolom “Before” menggunakan catatan historis proyek jika bukti mentah awal tidak tersimpan. Informasi tersebut tidak boleh diperlakukan sebagai baseline lengkap yang diverifikasi ulang.

| Kontrol / layanan | Before | After / audit saat ini | Status |
|---|---|---|---|
| Login root SSH | Catatan historis: `prohibit-password` | Nilai efektif: `no` | Pengaturan saat ini terverifikasi |
| Autentikasi password SSH | Catatan historis: aktif | Nilai efektif: `no`, uji login public key berhasil | Kondisi saat ini terverifikasi |
| Percobaan SSH gagal | Catatan historis: `MaxAuthTries 6` | Nilai efektif: `3` | Pengaturan saat ini terverifikasi |
| Ketersediaan SSH | TCP/22 terbuka pada Nmap historis, 10 September 2026 | TCP/22 terbuka, login public key berhasil | Tersedia pada pengujian saat ini |
| UFW | Catatan historis: tidak aktif | Aktif, default masuk `deny`, keluar `allow` | Kondisi saat ini terverifikasi |
| Cakupan aturan firewall | Kumpulan aturan historis tidak tersimpan dalam output mentah | TCP/22, TCP/80, TCP/3000 | Diizinkan dari subnet lab: TCP/3000 sengaja dipertahankan |
| Pengungkapan versi Nginx | Catatan historis: `nginx/1.28.3 (Ubuntu)` pada header `Server` | `server_tokens off`, header respons `Server: nginx` | Detail versi tidak terlihat pada respons saat ini |
| Ketersediaan HTTP | Respons baseline asli tidak ada pada arsip ini | `HTTP/1.1 200 OK`, Nginx aktif | Tersedia pada pengujian saat ini |
| Header keamanan HTTP | Nilai baseline tidak tersedia secara independen pada arsip ini | Tiga header keamanan yang dicantumkan berhasil dikembalikan | Respons saat ini terverifikasi |

## 8. Kesimpulan

Bukti saat ini mendukung bahwa sintaks konfigurasi SSH valid, autentikasi berbasis key berfungsi untuk akun yang diuji, UFW aktif dengan kebijakan default menolak trafik masuk, dan Nginx melayani HTTP dengan baik beserta direktif dan header yang didokumentasikan. Pemindaian jaringan saat ini menunjukkan TCP/22 dan TCP/80 terbuka, sedangkan TCP/3000 tertutup karena belum ada layanan yang mendengarkan.

Kesimpulan ini membedakan output saat ini yang terverifikasi dari catatan historis proyek: beberapa kondisi sebelum hardening tercatat di catatan terdahulu, tetapi tidak didukung output mentah awal dalam arsip ini. Penilaian ini memverifikasi konfigurasi lab yang diamati dan tidak membuktikan bahwa sistem bebas dari semua kerentanan.
