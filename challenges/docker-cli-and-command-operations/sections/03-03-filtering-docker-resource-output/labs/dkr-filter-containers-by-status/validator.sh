#!/bin/bash
# validator.sh — docker-cli-and-command-operations / 03-filtering-docker-resource-output / dkr-filter-containers-by-status
set -euo pipefail

RUN_FILE="$HOME/docker-cli/running.txt"
EXIT_FILE="$HOME/docker-cli/exited.txt"

if [ ! -f "$RUN_FILE" ] || [ ! -f "$EXIT_FILE" ]; then
  echo "FAIL: Missing running.txt or exited.txt in $HOME/docker-cli."
  exit 1
fi

EXP_RUN=$(docker ps -a --filter name=cli- --filter status=running --format '{{.Names}}' | sort)
EXP_EXIT=$(docker ps -a --filter name=cli- --filter status=exited --format '{{.Names}}' | sort)

ACT_RUN=$(tr -d '\r' < "$RUN_FILE" | sed '/^$/d' | sort)
ACT_EXIT=$(tr -d '\r' < "$EXIT_FILE" | sed '/^$/d' | sort)

if [ "$ACT_RUN" != "$EXP_RUN" ]; then
  echo "FAIL: running.txt mismatch. Expected:\n$EXP_RUN\nGot:\n$ACT_RUN"
  exit 1
fi

if [ "$ACT_EXIT" != "$EXP_EXIT" ]; then
  echo "FAIL: exited.txt mismatch. Expected:\n$EXP_EXIT\nGot:\n$ACT_EXIT"
  exit 1
fi

echo "PASS: Containers filtered by status accurately."
exit 0

