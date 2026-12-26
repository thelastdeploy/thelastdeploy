#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Observes Service Discovery After Container Recreation
# Module: docker-dns-and-service-discovery
# Section: 04-service-discovery-across-network-memberships
# Lab ID: dkr-observe-service-discovery-after-container-recreation
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-observe-service-discovery-after-container-recreation"

# Step 1: Record old IP, replace container with placeholder to force new IP, and recreate dns-ephemeral-svc
student_exec \
  --step-name "Capture old IP, recreate dns-ephemeral-svc with alias web-svc, and record new IP" \
  --cmd "mkdir -p \"\$HOME/dns-labs\" && OLD_IP=\$(docker inspect dns-ephemeral-svc --format '{{json .NetworkSettings.Networks}}' | jq -r '.[\"dns-recreate-net\"].IPAddress') && docker rm -f dns-ephemeral-svc && docker run -d --name dns-placeholder --network dns-recreate-net alpine:3.18.5 sleep 1000 && docker run -d --name dns-ephemeral-svc --network dns-recreate-net --network-alias web-svc nginx:alpine && NEW_IP=\$(docker inspect dns-ephemeral-svc --format '{{json .NetworkSettings.Networks}}' | jq -r '.[\"dns-recreate-net\"].IPAddress') && printf 'old_ip=%s\nnew_ip=%s\n' \"\$OLD_IP\" \"\$NEW_IP\" > \"\$HOME/dns-labs/recreate_ips.txt\"" \
  --expect-exit-code 0

# Step 2: Verify dns-consumer still resolves web-svc
student_exec \
  --step-name "Verify dns-consumer reaches recreated http://web-svc" \
  --cmd "docker exec dns-consumer wget -qO- http://web-svc" \
  --expect-exit-code 0 \
  --expect-stdout-contains "nginx"

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Service discovery verified after container recreation."

