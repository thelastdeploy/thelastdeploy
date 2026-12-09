---
title: "CLI Authentication"
description: "How the OAuth2 device flow pairs your CLI agent with your TLD account."
section: "CLI"
---

The CLI agent uses the OAuth2 Device Authorization Grant (RFC 8628) to pair your local terminal with your The Last Deploy account without storing your password.

## Device Authentication Workflow

Run `tld login` in your terminal (or select **`[l] Login`** in the `tld` TUI):

```bash
tld login
```

```mermaid
sequenceDiagram
    autonumber
    actor User
    participant CLI as tld CLI Agent
    participant Web as TLD Web (/cli/verify)
    participant API as FastAPI Backend

    User->>CLI: tld login
    CLI->>API: POST /cli/device-code
    API-->>CLI: { user_code, device_code, verification_uri }
    CLI->>User: Opens /cli/verify?code=...
    User->>Web: Approves code on /cli/verify
    Web->>API: POST /cli/authorize
    loop Polling
        CLI->>API: POST /cli/token
    end
    API-->>CLI: { access_token, device_key }
    CLI->>API: GET /me & GET /organizations
    CLI->>User: Saved to ~/.tld/config.yaml & ~/.tld/device.key
```

1. The CLI opens `https://app.thelastdeploy.com/cli/verify?code=...` (or `http://localhost:9000/cli/verify` in local dev) in your browser.
2. Confirm the verification code and click **Authorize CLI**.
3. The CLI saves your `auth_token`, `username`, `active_org_type` in `~/.tld/config.yaml`, and your signing key in `~/.tld/device.key`.
4. Run `tld logout` at any time to revoke the server session and clear local credentials.
