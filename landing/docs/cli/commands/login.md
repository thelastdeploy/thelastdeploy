---
title: "tld login"
description: "Authenticate the CLI agent using device code authorization."
section: "CLI"
---

`tld login` pairs your terminal CLI agent with your TLD account without requiring you to enter password credentials in the command line. You can also trigger login from the interactive TUI (`[l] Login`).

## Usage

```bash
tld login
```

## How It Works

1. The CLI calls `POST /cli/device-code` to request a device code and an 8-character user code from the TLD backend API.
2. The CLI prints the user code and attempts to open your default browser to the verification page (`/cli/verify?code=<USER_CODE>`).
3. The CLI polls `POST /cli/token` in the background while waiting for authorization.
4. Once you click **Authorize CLI** in the browser (`POST /cli/authorize`), the server returns an `access_token`, `device_key`, `username`, and your active organization metadata.
5. The CLI writes the device key to `~/.tld/device.key` (`0600` permissions) and updates `~/.tld/config.yaml`.

## Configuration Stored

When login succeeds, `~/.tld/config.yaml` is updated with:

```yaml
environment: prod
api_base_url: https://api.thelastdeploy.com
device_key_path: ~/.tld/device.key
auth_token: eyJhbGciOiJIUzI1Ni...
username: shreyansh
active_org: tld
active_org_type: platform
```

## Flags

* `-h, --help`: Display command usage help.
