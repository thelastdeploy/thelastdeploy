---
title: "Good First Issues & Curriculum Authoring"
description: "Finding beginner-friendly issues and authoring v2 curriculum modules and labs."
section: "Contributing"
---

## Finding Good First Issues

Browse open issues on GitHub using these labels:

* `good first issue`: Scoped tasks ideal for first-time contributors.
* `help wanted`: Areas where community contributions are actively needed.
* `documentation`: Auditing and improving guides under `landing/docs/` or root docs.
* `testing`: Adding platform test coverage under `tests/backend/`, `tests/frontend/`, `tests/landing/`, or `tests/cli/`.
* `ux`: Improving the learner experience across the web dashboard and CLI.

### Claiming an Issue

* **One assignee per issue:** Comment on the issue with a brief plan and wait for a maintainer to assign it to you before opening a PR.
* **Focus on high-signal improvements:** Prioritize learner experience, bug fixes, documentation accuracy, security hardening, and test coverage over unsolicited major features or trivial single-line edits.

## Authoring a Curriculum Module & Lab (v2)

In TLD v2, curriculum lives in **PostgreSQL** rather than static YAML directories. Authors with the `content.publish` permission in an organization workspace can create or edit modules either through the web **Curriculum Builder** or locally via `tld pull` and `tld publish`.

### Directory Structure (`tld pull` / `tld publish`)

```text
<module-id>/
├── module.json
└── sections/
    └── <section-id>/
        ├── content.md                  # Teaching content shown to learners
        └── labs/
            └── <lab-id>/               # e.g. dkr-fix-broken-container-network
                ├── lab.json            # Lab metadata, difficulty, XP, & hints
                ├── README.md           # Hands-on instructions for the learner
                └── validator.sh        # Automated validation script
```

### Local Authoring Workflow

1. Pull an existing module from your active workspace (or scaffold a new directory matching the structure above):
   ```bash
   tld pull <module-id>
   ```
2. Edit `module.json`, section `content.md`, and lab files (`lab.json`, `README.md`, `validator.sh`).
3. Follow lab ID naming conventions: use the track prefix (`lnx-`, `dkr-`, `git-`, `k8s-`) and kebab-case (for example, `dkr-fix-broken-dockerfile`).
4. Test your `validator.sh` against both a failing state and a passing solution using `tld check`.
5. Publish your updated module back to the workspace:
   ```bash
   tld publish ./<module-id>
   ```

See [Coding Standards](/docs/contributing/coding-standards) for `validator.sh` conventions and [Development Setup](/docs/contributing/setup) to run the local stack.