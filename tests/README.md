# The Last Deploy — Test Suites

All platform and curriculum test suites live under `tests/`:

| Directory | Component | Description |
|---|---|---|
| [`tests/labs/`](./labs/) | Curriculum Labs | Automated lab scenario runner (`run.sh`) and positive learner journeys under `tests/labs/labs/` |
| [`tests/backend/`](./backend/) | `web/backend/` | FastAPI unit and integration tests |
| [`tests/frontend/`](./frontend/) | `web/frontend/` | Next.js web application component and end-to-end tests |
| [`tests/landing/`](./landing/) | `landing/` | Landing page and documentation link/build/lint checks |
| [`tests/cli/`](./cli/) | `agent/` | CLI integration and TUI tests (Go package unit tests also live alongside code as `*_test.go`) |

## Running Lab Tests

```bash
make test-labs
# Or for a single lab:
make test-lab ID=<lab-id>
```

## Running Go CLI Unit Tests

```bash
make verify   # runs gofmt, go vet, and go test ./...
```

