## Docker Engine API

Every `docker` CLI command ultimately sends an HTTP request to the **Docker Engine REST API** served by `dockerd`. Understanding how to talk to this API directly helps you debug CLI issues, build automation, and understand what tools like Portainer, CI runners, or monitoring agents do under the hood.

---

## 1. Talking to `/var/run/docker.sock` with `curl`

On Linux, `curl` can speak HTTP directly over a Unix domain socket using the `--unix-socket` flag:

```bash
curl --unix-socket /var/run/docker.sock http://localhost/_ping
```

The hostname `localhost` is only a placeholder required by HTTP/1.1; the connection actually goes straight to `/var/run/docker.sock`.

A healthy daemon responds with:

```text
OK
```

---

## 2. Exploring Key Engine API Endpoints

The Engine API exposes JSON endpoints for every Docker resource:

| Endpoint | Purpose | Equivalent CLI |
| :--- | :--- | :--- |
| `/_ping` | Health check (`OK`) | — |
| `/version` | Engine, Go, OS, and API versions | `docker version` |
| `/info` | System-wide engine info | `docker info` |
| `/containers/json` | List running containers (`?all=true` for all) | `docker ps` |
| `/images/json` | List local images | `docker images` |

Because the responses are JSON, pairing `curl` with `jq` makes inspection clean and scriptable:

```bash
curl -s --unix-socket /var/run/docker.sock http://localhost/version | jq '{ApiVersion, MinAPIVersion, Version}'
```

---

## 3. API Versioning

Docker Engine API endpoints can be prefixed with a version (for example, `http://localhost/v1.45/containers/json`) to guarantee backward-compatible schemas for older clients. Calling an unversioned path like `http://localhost/version` uses the daemon's default API version.

---

## Lab Tasks

### Task 1: Query Docker Engine API (`dkr-query-docker-engine-api`)

1. Start the lab:

   ```bash
   tld start dkr-query-docker-engine-api
   ```

2. Send an HTTP request to the `/_ping` endpoint over `/var/run/docker.sock` using `curl --unix-socket`.
3. Save the response to `$HOME/docker-arch/api_ping.txt`.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Inspect Engine API version (`dkr-inspect-engine-api-version`)

1. Start the lab:

   ```bash
   tld start dkr-inspect-engine-api-version
   ```

2. Query `http://localhost/version` over `/var/run/docker.sock` and parse `ApiVersion` and `MinAPIVersion`.
3. Write both values to `$HOME/docker-arch/api_versions.txt` in `key=value` format:
   ```text
   ApiVersion=<api-version>
   MinAPIVersion=<min-api-version>
   ```
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 3: List containers through the API (`dkr-list-containers-through-api`)

1. Start the lab:

   ```bash
   tld start dkr-list-containers-through-api
   ```

2. A container named `api-inspect-target` is running. Query `http://localhost/containers/json` over `/var/run/docker.sock` and use `jq` to find the container whose `Names` array contains `"/api-inspect-target"`.
3. Extract its full container `Id` and save it to `$HOME/docker-arch/api_container_id.txt`.
4. Validate your solution:

   ```bash
   tld check
   ```

