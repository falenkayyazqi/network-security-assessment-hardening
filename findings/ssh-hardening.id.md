# F-01: SSH menerima password

Severity: Medium. Status: diperbaiki.

Password bisa ditebak lewat SSH yang terjangkau. Paparannya terbatas di subnet lab.

## Sebelum (4 Des)

Kondisi ini dibuat sengaja untuk pengujian, bukan setelan asli server.

| Setelan | Sebelum | Sesudah |
|---|---|---|
| `PasswordAuthentication` | `yes` | `no` |
| `KbdInteractiveAuthentication` | `no` | `no` |
| `PermitRootLogin` | `no` | `no` |
| `PubkeyAuthentication` | `yes` | `yes` |
| `MaxAuthTries` | `6` | `3` |

Login password ke akun sementara `nsa_test` berhasil. Nmap `ssh-auth-methods` menampilkan `publickey` dan `password`.

![Login password sebelum perbaikan](../evidence/Screenshots/01-ssh-baseline-password.png)

## Perbaikan

Password dan keyboard-interactive dimatikan, public key dipertahankan, `MaxAuthTries` diturunkan ke 3.

## Retest (5 Des)

Setelan efektif sesuai kolom "Sesudah". Nmap hanya menampilkan `publickey`. Login key untuk akun `user` berhasil (`SSH_KEY_AUTH_SUCCESS`, exit 0).

Login password untuk `nsa_test` ditolak dengan `Permission denied (publickey)` (exit 255, 14:39:10 jam Kali). Akunnya masih ada saat itu. Jurnal Ubuntu mencatat `Connection closed by authenticating user nsa_test` pukul 14:40:28, sedangkan akun yang tidak ada dicatat sshd sebagai invalid user. Selisih jam kedua VM sekitar 78 detik. Akun baru dihapus pukul 14:54:46.

![Retest SSH](../evidence/Screenshots/02-ssh-retest-authentication.png)

Evidence: [`sshd-effective`](../evidence/baseline/ssh/sshd-effective.txt) dan [`password-login`](../evidence/baseline/ssh/password-login.txt) (sebelum), [`sshd-effective`](../evidence/retest/ssh/sshd-effective.txt), [`key-auth`](../evidence/retest/ssh/key-auth.txt), [`password-auth`](../evidence/retest/ssh/password-auth.txt), [`auth-journal`](../evidence/retest/ssh/auth-journal.txt) dan [`ssh-auth-diff`](../evidence/comparison/ssh-auth-diff.txt) (sesudah).

[English](ssh-hardening.md)
