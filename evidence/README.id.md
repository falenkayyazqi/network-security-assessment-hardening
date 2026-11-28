# Evidence Index

| File | Keterangan |
|---|---|
| `environment.txt` | OS, network interface, route, memori, dan disk Ubuntu |
| `connectivity.txt` | Informasi jaringan Kali dan hasil ping ke Ubuntu |
| `ssh-hardening.txt` | Konfigurasi efektif, hasil `sshd -t`, status SSH, dan listener |
| `ssh-key-authentication.txt` | Output uji SSH key sebelumnya; exit status kosong |
| `ufw-configuration.txt` | Status UFW, default policy, dan aturan |
| `nginx-configuration.txt` | Versi, status service, hasil `nginx -t`, dan konfigurasi |
| `http-headers.txt` | Header respons HTTP |
| `service-scan.nmap`, `.xml`, `.gnmap` | Hasil Nmap untuk TCP/22 dan TCP/80 |
| `tcp-scan.nmap`, `.xml`, `.gnmap` | Hasil full TCP port scan |
| `configuration-backups.txt` | Informasi backup konfigurasi SSH dan Nginx |
| [`Screenshots/`](Screenshots/) | Screenshot konfigurasi dan hasil pengujian |

Bukti login SSH key yang berhasil dengan exit status `0` ada di `Screenshots/ssh-key-authentication.png`.

[English version](README.md)
