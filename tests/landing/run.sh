#!/usr/bin/env bash
set -euo pipefail

SUITE_DIR=$(cd "$(dirname "$0")" && pwd)
REPO_ROOT=$(cd "$SUITE_DIR/../.." && pwd)
LANDING_DIR="$REPO_ROOT/landing"

echo "==> Running landing ESLint..."
(cd "$LANDING_DIR" && npm run lint)

echo ""
echo "==> Running landing TypeScript check..."
(cd "$LANDING_DIR" && npx tsc --noEmit)

echo ""
echo "==> Running tests/landing/ test suite..."
node --test "$SUITE_DIR"/*.test.mjs "$@"
