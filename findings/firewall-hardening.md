# UFW Firewall Hardening

UFW on Ubuntu Server `192.168.82.129` was checked from Kali Linux on the lab network.

## Configuration

UFW is active with these settings:

- Incoming default: `deny`
- Outgoing default: `allow`
- Routed traffic: `disabled`
- Logging: `low`

Rules allowing traffic from `192.168.82.0/24`:

| Port | Service | Action |
|---|---|---|
| TCP/22 | SSH | Allow |
| TCP/80 | HTTP/Nginx | Allow |
| TCP/3000 | Follow-up project application | Allow |

See [`../evidence/ufw-configuration.txt`](../evidence/ufw-configuration.txt) for the full configuration.

![UFW status](../evidence/Screenshots/ufw-status.png)

## Nmap Results

| Port | State |
|---|---|
| TCP/22 | `open` |
| TCP/80 | `open` |
| TCP/3000 | `closed` |
| Remaining 65,532 ports | `filtered` |

TCP/3000 remains allowed for a follow-up project, but no service is listening on it yet. If an application starts using the port, it will be reachable from the entire lab subnet.

Full results: [`../evidence/service-scan.nmap`](../evidence/service-scan.nmap) and [`../evidence/tcp-scan.nmap`](../evidence/tcp-scan.nmap).

![Nmap service scan](../evidence/Screenshots/service-scan.png)

![Full TCP scan](../evidence/Screenshots/tcp-scan.png)

## Follow-up

Keep rules for services that are actually in use. Remove the TCP/3000 rule when the follow-up project no longer needs it.

Earlier project notes say UFW was inactive. The current configuration shows it is enabled.

[Versi Bahasa Indonesia](firewall-hardening.id.md)
