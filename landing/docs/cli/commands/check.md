---
title: "tld check"
description: "Run automated solution assertion checks against your active lab."
section: "CLI"
---

`tld check` runs the lab's `validator.sh` script inside the active lab container (tracked in `~/.tld/state.json`) to evaluate your solution.

## Usage

```bash
tld check
```

## Behavior

* Executes `validator.sh` inside the running lab container.
* Formats step assertion outputs with `[ok]` and `[fail]` indicators.
* If all assertions pass (`[ok] PASSED`), signs the completion payload with `~/.tld/device.key` (HMAC) and posts it to `POST /results` to credit your account with XP in the active workspace.
* If any assertion fails (`[fail] FAILED`), outputs the failing check details without crediting XP.

## Flags

* `-h, --help`: Display command usage help.
