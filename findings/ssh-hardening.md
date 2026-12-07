# F-01: SSH accepts passwords

Severity: Medium. Status: fixed.

Passwords can be guessed over a reachable SSH service. Exposure is limited to the lab subnet.

## Before (4 Dec)

This state was set up on purpose for the test. It is not the server's original configuration.

| Setting | Before | After |
|---|---|---|
| `PasswordAuthentication` | `yes` | `no` |
| `KbdInteractiveAuthentication` | `no` | `no` |
| `PermitRootLogin` | `no` | `no` |
| `PubkeyAuthentication` | `yes` | `yes` |
| `MaxAuthTries` | `6` | `3` |

Password login to the temporary account `nsa_test` worked. Nmap `ssh-auth-methods` listed `publickey` and `password`.

![Password login before the fix](../evidence/Screenshots/01-ssh-baseline-password.png)

## Fix

Password and keyboard-interactive logins turned off, public key kept, `MaxAuthTries` lowered to 3.

## Retest (5 Dec)

Effective settings match the "After" column. Nmap lists `publickey` only. Key login for the account `user` worked (`SSH_KEY_AUTH_SUCCESS`, exit 0).

Password login for `nsa_test` was rejected with `Permission denied (publickey)` (exit 255, 14:39:10 on the Kali clock). The account still existed then. The Ubuntu journal logs `Connection closed by authenticating user nsa_test` at 14:40:28, while sshd logs a nonexistent account as an invalid user. The two VMs' clocks differ by about 78 seconds. The account was deleted at 14:54:46.

![SSH retest](../evidence/Screenshots/02-ssh-retest-authentication.png)

Evidence: [`sshd-effective`](../evidence/baseline/ssh/sshd-effective.txt) and [`password-login`](../evidence/baseline/ssh/password-login.txt) (before), [`sshd-effective`](../evidence/retest/ssh/sshd-effective.txt), [`key-auth`](../evidence/retest/ssh/key-auth.txt), [`password-auth`](../evidence/retest/ssh/password-auth.txt), [`auth-journal`](../evidence/retest/ssh/auth-journal.txt) and [`ssh-auth-diff`](../evidence/comparison/ssh-auth-diff.txt) (after).

[Bahasa Indonesia](ssh-hardening.id.md)
