#!/usr/bin/env bash
set -euo pipefail

if [ "$(docker inspect --format '{{.State.Running}}' hrd-tmpfs-app 2>/dev/null || true)" != "true" ]; then
  echo "FAIL: Container 'hrd-tmpfs-app' is not running."
  exit 1
fi

if [ "$(docker inspect --format '{{.HostConfig.ReadonlyRootfs}}' hrd-tmpfs-app)" != "true" ]; then
  echo "FAIL: 'hrd-tmpfs-app' must use --read-only."
  exit 1
fi

TMPFS=$(docker inspect --format '{{json .HostConfig.Tmpfs}}' hrd-tmpfs-app)
if ! echo "$TMPFS" | jq -e '.["/var/run/app"] | contains("noexec") and contains("nosuid")' >/dev/null 2>&1; then
  echo "FAIL: Expected --tmpfs /var/run/app with noexec,nosuid; got: $TMPFS"
  exit 1
fi

echo "PASS: Scoped writable tmpfs configured alongside --read-only."

