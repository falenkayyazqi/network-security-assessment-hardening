# SSH Hardening

Ubuntu Server `192.168.82.129` was tested from Kali Linux `192.168.82.130` over the lab subnet `192.168.82.0/24`.

## Configuration

Earlier project notes list password authentication as enabled, `PermitRootLogin prohibit-password`, and `MaxAuthTries 6`. The effective configuration after hardening is:

| Setting | Value |
|---|---|
| `PermitRootLogin` | `no` |
| `MaxAuthTries` | `3` |
| `PubkeyAuthentication` | `yes` |
| `PasswordAuthentication` | `no` |
| `KbdInteractiveAuthentication` | `no` |
| SSH service | `active` |

The `sshd -t` syntax check passed. See [`../evidence/ssh-hardening.txt`](../evidence/ssh-hardening.txt).

![SSH configuration](../evidence/Screenshots/ssh-configuration.png)

## Login Test

Public-key authentication was tested from Kali with password authentication disabled in the SSH client command. Login succeeded for `user`; the output showed `SSH_KEY_AUTH_SUCCESS`, hostname `Falen-Vmware`, and exit status `0`.

![SSH key authentication](../evidence/Screenshots/ssh-key-authentication.png)

The earlier [`../evidence/ssh-key-authentication.txt`](../evidence/ssh-key-authentication.txt) file has a blank exit-status field. Use the screenshot above as the successful-login evidence.

## Network Scan

Nmap found TCP/22 open and identified OpenSSH `10.2p1 Ubuntu 2ubuntu3.6`. Results are in [`../evidence/service-scan.nmap`](../evidence/service-scan.nmap) and [`../evidence/tcp-scan.nmap`](../evidence/tcp-scan.nmap).

![Nmap service scan](../evidence/Screenshots/service-scan.png)

## Result

Password authentication and direct root login are disabled. SSH key login worked for the tested account, and the authentication-attempt limit is now three.

[Versi Bahasa Indonesia](ssh-hardening.id.md)
