# Docker Engine API and Runtime Interaction

Every `docker` CLI command translates into HTTP/JSON requests sent to `dockerd` over `/var/run/docker.sock`. You can bypass the CLI completely and talk directly to the Engine API using `curl --unix-socket /var/run/docker.sock`.

---

## Direct Engine API Requests

```bash
# Health ping and version metadata
curl -fsS --unix-socket /var/run/docker.sock http://localhost/_ping
curl -fsS --unix-socket /var/run/docker.sock http://localhost/version | jq .

# Create and start a container via the REST API
curl -fsS --unix-socket /var/run/docker.sock \
  -X POST -H "Content-Type: application/json" \
  -d '{"Image":"alpine:3.18.5","Cmd":["sleep","infinity"]}' \
  "http://localhost/containers/create?name=api-ctr"

curl -fsS --unix-socket /var/run/docker.sock \
  -X POST "http://localhost/containers/api-ctr/start"
```

---

## Engine Event Stream (`docker events` / `/events`)

`dockerd` emits structured lifecycle events (`create`, `start`, `die`, `destroy`) as containerd/shim state changes occur:

```bash
docker events --since 1m --until 0s --filter container=my-ctr --format '{{.Action}}'
```

---

## Lab Tasks

### Task 1: Inspect Docker Engine API Endpoints (`dkr-inspect-docker-engine-api-endpoints`)

1. Start the lab:
   ```bash
   tld start dkr-inspect-docker-engine-api-endpoints
   ```
2. Query `/_ping` and `/containers/json` directly over `/var/run/docker.sock` with `curl`, saving `/containers/json` to `$HOME/rti-labs/api-endpoints/containers.json`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 2: Trace API Container Creation Request (`dkr-trace-api-container-creation-request`)

1. Start the lab:
   ```bash
   tld start dkr-trace-api-container-creation-request
   ```
2. Use `curl --unix-socket /var/run/docker.sock` (`POST /containers/create?name=rti-api-ctr` and `POST /containers/rti-api-ctr/start`) to create and start `rti-api-ctr` without using `docker run`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 3: Examine Docker Engine Event Stream (`dkr-examine-docker-engine-event-stream`)

1. Start the lab:
   ```bash
   tld start dkr-examine-docker-engine-event-stream
   ```
2. Run a short-lived container `rti-ev-ctr` (`echo event-ok`), then capture `docker events --since 1m --until 0s --filter container=rti-ev-ctr --format '{{.Action}}'` into `$HOME/rti-labs/events/actions.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 4: Investigate Engine Runtime Responsibilities (`dkr-investigate-engine-runtime-responsibilities`)

1. Start the lab:
   ```bash
   tld start dkr-investigate-engine-runtime-responsibilities
   ```
2. Inspect `docker info` (`DefaultRuntime`, `Runtimes`, `Driver`) and `ps -ef` (`dockerd`, `containerd`), recording the active runtime and storage driver in `$HOME/rti-labs/resp/engine-runtime.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

