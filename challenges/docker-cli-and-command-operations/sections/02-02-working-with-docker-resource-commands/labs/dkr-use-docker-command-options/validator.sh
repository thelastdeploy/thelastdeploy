#!/bin/bash
# validator.sh — docker-cli-and-command-operations / 02-working-with-docker-resource-commands / dkr-use-docker-command-options
set -euo pipefail

if ! docker inspect cli-opts-app >/dev/null 2>&1; then
  echo "FAIL: Container 'cli-opts-app' does not exist."
  exit 1
fi

if [ "$(docker inspect cli-opts-app --format '{{.State.Running}}')" != "true" ]; then
  echo "FAIL: Container 'cli-opts-app' is not running."
  exit 1
fi

ENVS=$(docker inspect cli-opts-app --format '{{range .Config.Env}}{{println .}}{{end}}')
if ! echo "$ENVS" | grep -qx 'APP_ENV=staging'; then
  echo "FAIL: Environment variable 'APP_ENV=staging' not set."
  exit 1
fi

LABEL=$(docker inspect cli-opts-app --format '{{index .Config.Labels "team"}}')
if [ "$LABEL" != "platform" ]; then
  echo "FAIL: Expected label team='platform', got '$LABEL'."
  exit 1
fi

RESTART=$(docker inspect cli-opts-app --format '{{.HostConfig.RestartPolicy.Name}}')
if [ "$RESTART" != "unless-stopped" ]; then
  echo "FAIL: Expected restart policy 'unless-stopped', got '$RESTART'."
  exit 1
fi

HOSTNAME=$(docker inspect cli-opts-app --format '{{.Config.Hostname}}')
if [ "$HOSTNAME" != "worker-01" ]; then
  echo "FAIL: Expected hostname 'worker-01', got '$HOSTNAME'."
  exit 1
fi

echo "PASS: All docker run options verified."
exit 0

