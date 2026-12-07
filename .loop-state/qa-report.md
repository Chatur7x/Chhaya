# QA verification — 2026-12-07

Role: QA engineer. Current checkout: `codex/release-reliability` based on `e261575`, with the current loop's working-tree changes. Internal local evidence only; no physical-device installation, uninstall, storage clearing or real-account operation was performed.

## Executed checks

| Check | Result | Evidence class |
|---|---|---|
| `python scripts/verify_app_branding.py` | PASS: source avatar, 5 Android launcher icons, 19 iOS catalog icons and app labels | Static asset check, not rendered-device review |
| `python -m unittest discover -s scripts -p test_database_ops.py -v` | PASS: 5 tests | Unit tests with disposable files and mocked container operations; not a live restore drill |
| `npm test`, `NODE_ENV=test`, no `DATABASE_URL` | 62 total: 22 PASS, 40 SKIP, 0 FAIL | Backend tests; skipped database cases were not claimed passed |
| `npm test`, `NODE_ENV=test`, verified dedicated loopback `chhaya_test` database on port 55432 | PASS: 62 tests, 0 SKIP, 0 FAIL, approximately 30.6 seconds | Actual local PostgreSQL/API tests plus unit fixtures |
| `test/unit/ui/apple_motion_test.dart` | PASS: 5 tests | Flutter widget/unit tests |
| `test/unit/ui/pressable_accessibility_test.dart` | PASS: 2 tests | New normal/reduced-accessibility press behavior regression tests |
| `test/unit/ui/glass_accessibility_test.dart` | PASS: 2 tests | Light/dark frosted surface and high-contrast opaque fallback widget tests |
| `test/unit/` entire Flutter unit/widget suite | PASS: 479 passed, 1 skipped, 0 failures; terminal exit 0 at 09:38 elapsed | Local host Flutter tests, including 1,000,000-message ratchet fuzz test |

The backend database was identified and started by the DevOps role as a dedicated test container (`postgres:16-alpine`, database `chhaya_test`, loopback-only mapping). Only that test database was supplied to the destructive fixture cleanup routines. The suite completed before any second backend test run; no production or account database was used. Tests initialize additive migrations and create/clean synthetic fixture accounts. This suite covers API authentication, isolation/revocation, device enrollment rejection/concurrency, media backend validation/chunk/token/GC behavior, prekey upload/pop/rate limiting, migration behavior and signaling. It does not establish complete Flutter client or deployed service acceptance.

## Flutter tooling execution

An initial direct Flutter-snapshot attempt by the coordinator had stalled. The following invocation successfully ran the two widget files sequentially:

```powershell
$env:CI='true'
$env:FLUTTER_SUPPRESS_ANALYTICS='true'
& D:\flutter\bin\cache\dart-sdk\bin\dart.exe D:\flutter\bin\cache\flutter_tools.snapshot --no-version-check --suppress-analytics test --no-pub test/unit/ui/apple_motion_test.dart
& D:\flutter\bin\cache\dart-sdk\bin\dart.exe D:\flutter\bin\cache\flutter_tools.snapshot --no-version-check --suppress-analytics test --no-pub test/unit/ui/pressable_accessibility_test.dart
```

This demonstrates a viable invocation, not a diagnosed root cause for the earlier startup stall. Flutter's local cache reports 3.47.7 / Dart 3.13.5, whereas the inspected CI configuration pins Flutter 3.47.1. Reproducible release evidence must use an agreed toolchain. Root owns the analysis run and reports its result separately; this role did not duplicate it.

After the targeted UI checks, the same invocation ran `test/unit/` to terminal completion (not restarted). Final output was `09:38 +479 ~1: All tests passed!`, exit 0. The one skip was `native provider path (unavailable on this host) AWS-LC ML-KEM round trip when provider is present` in `pqxdh_v2_test.dart`; Windows has no native AWS-LC provider in this configuration. The ratchet fuzz test completed all 1,000,000 synthetic messages, including direction changes, delayed delivery, message-key matching and key/nonce uniqueness checks. Its 250k/500k/750k/1M heartbeats were delivered together near completion, so absence of early output was not treated as a hang or failure. This is not a device, backend interoperability, live PQ or independent protocol-security result.

## Fresh-conversation release blocker

`lib/services/messaging/ratchet_message_codec.dart::_prepareSession` throws `StateError('No messaging session for this conversation')` when no saved session exists and `PqHybridV1.enabled()` is false. The production flag is default OFF. Existing codec tests install `FakePrekeyServer.wireInto()` in setup; passing fake-PQ tests do not prove the normal release configuration can establish a new conversation. The coordinator/architect must resolve a reviewed establishment and migration path; turning on experimental PQ or restoring deterministic unsafe bootstrap is not an acceptable test shortcut.

## Gates not established by this work

- The full Flutter unit suite and its existing 1M ratchet fuzz test ran as recorded above. No service load/battery campaign or all-127-feature end-to-end run was performed by this role.
- No physical Pixel, second phone, iOS or Windows application acceptance was run.
- No public Render service, HTTPS/TURN/push or production backup/restore evidence was created.
- No independent crypto audit, penetration test, Semgrep/CodeQL run or fresh dependency advisory result was produced by this role.
- Media tests establish the backend only; the normal client retains its 256 KB cap.
- Device enrollment tests do not establish linked-device messaging; the consume token remains unused by the application API path.
- The PQ native workflow was changed by another role; its local fixtures do not establish a successful Ubuntu/native run.

Verdict: the listed local checks pass. The product-wide release gate remains open, and this is not a production-ready or independent-security sign-off.
