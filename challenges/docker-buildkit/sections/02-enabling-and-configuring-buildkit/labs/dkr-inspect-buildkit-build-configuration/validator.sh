#!/usr/bin/env bash
set -euo pipefail

INFO_FILE="$HOME/bk-labs/inspect-bk/builder-info.txt"

if [ ! -f "$INFO_FILE" ]; then
  echo "FAIL: $INFO_FILE does not exist."
  exit 1
fi

if ! grep -q "Driver:" "$INFO_FILE" || ! grep -q "Status:" "$INFO_FILE"; then
  echo "FAIL: $INFO_FILE does not contain expected Driver: and Status: fields from docker buildx inspect."
  exit 1
fi

echo "PASS: BuildKit builder configuration inspected and saved to $INFO_FILE."

