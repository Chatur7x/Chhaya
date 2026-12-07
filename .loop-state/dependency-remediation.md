# Backend dependency remediation — 2026-12-07

The fresh production npm audit reported four affected packages (three high, one critical). The coordinator inspected the npm audit and GitHub advisory records, then applied compatible lockfile fixes with `npm audit fix --omit=dev`. No major-version force update or package.json change was used.

Updated resolved versions: engine.io 6.6.13; socket.io-adapter 2.5.9; websocket-driver 0.8.3; ws 8.23.1. Verify final lockfile for authoritative versions.

`npm ci --include=dev --ignore-scripts` succeeded (337 packages added), testing a clean install of the resolved lockfile without running dependency lifecycle scripts. Fresh production audit afterward reports zero known advisories. This is a registry scan at this time, not proof that the dependencies have no vulnerabilities or that all transitive code is exercised.

Before/after machine-readable reports: backend-dependency-audit.json, backend-dependency-audit-after.json. Final backend lint and 62-test isolated PostgreSQL run are pending at this report creation; their terminal result must be appended before calling this slice passed.

Official advisory references: https://github.com/advisories/GHSA-37g9-w4hg-h9qr (ws), https://github.com/advisories/GHSA-v775-f652-7rv6 (engine.io), https://github.com/advisories/GHSA-c4gv-fww2-jp3r (websocket-driver). Other advisories and exact ranges remain in the before report.

Flutter/native dependencies, complete SBOM, license closure, static code scans, external review and deployment remain separate unpassed gates. No protocol flag, account data or public deployment was changed.

## Final verification

After the clean install, backend `npm run lint` passed and `npm test` passed all 62 tests with zero failures, skips or cancellations against the verified disposable loopback PostgreSQL database (24.46 seconds). Fresh `npm audit --omit=dev --json` exited 0 with zero reported advisories. No deployment was performed.
