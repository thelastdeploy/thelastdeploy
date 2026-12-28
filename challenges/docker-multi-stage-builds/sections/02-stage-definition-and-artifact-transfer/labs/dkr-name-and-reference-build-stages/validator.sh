#!/usr/bin/env bash
set -euo pipefail

DF="$HOME/msb-labs/named/Dockerfile"
if ! grep -qiE "^FROM .* AS compiler" "$DF" || ! grep -qiE "^FROM .* AS runner" "$DF"; then
  echo "FAIL: $DF must define named stages 'compiler' and 'runner'."
  exit 1
fi

if ! grep -qi "COPY --from=compiler" "$DF"; then
  echo "FAIL: $DF must reference the stage via 'COPY --from=compiler'."
  exit 1
fi

if ! docker image inspect msb-named:1.0 >/dev/null 2>&1; then
  echo "FAIL: Image 'msb-named:1.0' not found."
  exit 1
fi

ART=$(docker run --rm msb-named:1.0 cat /srv/artifact.txt 2>/dev/null | tr -d '\r\n' || true)
if [ "$ART" != "compiled-ok" ]; then
  echo "FAIL: Expected /srv/artifact.txt to contain 'compiled-ok', got '$ART'."
  exit 1
fi

echo "PASS: Named stages 'compiler' and 'runner' verified."

