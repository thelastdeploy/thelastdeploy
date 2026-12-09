---
title: "REST API Endpoint Reference"
description: "HTTP endpoints exposed by the TLD FastAPI backend service."
section: "Reference"
---

## Overview

The TLD Backend service exposes REST endpoints for CLI device authentication, `.tar.gz` workspace bundle sync, signed lab result submission, curriculum authoring, and multi-tenant organization management.

* **Production Base URL:** `https://api.thelastdeploy.com`
* **Local Dev Base URL:** `http://localhost:9001`

---

## CLI Device Authentication (`/cli/*`)

### Initiate Device Authorization Flow
```http
POST /cli/device-code
```
Initiates terminal device pairing. Returns a `device_code`, `user_code`, and verification URL (`/cli/verify?code=...`).

### Authorize Device Code (Web)
```http
POST /cli/authorize
```
Called by the authenticated web UI when the user clicks **Authorize CLI** on `/cli/verify`.

### Exchange Device Code for Token
```http
POST /cli/token
```
Polled by `tld login` while waiting for browser confirmation. When authorized, returns `access_token`, `device_key`, `username`, and active organization metadata (`active_org`, `active_org_type`).

---

## Workspace Bundle Sync (`/cli/sync/bundle`)

### Download Active Workspace Bundle
```http
GET /cli/sync/bundle
```
Streams a compressed `.tar.gz` archive containing all modules, sections, labs, `README.md`, and `validator.sh` scripts visible in the caller's active workspace.

* **Headers:** `Authorization: Bearer <access_token>`, optional `If-None-Match: "<etag>"`
* **Responses:**
  * `200 OK`: Compressed `.tar.gz` bundle with `ETag` header.
  * `304 Not Modified`: Workspace content has not changed since the cached `ETag`.

---

## Curriculum & Authoring (`/modules`, `/builder`)

### List Modules & Export for Editing
```http
GET /modules
GET /modules/{id}
GET /modules/{id}/export
```
* `GET /modules` & `GET /modules/{id}` return curriculum visible in the active organization context.
* `GET /modules/{id}/export` exports a module bundle for `tld pull <module-id>` (requires `content.publish` permission; disabled in `platform` orgs).

### Publish or Update a Module
```http
POST /builder/modules
```
Creates or updates a module, its sections, and its labs from `tld publish <dir>` or the web Curriculum Builder. Requires `content.publish` permission in the active workspace.

---

## Validation & Signed Results (`/results`)

### Submit Solution Verification
```http
POST /results
```
Submits completion payloads from `tld check` to credit XP in the active workspace.

* **Security & Rate Limiting:** Requires a valid `Authorization: Bearer <access_token>` header **and** a mandatory HMAC-SHA256 signature generated with `~/.tld/device.key`. Rate-limited per user/IP.

---

## Organizations & Onboarding (`/organizations`, `/onboarding/*`)

### Workspace & Membership Management
```http
GET /organizations
POST /organizations
GET /organizations/{slug}/members
```
Lists available workspaces for `tld workspace` and the web workspace switcher, creates organizations, and manages single-role RBAC memberships.

### Onboarding & Invitations
```http
POST /onboarding/verify-email
POST /onboarding/accept-invite
```
Handles email verification, organization onboarding, and invitation acceptance flows.
