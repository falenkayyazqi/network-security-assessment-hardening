# F-02: Port 3000 diizinkan untuk satu subnet

Severity: Low. Status: diperbaiki, dengan satu batasan di retest.

Tidak ada layanan di port 3000, tapi UFW mengizinkannya dari seluruh `192.168.82.0/24`, bersama port 22 dan 80. Rule itu sudah ada sebelum pengujian. Layanan apa pun yang nanti jalan di port itu langsung terjangkau satu subnet.

## Sebelum (4 Des)

Supaya paparannya terlihat, HTTP server Python dijalankan sementara di `192.168.82.129:3000`. Dari Kali, `curl` dapat `200 OK` dan Nmap menampilkan `3000/tcp open` (`syn-ack`).

![Port 3000 sebelum perbaikan](../evidence/Screenshots/03-firewall-baseline-port-3000.png)

## Perbaikan

Rule port 3000 dihapus. Rule port 22 dan 80 dipersempit dari satu subnet ke host Kali saja (`192.168.82.130`).

## Retest (5 Des)

UFW hanya mengizinkan port 22 dan 80 dari `192.168.82.130`. `curl` ke port 3000 timeout (exit 28) dan Nmap menampilkan `3000/tcp filtered` dengan alasan `no-response`. Port tertutup biasa dijawab reset dan ditulis `closed`, jadi `no-response` konsisten dengan paket yang dibuang UFW.

![Port 3000 setelah perbaikan](../evidence/Screenshots/04-firewall-retest-port-3000.png)

Batasan: retest tidak dijalankan saat listener menyala. Hasilnya membuktikan port diblokir, bukan bahwa layanan yang sedang jalan jadi tidak terjangkau. Untuk membuktikan itu, probe diulang dengan listener sementara dan `ss -lntp` dicatat sebelum dan sesudahnya.

Evidence: [`ufw-before`](../evidence/baseline/firewall/ufw-before.txt), [`listener`](../evidence/baseline/firewall/listener.txt) dan [`port-3000-access`](../evidence/baseline/firewall/port-3000-access.txt) (sebelum), [`ufw-after`](../evidence/retest/firewall/ufw-after.txt), [`port-3000-access`](../evidence/retest/firewall/port-3000-access.txt), [`final-state`](../evidence/retest/final-state.txt), [`port-diff`](../evidence/comparison/port-diff.txt) dan [`service-diff`](../evidence/comparison/service-diff.txt) (sesudah).

[English](firewall-hardening.md)
