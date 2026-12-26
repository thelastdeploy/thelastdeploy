#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Configures Container DNS Search Domains
# Module: docker-dns-and-service-discovery
# Section: 05-dns-configuration-and-upstream-resolution
# Lab ID: dkr-configure-container-dns-search-domains
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-configure-container-dns-search-domains"

# Step 1: Run dns-search-box with custom DNS search domains
student_exec \
  --step-name "Run dns-search-box with --dns-search prod.internal --dns-search svc.local" \
  --cmd "docker run -d --name dns-search-box --dns-search prod.internal --dns-search svc.local alpine:3.18.5 sleep 1000" \
  --expect-exit-code 0

# Step 2: Inspect HostConfig.DnsSearch
student_exec \
  --step-name "Verify HostConfig.DnsSearch on dns-search-box" \
  --cmd "docker inspect dns-search-box --format '{{json .HostConfig.DnsSearch}}'" \
  --expect-exit-code 0 \
  --expect-stdout-contains "prod.internal"

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container DNS search domains configured."

