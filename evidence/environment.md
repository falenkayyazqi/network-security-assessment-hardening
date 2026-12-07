# Lab Environment

Assessment target: Ubuntu Server `192.168.82.129` (`Falen-Vmware`).
Assessment host: Kali Linux `192.168.82.130`.
Lab subnet: `192.168.82.0/24`.
Virtualization: VMware.

The Ubuntu host has two interfaces:
- `ens37`: `192.168.82.129/24` (Kali-facing lab network)
- `ens33`: `192.168.61.129/24` (separate VMware network)

The default route shown in the final-state capture uses `ens33` via `192.168.61.2`. Assessment traffic to Kali uses the directly connected `ens37` network.

See [`retest/final-state.txt`](retest/final-state.txt), Nmap output under [`baseline/nmap/`](baseline/nmap/) and [`retest/nmap/`](retest/nmap/).
