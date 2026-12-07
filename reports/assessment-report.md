# Network Security Assessment & Hardening Report

## 1. Environment

| Item | Detail |
|---|---|
| Target | Ubuntu Server 26.04.1 LTS (`Falen-Vmware`), `192.168.82.129` on `ens37` |
| Other interface | `ens33`, `192.168.61.129`, separate VMware network that holds the default route |
| Tester | Kali Linux, `192.168.82.130` |
| Network | `192.168.82.0/24`, isolated VMware lab |
| Tools | Nmap 7.99, curl, OpenSSH, UFW, Nginx, Lynis 3.1.6 |

Checked: TCP services, SSH authentication, UFW rules, Nginx response headers and a Lynis audit.

## 2. Method

The F-01 and F-03 baselines were set up on purpose. SSH password login was turned on temporarily for the account `nsa_test`, `server_tokens` was set to `on` with the three headers commented out, and a temporary Python HTTP server ran on port 3000. This is not the server's original configuration. The UFW rules in F-02 were already in place.

After that the hardened SSH and Nginx settings were restored, the UFW rules narrowed, and the tests repeated. Nmap options were identical in both rounds ([`scripts/scan.sh`](../scripts/scan.sh)): full TCP scan `-p- -T4`, version detection on ports 22, 80 and 3000, SSH algorithm and authentication-method scripts, and HTTP headers through curl.

| Time (UTC+7) | Activity |
|---|---|
| 4 Dec, 20:41 to 22:12 | Baseline captures: UFW, SSH, Nginx, port 3000 test, Nmap, Lynis, password login, HTTP headers |
| 5 Dec, 07:29 to 08:12 | VM booted, `unattended-upgrade` installed updates (last transaction ended 08:12:17) |
| 5 Dec, 10:55 to 10:56 | Hardened SSH and Nginx settings captured after restoring them |
| 5 Dec, 14:16 to 14:17 | UFW rules after the change, Lynis retest |
| 5 Dec, 14:36 to 14:43 | Retest: port 3000, SSH login, HTTP headers, Nmap |
| 5 Dec, 14:56 | Final state capture |
| 5 Dec, 15:32 to 15:45 | Reboot, checks afterwards, Lynis after reboot |

The two VMs' clocks differ by about 78 seconds (Ubuntu is ahead). Timestamps from different VMs need to be read with that offset.

## 3. Results

Results for each finding are in [F-01](../findings/ssh-hardening.md), [F-02](../findings/firewall-hardening.md) and [F-03](../findings/nginx-hardening.md). The summary table is in the [README](../README.md).

![Retest Nmap results](../evidence/Screenshots/07-network-retest.png)

Severity is a project rating from likelihood and impact, not a CVSS score.

## 4. Changes between baseline and retest

System packages were updated between the baseline Lynis run (4 Dec, 22:05) and the retest Lynis run (5 Dec, 14:17). Apt history records `unattended-upgrade` transactions on 5 Dec and the last one ended at 08:12:17. Automatic updates were left on during the test.

- Lynis flagged 152 packages as vulnerable at baseline (PKGS-7392) and 0 at retest. The flag is not proof of an exploitable vulnerability.
- 155 packages changed version, including Nginx `1.28.3-2ubuntu1.11` to `1.28.3-2ubuntu1.14` and the kernel packages (`7.0.0-44` in, `7.0.0-34` out).
- At 15:32 the VM was still on kernel `7.0.0-38-generic` and waiting for a reboot. After the reboot (15:44) the kernel was `7.0.0-44-generic`, SSH and Nginx were active, the UFW rules were the same, nothing listened on port 3000, and Lynis no longer asked for a reboot.

| Lynis | Hardening index | Suggestions |
|---|---:|---:|
| Baseline, 4 Dec | 64 | 47 |
| Retest, 5 Dec | 68 | 45 |
| After reboot, 5 Dec | 69 | 45 |

The index change comes from package updates and configuration changes together, so the score is context only. The F-03 retest also ran on the updated Nginx package. Evidence: [`apt-history-tail.txt`](../evidence/comparison/apt-history-tail.txt), [`package-changes.txt`](../evidence/comparison/package-changes.txt), [`lynis-index.txt`](../evidence/comparison/lynis-index.txt), [`reboot-validation/`](../evidence/retest/reboot-validation/).

## 5. Final state

From [`final-state.txt`](../evidence/retest/final-state.txt) (5 Dec, 14:56):

- SSH and Nginx active. UFW active with incoming default `deny`, ports 22 and 80 allowed only from `192.168.82.130`.
- SSH: password and keyboard-interactive off, root login off, public key on, `MaxAuthTries 3`.
- No listener on port 3000. The account `nsa_test` was deleted at 14:54.
- Other listening services are outside the three findings and were not reviewed: `cupsd` (loopback), `avahi-daemon` (UDP 5353), `chronyd` and `systemd-resolved` (loopback).

## 6. Limitations

- One host in a VMware lab, not a production pentest.
- TCP only. UDP was not scanned, although `avahi-daemon` listens on UDP 5353.
- No exploitation, web application testing or per-package CVE validation. Lynis suggestions are recommendations only.
- The F-02 retest was not run with a listener active, see [F-02](../findings/firewall-hardening.md).
- Automatic updates were on during the test and installed packages between the two rounds (section 4).

[Bahasa Indonesia](assessment-report.id.md)
