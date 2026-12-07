#!/usr/bin/env bash
set -Eeuo pipefail

TARGET="${TARGET:?Set TARGET first, e.g. TARGET=192.168.82.129}"
SSH_USER="${SSH_USER:?Set SSH_USER first}"
PHASE="${1:-}"

if [[ ! "$TARGET" =~ ^([0-9]{1,3}\.){3}[0-9]{1,3}$ ]]; then
    echo "Error: TARGET must be a valid IPv4 address." >&2
    exit 1
fi

IFS='.' read -r -a octets <<< "$TARGET"
for octet in "${octets[@]}"; do
    if (( 10#$octet > 255 )); then
        echo "Error: TARGET must be a valid IPv4 address." >&2
        exit 1
    fi
done

if [[ "$PHASE" != "baseline" && "$PHASE" != "retest" ]]; then
    echo "Usage: TARGET=192.168.82.129 SSH_USER=username bash scripts/scan.sh baseline|retest" >&2
    exit 1
fi

OUTPUT_DIR="$HOME/nsa-work/evidence/$PHASE/nmap"

mkdir -p "$OUTPUT_DIR"

echo "[+] Phase: $PHASE"
echo "[+] Target: $TARGET"
echo "[+] SSH user: $SSH_USER"
echo "[!] Run this script only against systems you own or are explicitly authorized to test."

date -Is | tee "$OUTPUT_DIR/timestamp.txt"

echo "[+] Full TCP scan"
sudo nmap -Pn -n -sS -p- -T4 --reason \
    -oA "$OUTPUT_DIR/tcp-full" "$TARGET"

echo "[+] Service detection"
sudo nmap -Pn -n -sV --version-light \
    -p22,80,3000 --reason \
    -oA "$OUTPUT_DIR/services" "$TARGET"

echo "[+] SSH algorithm enumeration"
nmap -Pn -n -p22 \
    --script ssh2-enum-algos \
    -oN "$OUTPUT_DIR/ssh-algorithms.txt" "$TARGET"

echo "[+] SSH authentication methods"
nmap -Pn -n -p22 \
    --script ssh-auth-methods \
    --script-args "ssh.user=$SSH_USER" \
    -oN "$OUTPUT_DIR/ssh-auth-methods.txt" "$TARGET"

echo "[+] HTTP response headers"
curl -sS -D - -o /dev/null --max-time 10 \
    "http://$TARGET/" | tr -d '\r' \
    > "$OUTPUT_DIR/http-headers.txt"

date -Is | tee "$OUTPUT_DIR/completed.txt"

echo "[+] Scan completed"
