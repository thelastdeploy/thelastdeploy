#!/bin/bash
# validator.sh — docker-engine-architecture / 05-how-docker-creates-containers / dkr-investigate-container-runtime-metadata
set -euo pipefail

FILE="$HOME/docker-arch/runtime_meta.txt"

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

EXPECTED_RUNTIME=$(docker inspect arch-meta-target --format '{{.HostConfig.Runtime}}')
EXPECTED_NET=$(docker inspect arch-meta-target --format '{{.HostConfig.NetworkMode}}')
EXPECTED_GRAPH=$(docker inspect arch-meta-target --format '{{if .GraphDriver}}{{.GraphDriver.Name}}{{end}}')
if [ -z "$EXPECTED_GRAPH" ]; then
  EXPECTED_GRAPH=$(docker info --format '{{.Driver}}')
fi

ACTUAL_RUNTIME=$(grep -E '^runtime=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
ACTUAL_NET=$(grep -E '^network_mode=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
ACTUAL_GRAPH=$(grep -E '^graph_driver=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)

if [ "$ACTUAL_RUNTIME" != "$EXPECTED_RUNTIME" ]; then
  echo "FAIL: Expected runtime='$EXPECTED_RUNTIME', got '${ACTUAL_RUNTIME:-<missing>}'."
  exit 1
fi

if [ "$ACTUAL_NET" != "$EXPECTED_NET" ]; then
  echo "FAIL: Expected network_mode='$EXPECTED_NET', got '${ACTUAL_NET:-<missing>}'."
  exit 1
fi

if [ "$ACTUAL_GRAPH" != "$EXPECTED_GRAPH" ]; then
  echo "FAIL: Expected graph_driver='$EXPECTED_GRAPH', got '${ACTUAL_GRAPH:-<missing>}'."
  exit 1
fi

echo "PASS: Container runtime metadata verified."
exit 0

