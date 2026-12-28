## Compose Variable Interpolation

**Variable interpolation** substitutes `${VAR}` placeholders inside `compose.yaml` when `docker compose` parses the file on the host.

> **Important distinction:** Interpolation variables used in `compose.yaml` are **not** automatically passed into containers as environment variables—a container only receives variables explicitly listed under its `environment:` or `env_file:` keys.

---

## 1. Interpolation Syntax and Defaults

| Syntax | Behavior When Unset | Behavior When Empty (`""`) |
| :--- | :--- | :--- |
| `${VAR}` | Replaced with `""` (empty) | `""` |
| `${VAR:-default}` | Uses `default` | Uses `default` |
| `${VAR-default}` | Uses `default` | Keeps `""` |
| `${VAR:?err}` | Fails with `err` | Fails with `err` |

---

## Lab Tasks

### Task 1: Use variable interpolation in Compose (`dkr-use-variable-interpolation-in-compose`)

1. Start the lab:

   ```bash
   tld start dkr-use-variable-interpolation-in-compose
   ```

2. In `$HOME/ce-labs/interp/compose.yaml`, define service `web` with `image: alpine:${ALPINE_TAG}` and `command: ["sleep", "1000"]`.
3. With `ALPINE_TAG=3.18.5` set, render the resolved Compose configuration in JSON format to `$HOME/ce-labs/interp_rendered.json`.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Configure default interpolation values (`dkr-configure-default-interpolation-values`)

1. Start the lab:

   ```bash
   tld start dkr-configure-default-interpolation-values
   ```

2. In `$HOME/ce-labs/defaults/compose.yaml`, define service `web` with `image: alpine:${ALPINE_TAG:-3.18.5}` and `ports: ["${HOST_PORT:-8093}:80"]`.
3. Without setting `ALPINE_TAG` or `HOST_PORT`, render the resolved JSON to `$HOME/ce-labs/defaults_rendered.json`.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 3: Investigate unset Compose variables (`dkr-investigate-unset-compose-variables`)

1. Start the lab:

   ```bash
   tld start dkr-investigate-unset-compose-variables
   ```

2. `$HOME/ce-labs/unset/compose.yaml` uses `${MUST_SET:?MUST_SET is required}` and `${UNSET_VAR}`.
3. Test rendering `$HOME/ce-labs/unset/compose.yaml` without `MUST_SET`, and then with `MUST_SET=ok`, to observe how each syntax behaves when unset.
4. Record your findings in `$HOME/ce-labs/unset_report.txt`:
   ```text
   required_syntax_fails_when_unset=<yes|no>
   optional_unset_empty=<yes|no>
   ```
5. Validate your solution:

   ```bash
   tld check
   ```

