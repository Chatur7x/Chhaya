# DevOps infrastructure check — 2026-12-07

Role: devops-engineer. Checkout: `codex/release-reliability`, starting commit `e261575`. This is local testing evidence, not a production deployment or security sign-off.

## Actual execution

| Check | Result |
|---|---|
| Docker Desktop engine | Operational after the coordinator's non-destructive start; server version `29.6.2` |
| Container inventory | Existing Chhaya API and Compose PostgreSQL containers were stopped; unrelated project containers left untouched |
| Disposable database identity | Before starting, inspected `chhaya-verification-postgres`: image `postgres:16-alpine`, `POSTGRES_DB=chhaya_test`, `POSTGRES_USER=chhaya`, host binding `127.0.0.1:55432 -> 5432`, PostgreSQL data volume |
| Start test PostgreSQL | `docker start chhaya-verification-postgres` succeeded; no container creation/removal, volume deletion or production service restart |
| Readiness | Immediate `pg_isready` reported startup rejection; subsequent check reported accepting connections. Readiness is the later actual observation, not assumed from container start |
| Database query | `SELECT current_database(), current_user, version()` returned `chhaya_test`, `chhaya`, PostgreSQL `16.15` |
| Schema inventory | Read-only public table inventory succeeded; `schema_migrations` count was `16` before QA migrations/tests |
| Test coordination | Dedicated loopback DSN supplied to QA. The known disposable fixture password was checked internally without dumping container environment or secret values |
| TLS material | `certs/fullchain.pem` and `certs/privkey.pem` do not exist locally. Existing nginx Compose service is not a verified HTTPS deployment |
| Public Render health | Coordinator recorded a 45-second timeout this run. No successful deployed health/HTTPS/WSS evidence was established by this role |

No user account packages, application databases, signing keys, credential stores, production volumes or unrelated project services were changed. The only runtime change was starting the pre-existing, identity-checked disposable PostgreSQL container. QA test outcomes belong in `qa-report.md`; readiness alone does not imply those tests passed.

## Source-backed infrastructure assessment

- The backend Dockerfile has a Node 24 multi-stage build, production dependency installation and non-root `USER node`. Compose additionally specifies a read-only application filesystem, temporary `/tmp`, dropped capabilities, no-new-privileges, database readiness dependencies and a 20-second stop grace period.
- `/health` queries PostgreSQL. Shutdown handling drains HTTP/WebSockets/database with a bounded force-close path. These implementations need actual staging smoke and rollback evidence before deployment approval.
- Render Blueprint is free-only, with generated secret and database service linkage. No paid resources were requested, created or enabled. The checked-in free-tier expiry record is 2026-11-27, already past; current remote resource state is unverified. Do not infer successful operation from the Blueprint or historic deployment prose.
- Nginx enables TLS 1.2 and 1.3, rather than the prompt's TLS-1.3-only mandate; it has no client-certificate/mTLS configuration. Certificate pinning and mTLS must be reconciled with mobile provisioning, certificate rotation and recoverability, not enabled without a migration plan.
- The application exposes `/metrics` without authentication in `index.ts`. The checked-in nginx proxy blocks it, but Render directly serves the application rather than that nginx configuration. Before publishing metrics-bearing deployments, enforce protection at the application or verified hosting edge; the nginx deny rule alone does not protect direct Render access.
- Push credentials/registration, TURN service and native background ringing are absent as working deployed dependencies. No background-call claim is justified.
- `PREKEYS_ENABLED` and `MEDIA_TRANSFER_ENABLED` default false. The free Blueprint does not opt into them. A backend build cannot establish live prekey or larger-media availability; enabling them requires their separate protocol/client gates.
- Call signaling uses process-local maps. Keep any initial deployment explicitly single-instance; no multi-instance or autoscaling reliability claim is supported. Kubernetes/Terraform would not resolve this application constraint and were not added.
- Existing database backup/isolated restore tooling and CI are present. No fresh production backup, off-host encrypted retention, production restore, incident response exercise or staging rollback was executed here.
- Root licensing, project-wide resolved SBOM, release signing custody, maintained secret/rotation policy, alerts and operational ownership remain incomplete or unverified. Backend SBOM generation alone does not close the Flutter/native supply-chain gate.

## Gate result

**Local Docker and disposable PostgreSQL readiness: PASS.**

**Phase 6 staging deploy + smoke + rollback: NOT PASSED.** No staging application deployment, HTTPS/WSS smoke, deployment rollback, external monitoring/alert delivery or production recovery test was performed. No production-readiness or independent-review claim is made.

Next smallest verifiable work: QA runs backend integration against only the known disposable database; preserve exact test results and skips. Then build an isolated application staging instance from the chosen reconciled release commit, verify authenticated API/WSS and failure recovery, and execute a rollback/restore drill without touching existing account installations. Remote production gates remain separate from this local test infrastructure.

## Skills and limits

Read the available Render Docker skill and actual Dockerfiles, Compose, Blueprint, nginx, backend config/startup and hosting runbooks. No remote Render changes or new hosting claims were made. No cloud console, secret contents, physical-device state, app UI, native push or independent cryptographic review was inspected by this role. No workflows or application source were edited.
