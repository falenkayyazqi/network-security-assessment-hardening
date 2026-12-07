# Network Security Assessment & Hardening

Pengecekan keamanan satu VM Ubuntu Server di VMware, dijalankan dari VM Kali Linux. Tiap masalah diukur, diperbaiki, lalu diuji ulang dengan perintah yang sama.

Kali: `192.168.82.130`. Ubuntu (target): `192.168.82.129`.

| ID | Temuan | Severity | Sebelum | Sesudah |
|---|---|---|---|---|
| F-01 | SSH menerima password | Medium | Password aktif, Nmap menampilkan `publickey` dan `password` | Hanya `publickey`, login dengan key berhasil |
| F-02 | Port 3000 diizinkan untuk satu subnet | Low | Rule ada, listener uji terjangkau (`open`) | Rule dihapus, port `filtered` |
| F-03 | Versi Nginx terlihat, header keamanan kosong | Low | `Server: nginx/1.28.3`, tiga header tidak ada | `Server: nginx`, tiga header ada |

Isi repo: [laporan](reports/assessment-report.id.md), [temuan](findings/), [evidence](evidence/README.id.md) dan [skrip scan](scripts/README.id.md).

Catatan:

- Kondisi "sebelum" F-01 dan F-03 dibuat sengaja untuk pengujian. Password SSH dinyalakan sementara, `server_tokens` diubah ke `on`, header dimatikan. Itu bukan setelan asli server. Rule UFW di F-02 memang sudah ada sebelumnya.
- Paket sistem ter-update otomatis (`unattended-upgrades`) di antara dua pengujian, lalu VM di-reboot. Kenaikan skor Lynis jadi tidak bisa dianggap hasil hardening. Detail di [bagian 4 laporan](reports/assessment-report.id.md#4-perubahan-antara-baseline-dan-retest).
- Satu host, scan TCP saja, di lab. Bukan pentest produksi.

[English](README.md)
