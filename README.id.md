# Network Security Assessment

Audit dan hardening Ubuntu Server di lab VMware. Pengujian mencakup SSH, UFW, Nginx, dan pemindaian port dari Kali Linux.

**Lab**

| Perangkat | Alamat |
|---|---|
| Kali Linux | `192.168.82.130` |
| Ubuntu Server | `192.168.82.129` |
| Subnet | `192.168.82.0/24` |

Detail sistem ada di [`evidence/environment.txt`](evidence/environment.txt).

## Hasil

| Area | Hasil |
|---|---|
| SSH | Password authentication dan root login dinonaktifkan. Public-key login berhasil untuk akun `user`. |
| UFW | Aktif. Incoming default `deny`, outgoing default `allow`. |
| Nginx | Service aktif, `nginx -t` berhasil, `server_tokens off`, dan tiga security headers terpasang. |
| HTTP | Mengembalikan `200 OK` dengan header `Server: nginx`. |
| Nmap | TCP/22 dan TCP/80 terbuka; TCP/3000 tertutup; 65.532 port berstatus `filtered`. |

UFW masih mengizinkan TCP/3000 dari subnet lab untuk kebutuhan proyek berikutnya. Belum ada service yang menggunakan port tersebut, sehingga Nmap menandainya `closed`. Jika service dijalankan, port itu dapat diakses dari subnet lab.

## Findings

- [SSH Hardening](findings/ssh-hardening.id.md)
- [UFW Hardening](findings/firewall-hardening.id.md)
- [Nginx Hardening](findings/nginx-hardening.id.md)
- [Laporan Penilaian Keamanan](reports/it-security-hardening-assessment.id.md)

## Evidence

Folder [`evidence/`](evidence/) berisi output konfigurasi, hasil konektivitas, Nmap, dan screenshot. Hasil reconnaissance awal tersimpan di [`recon/`](recon/).

Screenshot utama:

| Pengujian | Bukti |
|---|---|
| SSH configuration | ![SSH configuration](evidence/Screenshots/ssh-configuration.png) |
| SSH key authentication | ![SSH key authentication](evidence/Screenshots/ssh-key-authentication.png) |
| UFW | ![UFW status](evidence/Screenshots/ufw-status.png) |
| Nginx | ![Nginx configuration](evidence/Screenshots/nginx-configuration.png) |
| HTTP headers | ![HTTP headers](evidence/Screenshots/http-headers.png) |
| Nmap service scan | ![Service scan](evidence/Screenshots/service-scan.png) |
| Full TCP scan | ![TCP scan](evidence/Screenshots/tcp-scan.png) |

[English version](README.md)
