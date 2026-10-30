# Network Security Assessment & Hardening Lab

Language: English | [Versi Bahasa Indonesia](README.id.md)

A practical network security assessment and hardening project conducted in a controlled VMware lab. The work covers service discovery, SSH hardening, host firewall configuration, Nginx hardening, and post-change verification.

## Lab environment

| Component | Details |
|---|---|
| Assessment workstation | Kali Linux — `192.168.82.130` |
| Target | Ubuntu Server — `192.168.82.129` |
| Lab network | `192.168.82.0/24` |
| Virtualization | VMware |
| Services assessed | OpenSSH, Nginx, UFW |

The Ubuntu audit environment reports Ubuntu `26.04.1 LTS` and kernel `7.0.0-38-generic`, see [`evidence/environment.txt`](evidence/environment.txt).

## Objectives

- Identify exposed TCP services and service versions.
- Review and harden SSH authentication settings.
- Apply host-based firewall rules with a default-deny incoming policy.
- Reduce Nginx version disclosure and add HTTP security headers.
- Validate changes using configuration checks, service checks, HTTP responses, SSH authentication, and Nmap.

## Methodology

`Reconnaissance → Configuration Assessment → Hardening → Validation → Network Verification`

## Results summary

| Area | Current evidence-based result |
|---|---|
| SSH | Configuration syntax passes, service active, root login and password authentication disabled, key authentication succeeded for the tested account |
| UFW | Active, incoming default deny, outgoing default allow, allow rules for TCP/22, TCP/80, and TCP/3000 from the lab subnet |
| Nginx | Service active, `nginx -t` passes, `server_tokens off`, three security headers configured |
| HTTP | `200 OK`, `Server: nginx`, `X-Content-Type-Options`, `X-Frame-Options`, and `Referrer-Policy` returned |
| TCP scan | TCP/22 and TCP/80 open, TCP/3000 closed, 65,532 TCP ports filtered |

The TCP/3000 allow rule is intentional: the port is reserved for a planned follow-up project. No service listens on it yet, which is why the scan reports it closed. Once an application binds to that port, it will be reachable from the whole lab subnet. A filtered port scan does not, by itself, prove that UFW is the only filtering mechanism.

## Findings

- [SSH Security Hardening](findings/ssh-hardening.md)
- [UFW Firewall Hardening](findings/firewall-hardening.md)
- [Nginx Security Hardening](findings/nginx-hardening.md)

## Evidence

Text outputs, Nmap results, and screenshots are stored under [`evidence/`](evidence/). Screenshots are in [`Screenshots/`](evidence/Screenshots/). The current audit outputs are time-stamped, older reconnaissance outputs are retained under [`recon/`](recon/) as historical evidence.

Key screenshots:

- SSH configuration: ![SSH configuration](evidence/Screenshots/ssh-configuration.png)
- Successful SSH key authentication: ![SSH key authentication](evidence/Screenshots/ssh-key-authentication.png)
- UFW status: ![UFW status](evidence/Screenshots/ufw-status.png)
- Nginx configuration: ![Nginx configuration](evidence/Screenshots/nginx-configuration.png)
- HTTP headers: ![HTTP headers](evidence/Screenshots/http-headers.png)
- Nmap service scan: ![Service scan](evidence/Screenshots/service-scan.png)
- Full TCP scan: ![Full TCP scan](evidence/Screenshots/tcp-scan.png)

## Tools

Nmap, OpenSSH, UFW, Nginx, curl, Linux command-line utilities, Kali Linux, Ubuntu Server, and VMware.

## Scope and disclaimer

Testing was performed against the author's own Ubuntu virtual machine in a controlled VMware lab. Results describe the observed lab state at the time of testing and should not be generalized to other hosts or environments.
