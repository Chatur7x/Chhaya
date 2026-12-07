# Phase 1 architecture review

Date: 2026-12-07. Role: architect. Reviewed checkout: `codex/release-reliability`, `e261575`. This is an internal source assessment; no device, runtime, performance or independent cryptographic sign-off is implied.

## Decision: retain Flutter and the existing backend

Retain Flutter/Riverpod for Android, iOS and Windows; Node/Express with PostgreSQL and authenticated WebSockets for the backend. Preserve SQLCipher and existing platform key wrapping. A React Native/SwiftUI/Compose rewrite would discard tested account, persistence and messaging work without addressing the actual release blockers.

The prompt's Storybook, Detox, axe-core and web-only checks need explicit Flutter equivalents: a Flutter component gallery, widget/semantics tests, integration_test, native platform accessibility inspection and device frame timings. Do not report those web tools as executed against this native UI. Reconsider individual tools only for a real web surface.

Use licensed typography and icons: system Apple typography on Apple platforms where permitted; existing licensed bundled fonts elsewhere. A cross-platform package must not redistribute SF Pro or SF Symbols merely because the design prompt requests them. Preserve Chhaya identity while implementing translucent surfaces, readable grouped bubbles, receipt affordances and accessible motion.

Keep a single-service deployment initially. Kubernetes, Terraform and a new shared service layer are not prerequisites for a measured small deployment. Horizontal scaling remains blocked until the in-memory WebSocket registry is replaced or constrained to documented single-instance operation.

## Verified boundaries in source

1. Flutter input -> application service -> encrypted SQLCipher transactions -> HTTPS/WSS -> PostgreSQL envelope/routing data -> receiving client -> authenticated decryption -> local transaction.
2. Recovery words -> identity/key derivation -> secure storage and platform wrapping -> database/session access. Database and secure storage are distinct transactional domains.
3. Untrusted envelopes, prekey bundles, QR approval payloads, backup files and API responses cross authentication/validation boundaries before state commits.
4. API membership enforcement trusts the server for routing. It is not independently authenticated cryptographic group membership.
5. WebRTC introduces native media capture, ICE/STUN/TURN and peer-address exposure outside the HTTP client boundary.

## Must resolve before architecture sign-off

| Gate | Concrete evidence | Required action |
|---|---|---|
| Release source identity | `git rev-list --left-right --count HEAD...origin/main` returned `130 2`; versus messaging branch `74 1` | Select and reconcile an exact release commit, preserve fixes and user data, and rerun gates on that commit. Do not conflate branches' artifacts. |
| Fresh direct-message establishment | `ratchet_message_codec.dart::_state` throws when no persisted state exists and `PqHybridV1.enabled()` is false; `pq_hybrid_v1.dart` documents removal of deterministic establishment | Prove first-send behavior for a new account/conversation in the actual release configuration. Preserve fail-closed behavior; do not restore deterministic unsafe bootstrap as a shortcut. Resolve reviewed establishment and compatibility before claiming working new-chat messaging. |
| Protocol architecture | Existing custom ratchet/PQ composition differs from the prompt's maintained Signal Protocol requirement | Write a migration/compatibility ADR and traceability matrix. Evaluate maintained platform-capable implementations and ownership. Do not relabel current composition as Signal Protocol. Do not silently turn on experimental PQ. |
| Device linking | `device_link_service.dart::consumeApproval` stores metadata and deliberately discards the returned token; device-link spec erratum says metadata-only | Integrate reviewed authenticated device sessions, distribution and revocation before claiming a linked device can message. |
| Media | Normal attachment service caps at 256 KB; new media backend is gated off by default | Complete the real encrypted client transfer path and recovery lifecycle. Backend-only chunk support does not remove the user-visible cap. |
| Threat model completeness | Existing threat-model document lists assets/boundaries/residuals but no systematic STRIDE table or attack trees | Add per-boundary spoofing, tampering, repudiation, information disclosure, denial of service and privilege escalation scenarios, mitigations, residuals and executable checks. Add concrete restore, enrollment and malicious-server attack trees. |
| Single-instance signaling | `backend/server/src/signaling.ts` uses process-local `clients`/`userClients` maps | Declare single-instance capacity/availability limits and test them; implement shared delivery before multi-instance claims. |
| Documentation truth | `architecture.md` says no public service was provisioned; `threat-model.md` mentions a free public service; several sections predate linking/PQ/media commits | Reconcile source-to-document evidence. A prior deployed service is not current health evidence. |

## Threat-model additions required

- Restore rollback: copied database, failed secure-storage writes, stale generation, restored outbox and replayed establishment must not cause key/nonce reuse or accept an old generation.
- Enrollment: photographed/replayed QR, wrong account/ephemeral key, expiry, simultaneous consumption, malicious enrolled approver, revoked session and partial local persistence.
- Metadata: server and relay observation of identity, membership, timing, sizes and addresses; WebRTC bypass of proxy/Local-only policies; no anonymity claim without traffic evidence.
- Endpoint: compromised unlocked OS remains outside guarantees; native capability probes must distinguish unavailable/unknown/software/hardware. Panic wipe cannot erase recipient or backup copies.
- Service abuse: unauthenticated WebSocket connections, large/persistent envelope history, media quotas, rate-limit database outage and single-instance reconnect storms.
- Supply chain: pinned native source provenance, reproducible release identity, signing-key custody, generated build artifacts and root licensing.

## Phase 1 acceptance

- [x] Existing stack mapped and retained with rationale.
- [x] Flutter-specific tooling adaptation recorded.
- [x] Key trust boundaries and concrete architecture blockers recorded.
- [ ] Release branch/commit reconciliation approved and verified.
- [ ] STRIDE matrix and attack trees cover actual implementation paths.
- [ ] Maintained-protocol migration/compatibility ADR closes prompt/current-code mismatch.
- [ ] Source/doc truth reconciled, especially fresh-chat bootstrap and device linking.
- [ ] Code-reviewer independently reviews this report and accepts/returns findings.

**Result: phase 1 not signed off.** This report is an actionable architecture deliverable, not a production-readiness pass. No application code, accounts, data, keys or generated files were changed.

## Scope and skills

Read `docs/architecture.md`, `docs/threat-model.md`, `docs/crypto.md`, existing decision records, PQ flag/codec portions, startup, backend configuration/signaling and linking-spec errata. The user prompt was read. No repository-local `.agents`, `.claude` or `.opencode` skill directories and no AGENTS.md were found in the prior root inventory/current relevant checks. Architecture/system-design/threat-modeling skills named by the prompt are not advertised in the available skill catalog; none was invented or claimed loaded. Root is applying the available Ponytail workflow. No code was executed or tests run by this role.
