#!/bin/bash
# Let k3s pod traffic through ufw. ufw defaults to dropping forwarded packets,
# and pods reach the host API / DNS from the pod and service networks, so without
# this a k3s node behind ufw has broken pod networking.
#
# Only these k3s rules are codified. This does not enable ufw, and leaves any
# other rules alone. Needs sudo; run `chezmoi apply` in an interactive shell.
# Idempotent (ufw skips rules that already exist). Sorts before setup-k3s.
set -uo pipefail

if ! command -v ufw >/dev/null 2>&1; then
    echo "==> ufw not installed; skipping firewall setup"
    exit 0
fi

echo "==> Allowing k3s pod/service traffic through ufw (needs sudo)"
failed=0
sudo ufw default allow routed || failed=1
sudo ufw allow from 10.42.0.0/16 || failed=1 # k3s pods (default cluster-cidr)
sudo ufw allow from 10.43.0.0/16 || failed=1 # k3s services (default service-cidr)

if ((failed)); then
    echo "==> ufw setup failed; k3s pod networking may not work" >&2
    exit 1
fi
echo "    Verify: sudo ufw status verbose   # expect: allow (routed)"
