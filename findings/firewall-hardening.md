# F-02: Port 3000 allowed for the whole subnet

Severity: Low. Status: fixed, with one limitation in the retest.

Nothing runs on port 3000, but UFW allowed it from all of `192.168.82.0/24`, together with ports 22 and 80. The rule was already there before the test. Any service started on that port would be reachable by the whole subnet right away.

## Before (4 Dec)

To make the exposure visible, a temporary Python HTTP server ran on `192.168.82.129:3000`. From Kali, `curl` got `200 OK` and Nmap showed `3000/tcp open` (`syn-ack`).

![Port 3000 before the fix](../evidence/Screenshots/03-firewall-baseline-port-3000.png)

## Fix

The port 3000 rule was removed. The port 22 and 80 rules were narrowed from the subnet to the Kali host only (`192.168.82.130`).

## Retest (5 Dec)

UFW allows only ports 22 and 80 from `192.168.82.130`. `curl` to port 3000 timed out (exit 28) and Nmap showed `3000/tcp filtered` with reason `no-response`. A plain closed port answers with a reset and is reported as `closed`, so `no-response` fits a packet dropped by UFW.

![Port 3000 after the fix](../evidence/Screenshots/04-firewall-retest-port-3000.png)

Limitation: the retest was not run with a listener up. It shows the port is blocked, not that a running service became unreachable. To show that, the probe would be repeated with a temporary listener and `ss -lntp` recorded before and after.

Evidence: [`ufw-before`](../evidence/baseline/firewall/ufw-before.txt), [`listener`](../evidence/baseline/firewall/listener.txt) and [`port-3000-access`](../evidence/baseline/firewall/port-3000-access.txt) (before), [`ufw-after`](../evidence/retest/firewall/ufw-after.txt), [`port-3000-access`](../evidence/retest/firewall/port-3000-access.txt), [`final-state`](../evidence/retest/final-state.txt), [`port-diff`](../evidence/comparison/port-diff.txt) and [`service-diff`](../evidence/comparison/service-diff.txt) (after).

[Bahasa Indonesia](firewall-hardening.id.md)
