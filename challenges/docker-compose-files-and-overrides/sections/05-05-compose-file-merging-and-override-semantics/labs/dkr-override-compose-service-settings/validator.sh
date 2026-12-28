#!/bin/bash
# validator.sh — docker-compose-files-and-overrides / 05-compose-file-merging-and-override-semantics / dkr-override-compose-service-settings
set -euo pipefail

PROD="$HOME/cmp-labs/override/compose.prod.yaml"
REND="$HOME/cmp-labs/override_rendered.yaml"

if [ ! -f "$PROD" ] || [ ! -f "$REND" ]; then
  echo "FAIL: Missing compose.prod.yaml or override_rendered.yaml."
  exit 1
fi

RESTART=$(docker compose -f "$REND" config --format json | jq -r '.services.api.restart // empty')
if [ "$RESTART" != "unless-stopped" ]; then
  echo "FAIL: Expected restart='unless-stopped' in rendered config, got '${RESTART:-<missing>}'."
  exit 1
fi

CID=$(docker compose -p cmp-override ps -q api 2>/dev/null || true)
if [ -z "$CID" ]; then
  echo "FAIL: Service 'api' in project 'cmp-override' is not running."
  exit 1
fi

C_RESTART=$(docker inspect "$CID" --format '{{.HostConfig.RestartPolicy.Name}}')
if [ "$C_RESTART" != "unless-stopped" ]; then
  echo "FAIL: Running container 'api' restart policy is '$C_RESTART', expected 'unless-stopped'."
  exit 1
fi

echo "PASS: Compose service settings overridden and deployed."
exit 0

