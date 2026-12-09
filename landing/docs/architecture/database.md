---
title: "Database Schema & Models"
description: "Entity Relationship Diagram, composite multi-tenant keys, RBAC tables, and relations in PostgreSQL 16."
section: "Architecture"
---

TLD uses PostgreSQL 16 as its primary datastore. Database models are organized under `web/backend/app/models/` using SQLAlchemy 2.0 Mapped columns and managed with Alembic migrations.

## Database Schema Diagram

```mermaid
erDiagram
    organizations ||--o{ organization_memberships : "has"
    users ||--o{ organization_memberships : "belongs to"
    roles ||--o{ organization_memberships : "assigned"
    users ||--o{ platform_user_permissions : "granted"
    users ||--o{ cli_device_auths : "pairs"
    organizations ||--o{ modules : "owns"
    modules ||--o{ sections : "contains"
    sections ||--o{ labs : "contains"
    labs ||--o{ lab_progress : "records"
    cohorts ||--o{ cohort_enrollment_requests : "receives"

    organizations {
        int id PK
        string slug UK
        string name
        string type
    }
    users {
        int id PK
        string username UK
        string email UK
        int xp
        int streak_days
    }
    organization_memberships {
        int id PK
        int user_id FK
        int organization_id FK
        int role_id FK
    }
    modules {
        string id PK
        int owner_organization_id PK
        string title
        string topic
        string difficulty
    }
    sections {
        string id PK
        int owner_organization_id PK
        string module_id FK
        string title
        int order
    }
    labs {
        string id PK
        int owner_organization_id PK
        string module_id FK
        string section_id FK
        string title
        int xp
    }
    lab_progress {
        int id PK
        int user_id FK
        string lab_id FK
        int organization_id FK
        int xp_awarded
    }
```

## Key Schema Patterns

### 1. Composite Multi-Tenant Primary Keys (`modules`, `sections`, `labs`)
* **`modules`**, **`sections`**, and **`labs`** use a composite primary key `(id, owner_organization_id)`.
* This guarantees strict tenant isolation while allowing different organizations to author or customize modules, sections, and labs that share the same slug ID.

### 2. Organizations & Single-Role RBAC
* **`organizations`**: Stores `id`, `slug` (e.g., `tld`, `apex-univ`), `name`, and `type` (`platform` or `organization`).
* **`organization_memberships`**: Links a `user_id` and `organization_id` to a single `role_id` (referencing `roles` and its associated permission set).
* **`platform_user_permissions`**: Stores fine-grained platform-level permissions (e.g., `content.publish`) for platform users outside standard org-scoped roles.

### 3. Cohorts & Enrollment Requests
* **`cohort_enrollment_requests`**: Tracks learner requests to join organization cohorts (`pending`, `approved`, `rejected`), reviewed by authorized org admins/instructors.

### 4. Progress & CLI Device Auth
* **`cli_device_auths`**: Stores `device_code`, `user_code`, `user_id`, `status`, and `expires_at` for `tld login`.
* **`lab_progress` & `section_progress`**: Track verified lab completions (via `POST /results`) and reading section completions scoped by user and organization.
