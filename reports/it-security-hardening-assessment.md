# Network Security Assessment Report

## 1. Overview

The assessment was performed against Ubuntu Server `192.168.82.129` from Kali Linux `192.168.82.130` on the VMware network `192.168.82.0/24`.

The work covered:
- Open-port and service discovery.
- SSH and UFW configuration review.
- Nginx hardening and HTTP header checks.
- Post-change verification.

The main assessment took place on October 24, 2026. Configuration output and test evidence are stored in [`../evidence/`](../evidence/).

## 2. Network Scan

Reconnaissance on September 10, 2026 found SSH on TCP/22 and identified OpenSSH `10.2p1 Ubuntu 2ubuntu3.6`. The original results are in [`../recon/ssh-open-scan.txt`](../recon/ssh-open-scan.txt) and [`../recon/ssh-version-scan.txt`](../recon/ssh-version-scan.txt).

The October 24 scan reported:

| Port | Result |
|---|---|
| TCP/22 | `open` — SSH |
| TCP/80 | `open` — HTTP/Nginx |
| TCP/3000 | `closed` |
| Remaining 65,532 ports | `filtered` |

![Nmap service scan](../evidence/Screenshots/service-scan.png)

![Full TCP scan](../evidence/Screenshots/tcp-scan.png)

Output: [`service-scan.nmap`](../evidence/service-scan.nmap) and [`tcp-scan.nmap`](../evidence/tcp-scan.nmap).

## 3. Hardening Results

### F-01 — SSH

Earlier project notes list password authentication as enabled, `PermitRootLogin prohibit-password`, and `MaxAuthTries 6`.

The effective configuration after hardening is:

| Setting | Value |
|---|---|
| `PasswordAuthentication` | `no` |
| `KbdInteractiveAuthentication` | `no` |
| `PermitRootLogin` | `no` |
| `PubkeyAuthentication` | `yes` |
| `MaxAuthTries` | `3` |

The `sshd -t` check passed and the SSH service is active. Public-key authentication from Kali also succeeded for `user`, returning `SSH_KEY_AUTH_SUCCESS` and exit status `0`.

![SSH configuration](../evidence/Screenshots/ssh-configuration.png)

![SSH key authentication](../evidence/Screenshots/ssh-key-authentication.png)

Evidence: [`ssh-hardening.txt`](../evidence/ssh-hardening.txt). The `ssh-key-authentication.txt` file has a blank exit-status field, so the screenshot is used to show the successful login.

### F-02 — UFW

Earlier project notes state that UFW was inactive. During this assessment, UFW was active with incoming default `deny`, outgoing default `allow`, and routed traffic `disabled`.

Rules allowing traffic from `192.168.82.0/24`:

| Port | Service | Action |
|---|---|---|
| TCP/22 | SSH | Allow |
| TCP/80 | HTTP/Nginx | Allow |
| TCP/3000 | Follow-up project | Allow |

No service is listening on TCP/3000, so Nmap reports it as `closed`. If an application starts using the port, it will be reachable from the entire lab subnet.

![UFW status](../evidence/Screenshots/ufw-status.png)

Evidence: [`ufw-configuration.txt`](../evidence/ufw-configuration.txt).

### F-03 — Nginx

Earlier project notes record the `Server` header as `nginx/1.28.3 (Ubuntu)`. The current configuration uses `server_tokens off`. Nginx is active and `nginx -t` passed.

The HTTP response returned `200 OK`, `Server: nginx`, and three security headers:

- `X-Content-Type-Options: nosniff`
- `X-Frame-Options: SAMEORIGIN`
- `Referrer-Policy: Strict-origin-when-cross-origin`

![Nginx configuration](../evidence/Screenshots/nginx-configuration.png)

![HTTP response headers](../evidence/Screenshots/http-headers.png)

Evidence: [`nginx-configuration.txt`](../evidence/nginx-configuration.txt) and [`http-headers.txt`](../evidence/http-headers.txt).

## 4. Change and Validation Commands

Use the following commands on Ubuntu Server to back up and validate the configuration before reloading services.

### SSH

```bash
sudo cp -a /etc/ssh/sshd_config "/etc/ssh/sshd_config.backup.$(date +%Y%m%d-%H%M%S)"
sudoedit /etc/ssh/sshd_config
sudo sshd -t
sudo systemctl reload ssh
sudo systemctl is-active ssh
sudo sshd -T | grep -E '^(permitrootlogin|maxauthtries|pubkeyauthentication|passwordauthentication|kbdinteractiveauthentication) '
```

Confirm that `sshd -t` passes before reloading. Keep the current SSH session open while testing a new login.

### UFW

```bash
sudo tar -czf "$HOME/ufw-backup-$(date +%Y%m%d-%H%M%S).tar.gz" -C / etc/ufw
sudo ufw status numbered
sudo ufw show added
```

If TCP/3000 is no longer needed:

```bash
sudo ufw delete allow from 192.168.82.0/24 to any port 3000 proto tcp
sudo ufw status verbose
```

### Nginx

```bash
sudo cp -a /etc/nginx "/etc/nginx.backup.$(date +%Y%m%d-%H%M%S)"
sudoedit /etc/nginx/nginx.conf
sudo nginx -t
sudo systemctl reload nginx
sudo systemctl is-active nginx
curl -sS -D - -o /dev/null http://127.0.0.1/
```

Reload Nginx only after `nginx -t` passes. The backup inventory lists an SSH configuration backup; no Nginx backup was found in the locations checked.

## 5. Verification Summary

| Check | Result |
|---|---|
| SSH syntax | Passed |
| SSH service | Active |
| SSH public-key login | Successful for `user` |
| TCP/22 | `open` |
| UFW | Active; incoming default `deny` |
| Nginx syntax | Passed |
| Nginx service | Active |
| HTTP response | `200 OK` |
| HTTP security headers | Three headers detected |
| TCP/3000 | `closed` |

## 6. Conclusion

The hardening work updated SSH authentication settings, enabled UFW with an incoming default-deny policy, and reduced Nginx version disclosure. Verification confirmed that public-key login works, Nginx returns `200 OK`, and only TCP/22 and TCP/80 were found open.

The TCP/3000 allow rule remains for a follow-up project. Review and remove it when the port is no longer needed.

[Versi Bahasa Indonesia](it-security-hardening-assessment.id.md)
