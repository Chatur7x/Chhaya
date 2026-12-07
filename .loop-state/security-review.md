# Security engineering review — 2026-12-07

Scope: current `codex/release-reliability` checkout, the user-supplied loop prompt, native-provider build pipeline, security policy, threat model, and recorded protocol findings. This is an internal engineering review, not an independent cryptographic audit or penetration test.

## Change made

`.github/workflows/pqc-native.yml` now resolves the AWS-LC source and native test binary from the workspace root, checks both exist, runs ML-DSA ACVP signature-verification tests from the pinned source directory, and verifies the generated GoogleTest XML. An empty filter result, skipped tests, failures, or errors cannot silently pass this gate.

The current local workflow already used `build/pqc-host/lc/source/aws-lc`, consistent with `packages/chhaya_pqc/native/CMakeLists.txt` and `tool/prepare.py`. The previously inspected remote failure used a different, stale source path. This change does not reconcile remote branches or claim that their pipeline is fixed until the reviewed version runs there.

## Verification actually run

- Parsed the workflow with PyYAML 6.0.3.
- Asserted the source and binary paths match the local CMake cache and subdirectory definitions.
- Executed the exact embedded Python XML gate against four disposable report fixtures: executed success accepted; zero tests, skipped test, and failed test rejected.
- `git diff --check -- .github/workflows/pqc-native.yml` passed.
- No native AWS-LC compilation or Ubuntu GitHub workflow was executed in this slice. The XML fixtures validate the report gate, not the cryptographic implementation.

## Open release gates

1. **Protocol review and integration:** normal messaging uses the existing custom classical composition. Experimental v2 PQ establishment/recovery and reseed work is not independently reviewed. `chhaya_pq_hybrid_v1` remains default-off. Recorded restoration state/echo-order residuals R1/R2/R3 and delayed-reseed findings in `docs/version-15-status.md` require resolution and adversarial tests before enabling it.
2. **No Signal interoperability claim:** helper and ratchet names do not establish the prompt's Signal Protocol implementation or interoperability. A reviewed migration design is needed; changing key/session formats in this slice would risk existing data.
3. **Transport hardening:** the inspected API/network code has no certificate-pinning or mTLS implementation. HTTPS defaults are not evidence of TLS-1.3-only enforcement. Pin rotation, outage recovery and device acceptance must accompany any pinning change.
4. **Supply-chain coverage:** backend CI runs npm audit and emits a backend production SBOM. No Semgrep/CodeQL gate was found in the inspected workflows. Flutter/native dependency and license closure remain open; root `LICENSE` is two bytes. No fresh dependency vulnerability scan was run in this slice, so zero exploitable vulnerabilities cannot be claimed.
5. **Independent review:** no commissioned external protocol audit or penetration-test evidence was found. Internal agent review cannot satisfy that gate. No security certification, anonymity guarantee or “military-grade” protection claim is made.
6. **Operational/platform evidence:** signing-key custody, real multi-device acceptance, monitored deployment, native platform matrix and recovery drills remain separate gates. A green native primitive workflow would not satisfy them.

## Claims and safety

No system is “100% non-hackable” or “absolutely non-traceable.” Security depends on the threat model, implementation, deployment and endpoint state; residual risks remain. No protocol flags, account keys, user data, dependency versions or deployed resources were changed. No secrets were read or logged.

Slice verdict: workflow report-gate checks pass locally; native/CI and production security gates remain unverified. Continue implementation and verification, but do not mark the product production-ready from this artifact.
