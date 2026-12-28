#!/bin/bash
# validator.sh — dockerfile-fundamentals / 05-building-and-running-custom-images / dkr-run-application-from-custom-image
set -euo pipefail

if ! docker inspect df-billing-svc >/dev/null 2>&1; then
  echo "FAIL: Container 'df-billing-svc' does not exist."
  exit 1
fi

if [ "$(docker inspect df-billing-svc --format '{{.State.Running}}')" != "true" ]; then
  echo "FAIL: Container 'df-billing-svc' is not running."
  exit 1
fi

IMG=$(docker inspect df-billing-svc --format '{{.Config.Image}}')
if [ "$IMG" != "df-run-app:1.0" ]; then
  echo "FAIL: Expected image 'df-run-app:1.0', got '$IMG'."
  exit 1
fi

ENVS=$(docker inspect df-billing-svc --format '{{range .Config.Env}}{{println .}}{{end}}')
if ! echo "$ENVS" | grep -qx 'SERVICE_NAME=billing-v2'; then
  echo "FAIL: Expected SERVICE_NAME=billing-v2 in container env."
  exit 1
fi

LBL=$(docker inspect df-billing-svc --format '{{index .Config.Labels "env"}}')
if [ "$LBL" != "staging" ]; then
  echo "FAIL: Expected label env='staging', got '$LBL'."
  exit 1
fi

echo "PASS: Custom image launched with runtime overrides."
exit 0

