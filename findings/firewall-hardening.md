# UFW Firewall Hardening Assessment

Language: English | [Versi Bahasa Indonesia](firewall-hardening.id.md)

## Scope

UFW on Ubuntu Server `192.168.82.129`, verified from an isolated VMware lab network. Kali Linux `192.168.82.130` was the assessment workstation.

## Historical condition and remediation

The original project notes report that UFW was inactive before hardening. The current audit verifies the resulting firewall state, the original inactive-state output is not part of the current evidence archive.

## Current firewall configuration

[`../evidence/ufw-configuration.txt`](../evidence/ufw-configuration.txt) records UFW as active, with logging enabled at low level, default incoming policy `deny`, default outgoing policy `allow`, and routed traffic disabled. The current rules allow TCP ports 22, 80, and 3000 from `192.168.82.0/24`.

| Port | Current rule | Service context |
|---|---|---|
| TCP/22 | Allow from `192.168.82.0/24` | SSH |
| TCP/80 | Allow from `192.168.82.0/24` | HTTP/Nginx |
| TCP/3000 | Allow from `192.168.82.0/24` | Intentionally allowed for a planned follow-up project; no service was listening during this scan |

Current UFW status and rules:

![UFW status and rules](../evidence/Screenshots/ufw-status.png)

## Network verification

The service scan found TCP/22 and TCP/80 open. The full TCP scan found 65,532 TCP ports filtered, TCP/22 and TCP/80 open, and TCP/3000 closed. See [`../evidence/service-scan.nmap`](../evidence/service-scan.nmap) and [`../evidence/tcp-scan.nmap`](../evidence/tcp-scan.nmap). The screenshots below provide a quick visual summary of both scans.

![Nmap service scan](../evidence/Screenshots/service-scan.png)

![Full TCP scan](../evidence/Screenshots/tcp-scan.png)

The scan is consistent with limited exposure, but a port scan alone does not prove that every filtered port is blocked solely by UFW.

## Finding and recommendation

**Finding:** UFW was reportedly inactive before hardening. **Status:** the current audit confirms UFW is active and applying a default-deny incoming policy.

**Recommendation:** retain explicit rules only for services required by the lab. Review the TCP/3000 rule and remove it only after confirming that Juice Shop or another service no longer needs access.

## Conclusion

The current evidence verifies an active UFW configuration with restrictive default inbound behavior and lab-subnet allow rules. The extra TCP/3000 allow rule should be reviewed to keep the configuration aligned with the intended service scope.
