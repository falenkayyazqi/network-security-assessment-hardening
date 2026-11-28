# SSH Hardening

Ubuntu Server `192.168.82.129` diuji dari Kali Linux `192.168.82.130` melalui subnet lab `192.168.82.0/24`.

## Konfigurasi

Catatan awal proyek menyebut password authentication aktif, `PermitRootLogin prohibit-password`, dan `MaxAuthTries 6`. Konfigurasi efektif setelah hardening tercatat sebagai berikut:

| Parameter | Nilai |
|---|---|
| `PermitRootLogin` | `no` |
| `MaxAuthTries` | `3` |
| `PubkeyAuthentication` | `yes` |
| `PasswordAuthentication` | `no` |
| `KbdInteractiveAuthentication` | `no` |
| SSH service | `active` |

Validasi `sshd -t` berhasil. Rinciannya ada di [`../evidence/ssh-hardening.txt`](../evidence/ssh-hardening.txt).

![SSH configuration](../evidence/Screenshots/ssh-configuration.png)

## Uji Login

Public-key authentication diuji dari Kali dengan password authentication dinonaktifkan pada perintah SSH. Login berhasil untuk akun `user`; output menampilkan `SSH_KEY_AUTH_SUCCESS`, hostname `Falen-Vmware`, dan exit status `0`.

![SSH key authentication](../evidence/Screenshots/ssh-key-authentication.png)

File [`../evidence/ssh-key-authentication.txt`](../evidence/ssh-key-authentication.txt) berasal dari pengujian sebelumnya dan kolom exit status-nya kosong. Gunakan screenshot di atas sebagai bukti login berhasil.

## Network Scan

Nmap menemukan TCP/22 terbuka dan mengidentifikasi OpenSSH `10.2p1 Ubuntu 2ubuntu3.6`. Hasil scan tersedia di [`../evidence/service-scan.nmap`](../evidence/service-scan.nmap) dan [`../evidence/tcp-scan.nmap`](../evidence/tcp-scan.nmap).

![Nmap service scan](../evidence/Screenshots/service-scan.png)

## Hasil

Password authentication dan root login langsung sudah dinonaktifkan. Login menggunakan SSH key berhasil untuk akun yang diuji, sementara batas percobaan autentikasi diturunkan menjadi tiga kali.

[English version](ssh-hardening.md)
