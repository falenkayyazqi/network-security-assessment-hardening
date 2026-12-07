# Scan Script

`scan.sh` collects Nmap and HTTP response-header evidence for one round (`baseline` or `retest`) using the same options each time.

Run from Kali. It requires `nmap`, `curl`, `sudo`, and an SSH username:

```bash
TARGET="192.168.82.129" SSH_USER="user" bash scripts/scan.sh baseline
TARGET="192.168.82.129" SSH_USER="user" bash scripts/scan.sh retest
```

Set `TARGET` to the lab host's IPv4 address and `SSH_USER` to the test account. The script validates the IPv4 address before scanning. Output goes to `~/nsa-work/evidence/<round>/nmap/` and must be copied into `evidence/<round>/nmap/` in the repository.

The script runs a full TCP scan (`-p- -T4`), version detection on ports 22, 80 and 3000, the `ssh2-enum-algos` and `ssh-auth-methods` Nmap scripts, and one `curl` request for HTTP headers.

Run it only against systems you own or are explicitly authorized to test.

[Bahasa Indonesia](README.id.md)
