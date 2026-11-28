# Network Security Assessment

A security assessment and hardening lab on Ubuntu Server running in VMware. The work covers SSH, UFW, Nginx, and port scanning from Kali Linux.

**Lab environment**

| Host | Address |
|---|---|
| Kali Linux | `192.168.82.130` |
| Ubuntu Server | `192.168.82.129` |
| Subnet | `192.168.82.0/24` |

System details are available in [`evidence/environment.txt`](evidence/environment.txt).

## Results

| Area | Result |
|---|---|
| SSH | Password authentication and root login disabled. Public-key login succeeded for `user`. |
| UFW | Active. Incoming default `deny`; outgoing default `allow`. |
| Nginx | Service active, `nginx -t` passed, `server_tokens off`, and three security headers configured. |
| HTTP | Returned `200 OK` with `Server: nginx`. |
| Nmap | TCP/22 and TCP/80 open; TCP/3000 closed; 65,532 ports `filtered`. |

UFW still allows TCP/3000 from the lab subnet for a follow-up project. No service is listening on that port, so Nmap reports it as `closed`. Once a service uses the port, it will be reachable from the lab subnet.

## Findings

- [SSH Hardening](findings/ssh-hardening.md)
- [UFW Hardening](findings/firewall-hardening.md)
- [Nginx Hardening](findings/nginx-hardening.md)
- [Full Security Assessment](reports/it-security-hardening-assessment.md)

## Evidence

The [`evidence/`](evidence/) folder contains configuration output, connectivity tests, Nmap results, and screenshots. Initial reconnaissance results are in [`recon/`](recon/).

Key screenshots:

| Test | Evidence |
|---|---|
| SSH configuration | ![SSH configuration](evidence/Screenshots/ssh-configuration.png) |
| SSH key authentication | ![SSH key authentication](evidence/Screenshots/ssh-key-authentication.png) |
| UFW | ![UFW status](evidence/Screenshots/ufw-status.png) |
| Nginx | ![Nginx configuration](evidence/Screenshots/nginx-configuration.png) |
| HTTP headers | ![HTTP headers](evidence/Screenshots/http-headers.png) |
| Nmap service scan | ![Service scan](evidence/Screenshots/service-scan.png) |
| Full TCP scan | ![TCP scan](evidence/Screenshots/tcp-scan.png) |

[Versi Bahasa Indonesia](README.id.md)
