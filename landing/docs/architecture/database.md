---
title: "Database Schema & Models"
description: "Entity relationships, composite multi-tenant keys, RBAC tables, and curriculum storage in PostgreSQL 16."
section: "Architecture"
---

TLD stores its data, including curriculum, in PostgreSQL 16. Models live in `web/backend/app/models/` and schema changes are managed with Alembic migrations.

## Core Schema Diagram

Solid lines are foreign keys. Dashed lines are references held by ID in a JSONB array or string column, with no foreign key. Only key columns are shown.

```mermaid
erDiagram
    organizations ||--o{ organization_memberships : has
    users ||--o{ organization_memberships : joins
    roles ||--o{ organization_memberships : assigned
    organizations ||--o{ roles : defines
    roles ||--o{ role_permissions : grants
    permissions ||--o{ role_permissions : "included in"
    users ||--o{ user_sessions : opens
    users |o--o{ cli_device_auths : authorizes
    organizations ||--o{ modules : owns
    organizations ||--o{ sections : owns
    organizations ||--o{ labs : owns
    modules }o..o{ sections : lists
    sections }o..o{ labs : lists
    organization_memberships ||--o{ lab_progress : records
    organization_memberships ||--o{ section_progress : records
    organizations ||--o{ learning_paths : has
    organizations ||--o{ cohorts : has
    learning_paths }o..o{ modules : lists
    cohorts }o..o{ learning_paths : lists
    cohorts ||--o{ cohort_memberships : has
    organization_memberships ||--o{ cohort_memberships : enrolled
    cohorts ||--o{ cohort_enrollment_requests : receives

    organizations {
        int id PK
        string slug UK
        string type
        string status
        jsonb domains
    }
    users {
        int id PK
        string username UK
        string email UK
    }
    organization_memberships {
        int id PK
        int organization_id FK
        int user_id FK
        int role_id FK
        string status
        bigint total_xp
        bigint unverified_xp
    }
    modules {
        string id PK
        int owner_organization_id PK
        string status
        jsonb sections
    }
    sections {
        string id PK
        int owner_organization_id PK
        text content
        jsonb labs
    }
    labs {
        string id PK
        int owner_organization_id PK
        string environment_profile
        text validator_script
        string validator_hash
    }
    lab_progress {
        int id PK
        int organization_membership_id FK
        string lab_id
        int xp_awarded
    }
```

## Key Schema Patterns

### 1. Composite Multi-Tenant Keys
`modules`, `sections`, and `labs` use the primary key `(id, owner_organization_id)`, so organizations can own content with the same ID without colliding. A module's `sections` array and a section's `labs` array define membership and order.

### 2. Organizations and RBAC
* **`organizations`**: `type` is `platform`, `university`, `company`, or `other`. Only one `platform` organization can exist.
* **`organization_memberships`**: Links a row in `users` to an organization with a single `role_id`.
* **`platform_permissions`** and **`platform_user_permissions`**: Platform-wide permissions, separate from organization roles.

### 3. Cohorts and Learning Paths
`cohort_memberships` and `cohort_enrollment_requests` use composite foreign keys that include `organization_id`, so a membership cannot be attached to another organization's cohort.

### 4. Progress and XP
`lab_progress` and `section_progress` are unique per membership and item, so progress is tracked separately in each workspace. XP totals are stored on the membership.

### 5. Sessions and Device Authorization
* **`user_sessions`**: Web and CLI sessions, with a hashed session token, `device_key`, expiry, and revocation time.
* **`cli_device_auths`**: Device and user codes, status, and expiry for `tld login`.

### Other Tables
`organization_settings`, `organization_invitations`, `organization_access_requests`, `cohort_invites`, and `audit_logs`.