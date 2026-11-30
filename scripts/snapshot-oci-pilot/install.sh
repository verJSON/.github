#!/usr/bin/env bash
set -euo pipefail

here="$(cd -- "$(dirname -- "$0")" && pwd)"
source_root="$(dirname -- "$here")"
route="${1:?provide the protected pilot route directory}"
config=/etc/verjson-snapshot-oci-pilot
installation=/opt/verjson-snapshot-oci-pilot
state=/var/lib/verjson-snapshot-oci-pilot/state
witness=/var/lib/verjson-snapshot-oci-witness
account=verjson-oci-pilot

test "$(id -u)" -eq 0
test "$(docker inspect verjson-nexus-1954 --format '{{json .HostConfig.PortBindings}}')" = '{}'
test -f "$config/actors.cred"
test -f "$config/oci-reader.cred"
test -f "$route/route.json"
test -f "$route/oci.json"
test -f "$route/issuer-public.pem"
test -d "$route/snapshot.git/objects"
# A new route is a single-use operation. Recovery preserves both directories.
test ! -e "$config/route"
test ! -e "$state"
test ! -e "$witness"

if ! getent passwd "$account" >/dev/null; then
  useradd --system --user-group --no-create-home --shell /usr/sbin/nologin "$account"
fi
install -d -m 0755 "$installation"
install -d -m 0750 -g "$account" "$config" "$config/route"
install -d -m 0700 -o "$account" -g "$account" "$state" "$witness"
install -m 0644 "$source_root"/{snapshot_gateway_completion,snapshot_handoff,snapshot_oci_gateway,snapshot_publication,snapshot_publication_service,snapshot_receipt_inspect}.py "$installation/"
install -m 0640 -g "$account" "$route"/{route.json,oci.json,issuer-public.pem} "$config/route/"
cp -R -- "$route/snapshot.git" "$config/route/"
chown -R "$account:$account" "$config/route/snapshot.git"
chmod -R a-w,go-rwx "$config/route/snapshot.git"
runuser -u "$account" -- /usr/bin/python3 -EBs "$installation/snapshot_oci_gateway.py" initialize \
  "$state/publication.db" "$witness/current"
install -m 0644 "$here"/verjson-snapshot-oci-pilot.{service,socket} /etc/systemd/system/
systemctl daemon-reload
systemctl enable --now verjson-snapshot-oci-pilot.socket
systemctl start verjson-snapshot-oci-pilot.service
