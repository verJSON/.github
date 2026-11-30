#!/usr/bin/env bash
set -euo pipefail
here="$(cd -- "$(dirname -- "$0")" && pwd)"
route_file="${1:?provide a reviewed demo route JSON file}"
test "$(id -u)" -eq 0
test "$(docker inspect verjson-nexus-1954 --format '{{json .HostConfig.PortBindings}}')" = '{}'
test -f /etc/verjson-policy-broker/infisical-universal.cred
/usr/bin/python3 -I -c 'import jwt, cryptography'
/usr/bin/python3 -EBs "$here/broker_test.py"
caddy validate --config "$here/Caddyfile" --adapter caddyfile
if ! getent group verjson-policy-gateway >/dev/null; then
    groupadd --system verjson-policy-gateway
fi
install -d -m 0755 /opt/verjson-policy-broker /etc/verjson-policy-broker
install -m 0644 "$here/signer.py" "$here/gateway.py" /opt/verjson-policy-broker/
install -m 0644 "$route_file" /etc/verjson-policy-broker/route.json
install -m 0644 "$here"/verjson-policy-* /etc/systemd/system/
install -m 0644 "$here/Caddyfile" /etc/caddy/Caddyfile
systemctl daemon-reload
systemctl enable --now verjson-policy-signer.socket verjson-policy-gateway.service
systemctl restart verjson-policy-signer.service verjson-policy-gateway.service
systemctl restart caddy.service
