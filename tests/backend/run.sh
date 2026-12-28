#!/usr/bin/env bash
set -euo pipefail
suite=$(cd "$(dirname "$0")" && pwd)
cd "$suite/../../web/backend"
export PYTHONPATH="$PWD"
export ENVIRONMENT=test
password=$(python -c 'import secrets; print(secrets.token_hex(24))')
SECRET_KEY=$(python -c 'import secrets; print(secrets.token_hex(32))')
export SECRET_KEY
container="tld-tests-$$-$RANDOM"
cleanup() {
    docker rm -f "$container" >/dev/null 2>&1 || true
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

docker run -d --name "$container" -p 127.0.0.1::5432 \
    -e POSTGRES_PASSWORD="$password" -e POSTGRES_DB=tld_test postgres:16-alpine >/dev/null
address=$(docker port "$container" 5432/tcp)
[[ $address =~ ^127\.0\.0\.1:[0-9]+$ ]] || exit 1
export DATABASE_URL="postgresql+asyncpg://postgres:$password@$address/tld_test"
for attempt in {1..60}; do
    if docker exec "$container" pg_isready -h 127.0.0.1 -U postgres -d tld_test >/dev/null; then
        break
    fi
    if [[ $attempt == 60 ]]; then
        echo "Test database did not start" >&2
        exit 1
    fi
    sleep 1
done
python -m alembic upgrade head
mkdir -p "$suite/reports"
python -m pytest "$suite" --asyncio-mode=auto -o asyncio_default_fixture_loop_scope=function \
    --html="$suite/reports/index.html" --self-contained-html "$@"
