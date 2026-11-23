# n8n Development Environment - Daily Commands

## Commands

```bash
# First time only
cp .env.dev.sample .env.dev

# Dev
make dev-up
make dev-down
make dev-logs
make dev-export

# Prod (reads PROD_ENV_PATH; override if needed)
make prod-deploy
make prod-import
make prod-deploy PROD_ENV_PATH=.env.prod
```

## Make Targets

| Target        | Description                                          |
| ------------- | ---------------------------------------------------- |
| `dev-up`      | Start the development stack                          |
| `dev-down`    | Stop the development stack                           |
| `dev-logs`    | Follow development logs                              |
| `dev-export`  | Export dev workflows to `local-files/workflows`      |
| `prod-deploy` | Deploy the production stack (uses `PROD_ENV_PATH`)   |
| `prod-import` | Deploy, then import workflows into production        |

## Access Services

- [n8n Editor](http://localhost:5678)

## Production Domains

Production domains are driven by environment variables (same structure, new root
domain). Set these in the production `.env` file:

```bash
N8N_DOMAIN=n8n.your-domain.com
WEBHOOK_DOMAIN=webhook.your-domain.com
```

`N8N_HOST`, `N8N_EDITOR_BASE_URL`, and `WEBHOOK_URL` are derived from these
values, and Caddy uses them to serve HTTPS automatically.

## DNS Requirements

Point both domains at the production server and keep ports `80` and `443` open
so Caddy can issue Let's Encrypt certificates:

| Record | Name                    | Value             |
| ------ | ----------------------- | ----------------- |
| A/AAAA | `n8n.<root-domain>`     | production server |
| A/AAAA | `webhook.<root-domain>` | production server |

## First-Time Setup

1. Copy the sample env files and fill in the values:
   ```bash
   cp .env.dev.sample .env.dev
   cp .env.prod.sample .env.prod
   ```
2. Create the A/AAAA DNS records listed above.
3. Start development:
   ```bash
   make dev-up
   ```
4. Deploy production. `prod-deploy` reads `PROD_ENV_PATH` (default
   `/home/dev-tech/n8n-production-secrets/.env`), not `./.env`. Either place the
   file at that path or override it:
   ```bash
   make prod-deploy PROD_ENV_PATH=.env.prod
   ```
