# UFW Firewall Hardening

UFW pada Ubuntu Server `192.168.82.129` diperiksa dari Kali Linux di jaringan lab.

## Konfigurasi

UFW aktif dengan pengaturan berikut:

- Incoming default: `deny`
- Outgoing default: `allow`
- Routed traffic: `disabled`
- Logging: `low`

Aturan yang mengizinkan akses dari `192.168.82.0/24`:

| Port | Service | Status |
|---|---|---|
| TCP/22 | SSH | Allow |
| TCP/80 | HTTP/Nginx | Allow |
| TCP/3000 | Aplikasi proyek lanjutan | Allow |

Detail konfigurasi ada di [`../evidence/ufw-configuration.txt`](../evidence/ufw-configuration.txt).

![UFW status](../evidence/Screenshots/ufw-status.png)

## Hasil Nmap

| Port | Hasil |
|---|---|
| TCP/22 | `open` |
| TCP/80 | `open` |
| TCP/3000 | `closed` |
| 65.532 port lainnya | `filtered` |

TCP/3000 masih diizinkan untuk kebutuhan proyek berikutnya, tetapi belum ada service yang aktif di port tersebut. Jika nanti digunakan, akses akan terbuka untuk seluruh subnet lab.

Hasil lengkap: [`../evidence/service-scan.nmap`](../evidence/service-scan.nmap) dan [`../evidence/tcp-scan.nmap`](../evidence/tcp-scan.nmap).

![Nmap service scan](../evidence/Screenshots/service-scan.png)

![Full TCP scan](../evidence/Screenshots/tcp-scan.png)

## Tindak Lanjut

Pertahankan aturan untuk service yang memang digunakan. Setelah proyek lanjutan tidak lagi membutuhkan TCP/3000, hapus aturan tersebut.

Catatan proyek menyebut UFW sebelumnya tidak aktif. Konfigurasi yang tercatat saat ini menunjukkan UFW sudah aktif.

[English version](firewall-hardening.md)
