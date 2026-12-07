# Network Security Assessment & Hardening

Security check of one Ubuntu Server VM in VMware, run from a Kali Linux VM. Each issue was measured, fixed, then tested again with the same commands.

Kali: `192.168.82.130`. Ubuntu (target): `192.168.82.129`.

| ID | Finding | Severity | Before | After |
|---|---|---|---|---|
| F-01 | SSH accepts passwords | Medium | Password login on, Nmap lists `publickey` and `password` | `publickey` only, key login works |
| F-02 | Port 3000 allowed for the whole subnet | Low | Rule present, test listener reachable (`open`) | Rule removed, port `filtered` |
| F-03 | Nginx version visible, security headers missing | Low | `Server: nginx/1.28.3`, three headers missing | `Server: nginx`, three headers present |

Repo contents: [report](reports/assessment-report.md), [findings](findings/), [evidence](evidence/README.md) and [scan script](scripts/README.md).

Notes:

- The "before" state for F-01 and F-03 was set up on purpose for the test. SSH password login was turned on temporarily, `server_tokens` set to `on`, headers disabled. It is not the server's original configuration. The UFW rules in F-02 were already there.
- System packages were updated automatically (`unattended-upgrades`) between the two test rounds, then the VM was rebooted. The Lynis score increase cannot be credited to the hardening. Details in [section 4 of the report](reports/assessment-report.md#4-changes-between-baseline-and-retest).
- One host, TCP scan only, lab environment. Not a production pentest.

[Bahasa Indonesia](README.id.md)
