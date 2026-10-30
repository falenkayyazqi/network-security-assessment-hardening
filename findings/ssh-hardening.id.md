# Penilaian Hardening Keamanan SSH

## Ruang lingkup

Penilaian OpenSSH pada Ubuntu Server `192.168.82.129` dari Kali Linux `192.168.82.130` di jaringan lab VMware (`192.168.82.0/24`). Pengujian dibatasi pada host lab tersebut.

## Penilaian historis

Catatan reconnaissance sebelumnya pada [`../recon/ssh-open-scan.txt`](../recon/ssh-open-scan.txt) dan [`../recon/ssh-version-scan.txt`](../recon/ssh-version-scan.txt) mendokumentasikan penemuan layanan SSH pada September 2026. Catatan proyek awal menyebutkan bahwa autentikasi password sebelumnya aktif, login root diatur ke `prohibit-password`, dan `MaxAuthTries` bernilai 6. Paket audit saat ini tidak menyertakan tangkapan mentah keluaran `sshd -T` dari kondisi awal tersebut.

## Hardening dan verifikasi saat ini

Bukti audit pada [`../evidence/ssh-hardening.txt`](../evidence/ssh-hardening.txt) mencatat bahwa pemeriksaan sintaks konfigurasi SSH berhasil dan pengaturan efektif berikut diterapkan:

| Pengaturan | Nilai efektif saat ini |
|---|---|
| `PermitRootLogin` | `no` |
| `MaxAuthTries` | `3` |
| `PubkeyAuthentication` | `yes` |
| `PasswordAuthentication` | `no` |
| `KbdInteractiveAuthentication` | `no` |
| Layanan SSH | `active` |

![Konfigurasi SSH efektif](../evidence/Screenshots/ssh-configuration.png)

Autentikasi menggunakan public key kemudian diuji dari Kali dengan autentikasi password dinonaktifkan untuk perintah klien tersebut. Perintah menghasilkan `SSH_KEY_AUTH_SUCCESS`, hostname `Falen-Vmware`, username `user`, dan exit status `0`.

![Autentikasi SSH key berhasil](../evidence/Screenshots/ssh-key-authentication.png)

File teks yang tersimpan dari pelaksanaan audit sebelumnya memiliki kolom exit status kosong, output dan screenshot yang lebih baru menjadi bukti pengganti untuk hasil tersebut.

## Verifikasi jaringan

Pemindaian layanan saat ini menemukan TCP/22 terbuka dan mengidentifikasi OpenSSH `10.2p1 Ubuntu 2ubuntu3.6`. Lihat [`../evidence/service-scan.nmap`](../evidence/service-scan.nmap). Pemindaian seluruh port TCP juga menemukan TCP/22 terbuka, lihat [`../evidence/tcp-scan.nmap`](../evidence/tcp-scan.nmap).

![Hasil pemindaian layanan](../evidence/Screenshots/service-scan.png)

## Penilaian

Bukti saat ini mendukung bahwa konfigurasi SSH efektif telah diperkuat sesuai daftar di atas dan login berbasis key berhasil untuk akun `user` yang diuji. Kontrol ini mengurangi paparan terhadap tebakan password dan mencegah login SSH langsung sebagai root. Kontrol tersebut tidak berarti seluruh risiko SSH telah dihilangkan.
