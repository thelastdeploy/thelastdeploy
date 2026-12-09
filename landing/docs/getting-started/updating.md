---
title: "Updating TLD"
description: "How to update the CLI agent and refresh synced workspace content."
section: "Getting Started"
---

## Updating the CLI Agent

To update your local binary to the latest release:

```bash
# Update to latest stable release
tld update

# Update to latest bleeding-edge pre-release build
tld update --edge

# Check if an update is available without installing
tld update --check

# Target a specific version
tld update --version v2.0.0
```

> [!NOTE]
> If installed globally under `/usr/local/bin`, run with elevated privileges: `sudo tld update`.

Alternatively, re-run the installation script:

```bash
curl -fsSL https://install.thelastdeploy.com | sh
```

Verify the updated version:

```bash
tld version
```

## Refreshing Synced Workspace Content

To fetch the latest module and lab bundle for your active organization workspace:

```bash
tld sync --all
```

Synced bundles are stored per workspace under `~/.tld/workspaces/<org-slug>/challenges/` and use ETag caching so unchanged workspaces skip redundant downloads.
