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

## Workflow
1) Author migrations/policies locally; validate against a Supabase dev project.
2) Export versioned artifacts; have `intellex-api` and `intellex-orchestrator` pull/apply them pre-deploy.
3) Run policy/migration checks in CI to block breaking changes.

## Next actions
- Move existing `supabase/rls_edge_policies.sql` from `intellex-api` into `supabase/policies/`.
- Add migration versioning and a validation script (against Supabase dev).
- Wire CI to publish artifacts for downstream repos and `start-dev.sh` to consume them.
