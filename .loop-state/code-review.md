# Internal code review — 2026-12-07

What this change does: the Android acceptance launcher now checks every enumerated Android user before using a test package. The native PQ workflow verifies its actual source/binary paths and rejects empty, skipped or failed ML-DSA test reports. These are engineering safeguards, not a release or security certification.

## Reviewed slices

| Slice | Internal review result | Evidence and limit |
|---|---|---|
| All-user Android acceptance preflight | PASS for the scoped change | Read launcher, helper, isolated tests, Gradle acceptance suffix and references. Re-ran all 11 isolated cases successfully. Owner/private-space collision, malformed listings, command failures and exact-vs-prefix matching are covered. No real device command, install, uninstall or account access was performed. |
| Native PQ test invocation/report gate | PASS for the scoped change | Read workflow, native CMake and pinned preparation script. Workspace source `build/pqc-host/lc/source/aws-lc` and binary `build/pqc-host/awslc/crypto/crypto_test` match those definitions. Shell step keeps correct data-file working directory and checks GoogleTest executed/completed cases and failure/error nodes. Native compilation and real GitHub execution were not run by this reviewer. |
| Whitespace integrity | PASS | `git diff --check -- scripts/run_android_acceptance.ps1 .github/workflows/pqc-native.yml` exited 0; CRLF normalization warnings only. |
| Pressable reduced-motion policy | PASS scoped review and QA widget execution | Read `pressable.dart`, shared `ChhayaMotion.reduced` and new `pressable_accessibility_test.dart`. The change suppresses scale motion for accessible navigation as well as disabled animations, resets the controller on release, and preserves pointer activation. QA reported both regression cases passed (2/2), distinguishing normal held-press scaling from a static accessible-navigation press. No keyboard or full accessibility certification is implied. |
| Bounded glass surface | PASS source review; QA widget execution pending | Read `glass_container.dart`, theme/palette/elevation and sole existing settings-profile caller. `ClipRRect` bounds backdrop filtering; the shadow is outside clipping, border/padding/content stay inside, and high contrast, reduced motion/accessible navigation or zero blur use an opaque no-filter card. No public API/caller change. The new widget tests inspect dark/light and high-contrast behavior. On-device readability, capture and frame timings remain required. |

No actionable introduced bug was found in these scoped changes. Their existing limits are documented: the package preflight cannot eliminate a concurrent-install race, local report fixtures do not validate cryptographic algorithms or the remote branch's workflow, and glass contrast/performance needs real composited-device evidence. The press widget's former "haptic only" reduced-motion comment was corrected to match its actual suppression of haptics.

## Phase 1 gate: NOT APPROVED

The architect's framework-retention and Flutter-tooling decisions are reasonable. The architecture deliverable is an inventory with open decisions, not an approved release architecture. The following concrete gates remain unresolved:

1. **Release source is not reconciled.** Local and public branches differ in large implementation ranges. A workflow run on another commit cannot establish the safety or functionality of this checkout. Select and reconcile an exact release source, then verify its artifacts.
2. **New-chat functionality is unavailable in the default configuration.** The current fresh-session path refuses establishment with `chhaya_pq_hybrid_v1` off. Preserve that fail-closed behavior; close the reviewed establishment/compatibility path and prove new-account first-send before claiming messaging ready.
3. **The requested maintained Signal Protocol architecture is not the existing custom composition.** A migration and compatibility decision, including platform support and existing-account preservation, remains necessary. Do not change labels or enable unreviewed PQ as a workaround.
4. **Threat-model completeness is pending.** The existing document does not yet provide the requested systematic STRIDE matrix, attack trees and executable traceability across restore, enrollment and malicious-server boundaries.

These are not new regressions introduced by the reviewed scripts/workflow. The per-slice approvals above do not close them or advance the full project to phase 2.

## Scope and outstanding evidence

Applied the available Ponytail Review workflow. Read `.loop-state/architecture-review.md`, `security-review.md`, `coder-report.md`, changed implementation and connected build definitions. No application code was edited by this reviewer.

Independent external cryptographic review, penetration testing, deployed service health, device end-to-end tests, signed artifacts, UI snapshots, native accessibility checks and performance are not established here. The all-user fixture test does not by itself authorize an existing-account device test.

Verdict: scoped engineering safeguards may proceed after remaining overall checks; production release and phase 1 sign-off remain blocked by the four gates above.

## Final ledger, CI and dependency review

- **Ledger repair: PASS.** The actual CSV diff quotes only the comma-bearing evidence cells on IDs 1 and 77. Feature text, evidence text, IDs and statuses are preserved. The new validator checks exact header/width/count, ordered unique IDs, nonempty cells and known status strings. I re-ran its actual-file validation and all six isolated regression tests: passed. It reports 54 partial, 23 implemented-but-unverified, 50 not implemented and 127 not release-verified. It explicitly states that structural validation is not acceptance evidence.
- **CI wiring: PASS source review.** The existing Ubuntu Flutter job already installs Python; new ledger validation/test commands point to the actual files. The PowerShell preflight test uses `shell: pwsh` and its fake command only. This does not invoke adb or change a device. Real GitHub execution of the revised workflow remains outstanding.
- **Backend lockfile: PASS source/dependency-tree review, runtime gate pending coordinator.** Only resolved transitive versions and integrity records changed; package.json is unchanged. Actual installed tree resolves `engine.io@6.6.13`, `socket.io-adapter@2.5.9`, `websocket-driver@0.8.3`, `websocket-extensions@0.3.0` and one deduplicated `ws@8.23.1`. `npm ls` exited 0 with no invalid/extraneous-resolution finding. Parent ranges permit the updated versions, including faye-websocket's `websocket-driver >=0.5.1`; Node 24 exceeds their engine minimums. The coordinator reports clean `npm ci --include=dev --ignore-scripts` and zero npm advisories; final backend test/audit runs are being collected there and were not duplicated by this reviewer.
- **Safety scope:** no protocol flag, key, account data, persisted messaging format or release version was changed by these reviewed fixes. Existing generated/native build changes remain outside the intended patch.

No actionable introduced defect was found in these additional changes. Zero npm advisories does not certify Flutter/native dependencies or prove that no exploitable vulnerability exists. Product release gates remain open.
