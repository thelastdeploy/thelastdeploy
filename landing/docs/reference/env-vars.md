---
title: "Environment Variables Reference"
description: "Reference guide for all environment variables across TLD CLI, Backend, Frontend, and Docker Compose."
section: "Reference"
---

## CLI Environment Variables

These variables alter `tld` CLI runtime execution without modifying `~/.tld/config.yaml`.

| Variable | Default | Purpose |
| :--- | :--- | :--- |
| `TLD_ENV` | `prod` | Selects `prod` (`~/.tld`) or `dev` (`~/.tld-dev`, `http://localhost:9001`). |
| `TLD_API_URL` | `https://api.thelastdeploy.com` | Overrides backend API endpoint URI. |
| `TLD_CONFIG_DIR` | `~/.tld` | Custom location for configuration and workspace storage. |
| `TLD_TOKEN` | *None* | Overrides stored JWT access token for non-interactive automation. |
| `NO_COLOR` | *None* | Disables ANSI color codes in terminal output when set to any value. |

---

## Backend API Environment Variables (`web/backend`)

Used by FastAPI services in `infra/local/docker-compose.yml` and production deployments.

| Variable | Default | Purpose |
| :--- | :--- | :--- |
| `DATABASE_URL` | `postgresql+asyncpg://...` | AsyncPG PostgreSQL database connection URI. |
| `SECRET_KEY` | *Required* | Secret key used for signing and verifying JWT tokens. |
| `ACCESS_TOKEN_EXPIRE_MINUTES` | `10080` (7 days) | Validity period of issued user JWT tokens. |
| `ENVIRONMENT` | `development` | Runtime mode (`development` or `production`). |
| `ENABLE_DOCS` | `false` (in prod) | Enables `/docs` and `/redoc` OpenAPI UI when set to `true`. |
| `CORS_ORIGINS` | `http://localhost:9000,...` | Comma-separated CORS allowed origin list (supports `*.org.thelastdeploy.com`). |
| `RESEND_API_KEY` | `None` | Resend API key used for transactional emails in production. |
| `MAIL_FROM` | `The Last Deploy <noreply@thelastdeploy.com>` | Sender address for outgoing emails. |
| `SMTP_HOST` | `mailpit` (local compose) | SMTP host used in development (Mailpit). |
| `SMTP_PORT` | `1025` | SMTP port for local Mailpit server. |

---

## Web Frontend Environment Variables (`web/frontend`)

Used by the multi-tenant Next.js dashboard application.

| Variable | Default | Purpose |
| :--- | :--- | :--- |
| `NEXT_PUBLIC_API_URL` | `http://localhost:9001` | Public backend API URL accessible from browser client components. |
| `NEXT_PUBLIC_APP_DOMAIN` | `localhost:9000` | Base domain used for multi-tenant subdomain resolution and `buildOrgHandoffUrl`. |
| `PORT` | `9000` | HTTP port for Next.js web application server. |

---

## Landing Site Environment Variables (`landing`)

Used by documentation server and marketing site.

| Variable | Default | Purpose |
| :--- | :--- | :--- |
| `PORT` | `9002` | Next.js HTTP server port for documentation web app. |
