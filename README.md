# Intellex Infra

Supabase migrations/RLS, IaC, and environment bootstrapping consumed by the API and orchestrator.

## Scope
- Versioned Supabase migrations, policies, and seed data.
- IaC for shared cloud resources (Supabase config, queues, networking, secrets).
- Local dev bootstrap scripts and env templates.
- Artifacts/services that downstream repos pull in CI/CD before deploying.

## Repo layout (proposed)
- `supabase/migrations/` — SQL migrations (ddl/data) with versioning.
- `supabase/policies/` — RLS/policy bundles (e.g., current `rls_edge_policies.sql`).
- `supabase/seed/` — seed data and fixtures.
- `iac/` — Terraform/Pulumi stacks for shared resources.
- `scripts/` — apply/validate helpers, CI hooks.
- `env/` — example env files and secret template docs.

## Scripts
- `scripts/validate_policies.sh` — dry-run validation for Supabase migrations/policies (requires supabase CLI and SUPABASE_DB_URL or SUPABASE_PROJECT_ID).
- `scripts/apply_policies.sh` — apply migrations/policies to a target project (requires supabase CLI and SUPABASE_DB_URL or SUPABASE_PROJECT_ID).

## CI / Release Flow
- **PR validation**: `.github/workflows/validate-supabase.yml` runs `scripts/validate_policies.sh` as a dry-run against the dev Supabase project.
  - Required secret: `SUPABASE_DEV_DB_URL` (service-role DB URL).
- **Prod apply**: `.github/workflows/apply-supabase.yml` is manual (`workflow_dispatch`) and applies migrations/policies to prod.
  - Required secret: `SUPABASE_PROD_DB_URL` (service-role DB URL).
  - Uses a GitHub environment named `production` for approval gates if configured.

## Workflow
1) Author migrations/policies locally; validate against a Supabase dev project.
2) Export versioned artifacts; have `intellex-api` and `intellex-orchestrator` pull/apply them pre-deploy.
3) Run policy/migration checks in CI to block breaking changes.

## Next actions
- Add migration versioning and a validation script (against Supabase dev).
- Wire CI to publish artifacts for downstream repos and `start-dev.sh` to consume them.
