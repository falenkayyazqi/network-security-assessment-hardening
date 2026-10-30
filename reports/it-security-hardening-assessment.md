# IT Security Hardening Assessment

Language: English | [Versi Bahasa Indonesia](it-security-hardening-assessment.id.md)

## 1. Overview

### Objective

Assess the observable security configuration of an Ubuntu Server virtual machine, review SSH and HTTP service exposure, validate host firewall behavior, and record the state after the hardening work documented by the project.

### Scope and environment

| Item | Value |
|---|---|
| Assessment target | Ubuntu Server `192.168.82.129` (`Falen-Vmware`) |
| Assessment workstation | Kali Linux `192.168.82.130` |
| Lab subnet | `192.168.82.0/24` |
| Virtualization | VMware |
| Services and controls | OpenSSH, Nginx, UFW |
| Current audit date | October 24, 2026, with SSH key-authentication confirmation supplied afterward |

Testing was limited to the author's lab host. The current audit evidence is stored in [`../evidence/`](../evidence/), with screenshots in [`../evidence/Screenshots/`](../evidence/Screenshots/). Findings are also documented individually: [SSH](../findings/ssh-hardening.md), [UFW](../findings/firewall-hardening.md), and [Nginx](../findings/nginx-hardening.md).

### Assessment approach

The work followed service discovery, configuration review, hardening review, and post-change verification. Historical notes are distinguished from directly captured evidence. The archive does not contain raw evidence for every pre-hardening state or a command-by-command remediation log, those gaps are explicitly identified rather than reconstructed as fact.

## 2. Service Discovery

### Historical discovery

The reconnaissance records dated September 10, 2026 show TCP/22 open and identify OpenSSH `10.2p1 Ubuntu 2ubuntu3.6`. See [`../recon/ssh-open-scan.txt`](../recon/ssh-open-scan.txt) and [`../recon/ssh-version-scan.txt`](../recon/ssh-version-scan.txt).

### Current discovery

A scoped Nmap service scan on October 24, 2026 identified TCP/22 as SSH and TCP/80 as HTTP/Nginx. The full TCP scan found these two ports open, TCP/3000 closed, and 65,532 TCP ports filtered. A `filtered` result does not identify which specific control caused the filtering.

![Current Nmap service scan](../evidence/Screenshots/service-scan.png)

![Current full TCP scan](../evidence/Screenshots/tcp-scan.png)

Raw evidence: [`service-scan.nmap`](../evidence/service-scan.nmap) and [`tcp-scan.nmap`](../evidence/tcp-scan.nmap).

## 3. Initial Assessment

The following baseline details come from earlier project notes, not complete raw captures in the current archive:

- SSH was previously documented with password authentication enabled, `PermitRootLogin prohibit-password`, and `MaxAuthTries` set to `6`.
- UFW was previously documented as inactive.
- The HTTP `Server` header was previously documented as disclosing `nginx/1.28.3 (Ubuntu)`.

The original SSH effective-configuration output, original UFW inactive-state output, and original raw HTTP response are not included in this audit package. These baseline conditions are therefore treated as historical project records and are not presented as independently re-verified evidence.

The current package does directly verify that SSH and Nginx are active, SSH configuration syntax passes, UFW is active, and the HTTP endpoint returns `200 OK`. See the relevant evidence files in [`../evidence/`](../evidence/).

## 4. Findings & Risk

Severity labels describe the risk represented by the recorded condition, not a claim that the condition remains exploitable in the current state. Historical findings are marked accordingly.

### F-01 — SSH authentication hardening

**Severity:** Medium (historical baseline)  
**Status:** Current configuration verified, historical baseline is supported by project notes, not a raw initial configuration capture.

The historical notes record password authentication enabled, root login set to `prohibit-password`, and `MaxAuthTries` set to `6`. The current effective configuration reports `PasswordAuthentication no`, `KbdInteractiveAuthentication no`, `PermitRootLogin no`, `PubkeyAuthentication yes`, and `MaxAuthTries 3`. The SSH configuration syntax test passes and the SSH service is active.

Public-key authentication was tested from Kali with password authentication disabled for that SSH client invocation. The command printed `SSH_KEY_AUTH_SUCCESS`, returned hostname `Falen-Vmware` and username `user`, and exited with status `0`.

![Effective SSH configuration](../evidence/Screenshots/ssh-configuration.png)

![Successful SSH key authentication](../evidence/Screenshots/ssh-key-authentication.png)

Evidence: [`ssh-hardening.txt`](../evidence/ssh-hardening.txt), [`service-scan.nmap`](../evidence/service-scan.nmap), and the later terminal screenshot. The earlier [`ssh-key-authentication.txt`](../evidence/ssh-key-authentication.txt) contains an incomplete exit-status field and should not be used as the primary proof of success.

### F-02 — Host firewall activation and rule scope

**Severity:** Medium (historical baseline)  
**Status:** UFW active and verified, TCP/3000 rule intentionally retained.

Earlier project notes report UFW inactive before hardening, the original command output is not included in the current archive. The current audit confirms UFW is active, incoming traffic defaults to `deny`, outgoing traffic defaults to `allow`, and routed traffic is disabled. TCP/22, TCP/80, and TCP/3000 are allowed from `192.168.82.0/24`.

The TCP/3000 allow rule is intentionally retained for a planned follow-up project. The Nmap scan found TCP/3000 closed because no service is listening yet. This is an accepted, documented exposure rather than a vulnerability: once an application starts listening on that port, the rule allows access from the whole lab subnet, so exposure should be reassessed at that point.

![Current UFW rules](../evidence/Screenshots/ufw-status.png)

Evidence: [`ufw-configuration.txt`](../evidence/ufw-configuration.txt) and [`tcp-scan.nmap`](../evidence/tcp-scan.nmap).

### F-03 — Nginx version disclosure reduction

**Severity:** Low (historical baseline)  
**Status:** Current configuration and HTTP response verified.

Earlier project notes record that the HTTP `Server` header disclosed `nginx/1.28.3 (Ubuntu)`. The original raw response is not present in this audit archive. Current evidence shows `server_tokens off`, an active Nginx service, a successful `nginx -t` test, and an HTTP response with `Server: nginx` rather than the full version string.

The following response headers were observed:

- `X-Content-Type-Options: nosniff`
- `X-Frame-Options: SAMEORIGIN`
- `Referrer-Policy: Strict-origin-when-cross-origin`

![Nginx configuration validation](../evidence/Screenshots/nginx-configuration.png)

![Observed HTTP response headers](../evidence/Screenshots/http-headers.png)

Evidence: [`nginx-configuration.txt`](../evidence/nginx-configuration.txt) and [`http-headers.txt`](../evidence/http-headers.txt).

## 5. Remediation Steps

The current configuration evidence confirms the resulting settings described above. The archive does not contain a complete command log for the original remediation, so the commands below are **safe follow-up procedures**, not a claim that these exact commands were executed during the original hardening.

### SSH — back up before editing

```bash
sudo cp -a /etc/ssh/sshd_config "/etc/ssh/sshd_config.backup.$(date +%Y%m%d-%H%M%S)"
sudoedit /etc/ssh/sshd_config
sudo sshd -t
sudo systemctl reload ssh
sudo systemctl is-active ssh
sudo sshd -T | grep -E '^(permitrootlogin|maxauthtries|pubkeyauthentication|passwordauthentication|kbdinteractiveauthentication) '
```

Do not reload SSH unless `sshd -t` passes. Keep an existing authenticated session open while validating a new login. The current archive lists `/etc/ssh/sshd_config.backup` as available, confirm the exact backup contents before using it for rollback.

### UFW — preserve configuration before changing rules

```bash
sudo tar -czf "$HOME/ufw-backup-$(date +%Y%m%d-%H%M%S).tar.gz" -C / etc/ufw
sudo ufw status numbered
sudo ufw show added
```

TCP/3000 is intentionally left open for the follow-up project, so no deletion is needed now. If that project is dropped, remove the rule by its specification rather than by number, since rule numbers can change:

```bash
sudo ufw delete allow from 192.168.82.0/24 to any port 3000 proto tcp
sudo ufw status verbose
```


### Nginx — back up before editing

```bash
sudo cp -a /etc/nginx "/etc/nginx.backup.$(date +%Y%m%d-%H%M%S)"
sudoedit /etc/nginx/nginx.conf
sudo nginx -t
sudo systemctl reload nginx
sudo systemctl is-active nginx
curl -sS -D - -o /dev/null http://127.0.0.1/
```

Only reload Nginx after the syntax test succeeds. The current audit inventory did not find an Nginx backup in the checked locations, create one before any future modification.

## 6. Final Verification

| Check | Observed result | Evidence |
|---|---|---|
| SSH syntax | Pass | [`ssh-hardening.txt`](../evidence/ssh-hardening.txt) |
| SSH service | Active | [`ssh-hardening.txt`](../evidence/ssh-hardening.txt) |
| SSH public-key login | Success for `user`, exit status `0` | [SSH key screenshot](../evidence/Screenshots/ssh-key-authentication.png) |
| SSH network exposure | TCP/22 open | [`service-scan.nmap`](../evidence/service-scan.nmap) |
| UFW | Active, incoming default deny | [`ufw-configuration.txt`](../evidence/ufw-configuration.txt) |
| Nginx syntax and service | Test passed, service active | [`nginx-configuration.txt`](../evidence/nginx-configuration.txt) |
| HTTP availability | `HTTP/1.1 200 OK` | [`http-headers.txt`](../evidence/http-headers.txt) |
| HTTP headers | Three listed security headers returned | [`http-headers.txt`](../evidence/http-headers.txt) |
| TCP/3000 | Closed in current scan | [`tcp-scan.nmap`](../evidence/tcp-scan.nmap), [`ufw-configuration.txt`](../evidence/ufw-configuration.txt) |

![SSH configuration verification](../evidence/Screenshots/ssh-configuration.png)

![HTTP response verification](../evidence/Screenshots/http-headers.png)

## 7. Summary Table — Before vs After

The “Before” column uses historical project notes where original raw evidence was not preserved. It must not be interpreted as a fully revalidated baseline.

| Control / service | Before | After / current audit | Status |
|---|---|---|---|
| SSH root login | Historical note: `prohibit-password` | Effective value: `no` | Current setting verified |
| SSH password authentication | Historical note: enabled | Effective value: `no`, public-key login test succeeded | Current state verified |
| SSH failed attempts | Historical note: `MaxAuthTries 6` | Effective value: `3` | Current setting verified |
| SSH availability | TCP/22 open in historical Nmap on Sep 10, 2026 | TCP/22 open, public-key login successful | Available in current test |
| UFW | Historical note: inactive | Active, incoming default `deny`, outgoing default `allow` | Current state verified |
| Firewall rule scope | Historical rule set not preserved in raw output | TCP/22, TCP/80, TCP/3000 | Allowed from lab subnet: TCP/3000 intentionally retained |
| Nginx version disclosure | Historical note: `nginx/1.28.3 (Ubuntu)` in `Server` header | `server_tokens off`, response header is `Server: nginx` | Version detail not observed in current response |
| HTTP availability | Original baseline response not present in this archive | `HTTP/1.1 200 OK`, Nginx active | Available in current test |
| HTTP security headers | Baseline values not independently available in this archive | Three listed security headers returned | Current response verified |

## 8. Conclusion

The current evidence supports that SSH configuration syntax is valid, key-based authentication works for the tested account, UFW is active with a default-deny incoming policy, and Nginx serves HTTP successfully with the documented directives and headers. The current network scan shows TCP/22 and TCP/80 open, while TCP/3000 is closed because no service is listening yet.

This conclusion distinguishes verified current output from historical project notes: several pre-hardening conditions are recorded in earlier notes but are not backed by original raw output in this archive. This assessment verifies the observed lab configuration, it does not establish that the system is free of all vulnerabilities.
