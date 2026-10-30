# SSH Security Hardening Assessment

Language: English | [Versi Bahasa Indonesia](ssh-hardening.id.md)

## Scope

Assessment of OpenSSH on Ubuntu Server `192.168.82.129` from Kali Linux `192.168.82.130` in a VMware lab network (`192.168.82.0/24`). Testing was limited to the lab host.

## Historical assessment

The earlier reconnaissance records in [`../recon/ssh-open-scan.txt`](../recon/ssh-open-scan.txt) and [`../recon/ssh-version-scan.txt`](../recon/ssh-version-scan.txt) document SSH service discovery in September 2026. The original assessment notes report password authentication enabled, root login set to `prohibit-password`, and `MaxAuthTries` set to 6 before hardening. Those initial configuration values are recorded in the project notes, the current audit package does not include a raw capture of the original `sshd -T` output.

## Hardening and current verification

The current audit evidence at [`../evidence/ssh-hardening.txt`](../evidence/ssh-hardening.txt) records a successful SSH configuration syntax test and the following effective settings:

| Setting | Current effective value |
|---|---|
| `PermitRootLogin` | `no` |
| `MaxAuthTries` | `3` |
| `PubkeyAuthentication` | `yes` |
| `PasswordAuthentication` | `no` |
| `KbdInteractiveAuthentication` | `no` |
| SSH service | `active` |

Screenshot of the effective SSH configuration:

![Effective SSH configuration](../evidence/Screenshots/ssh-configuration.png)

Successful public-key authentication from Kali:

![Successful SSH key authentication](../evidence/Screenshots/ssh-key-authentication.png)

Public-key authentication was subsequently tested from Kali with password authentication disabled for that client invocation. The command returned `SSH_KEY_AUTH_SUCCESS`, hostname `Falen-Vmware`, username `user`, and exit status `0`. This result is visible in the supplied terminal screenshot [`../evidence/Screenshots/ssh-key-authentication.png`](../evidence/Screenshots/ssh-key-authentication.png). The saved text file from the earlier audit run has an empty exit-status field, the later screenshot/output supersedes that incomplete capture.

## Network verification

The current service scan found TCP/22 open and identified OpenSSH `10.2p1 Ubuntu 2ubuntu3.6`. See [`../evidence/service-scan.nmap`](../evidence/service-scan.nmap). The full TCP scan also found TCP/22 open, see [`../evidence/tcp-scan.nmap`](../evidence/tcp-scan.nmap).

## Assessment

The current evidence supports that the effective SSH configuration is hardened as listed and that key-based login succeeds for the tested `user` account. These controls reduce exposure to password guessing and prevent direct root SSH login. They do not by themselves establish that all SSH-related risks are eliminated.
