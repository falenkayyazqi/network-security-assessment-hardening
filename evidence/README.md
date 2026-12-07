# Evidence Index

Raw output is kept as captured. Files under `comparison/` are derived from the raw files, with the command at the top of each.

| Location | Contents |
|---|---|
| [`environment.md`](environment.md) | Lab hosts, addresses and interfaces |
| `baseline/ssh/` | Effective SSH settings, `nsa_test` password login, Nmap SSH checks |
| `baseline/firewall/` | UFW rules, port 3000 listener, access test from Kali |
| `baseline/nginx/` | HTTP headers and Nginx configuration lines |
| `baseline/nmap/` | Full TCP scan, service detection, SSH checks, HTTP headers, run log |
| `baseline/lynis/` | Lynis console output and `report.dat` |
| `retest/ssh/` | Effective SSH settings, key login, password attempt, Ubuntu journal for the test account |
| `retest/firewall/` | UFW rules after the change, port 3000 probe |
| `retest/nginx/` | HTTP headers and Nginx configuration lines |
| `retest/nmap/` | Same Nmap checks as the baseline, run log |
| `retest/lynis/` | Lynis console output and `report.dat` |
| `retest/final-state.txt` | Interfaces, listening ports, UFW, SSH, Nginx, test account and port 3000 state |
| `retest/reboot-validation/` | State before and after the reboot, plus Lynis after the reboot |
| `comparison/` | Nmap, header and SSH diffs, [`lynis-index.txt`](comparison/lynis-index.txt), [`package-changes.txt`](comparison/package-changes.txt) and [`apt-history-tail.txt`](comparison/apt-history-tail.txt) |
| `Screenshots/` | Seven screenshots, listed below |

## Screenshots

Red boxes were added after capture to mark the relevant lines. The text itself is unchanged.

| File | Shows |
|---|---|
| `01-ssh-baseline-password.png` | Password login before the fix (contents of `password-login.txt` with a title line) |
| `02-ssh-retest-authentication.png` | Key login and password attempt during the retest |
| `03-firewall-baseline-port-3000.png` | Port 3000 access test before the fix |
| `04-firewall-retest-port-3000.png` | Timeout and `filtered` on port 3000 during the retest |
| `05-nginx-baseline-headers.png` | Headers before the fix (contents of `http-headers.txt` with a title line) |
| `06-nginx-retest-headers.png` | Headers during the retest |
| `07-network-retest.png` | Ports, SSH methods and services from the retest Nmap run |

## Notes

- `baseline/ssh/` and `baseline/nginx/` hold the first manual captures. `baseline/nmap/` holds the scripted run a few minutes later, so similar files differ only by time.
- `baseline/nginx/nginx-config-before.txt` is a full `nginx -T` dump showing `server_tokens off` and the three headers, the hardened configuration before the baseline was changed.
- The Lynis `report.dat` files contain host names, addresses and the full package list.

[Bahasa Indonesia](README.id.md)
