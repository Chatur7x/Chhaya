# Android acceptance preflight safety fix

Date: 2026-12-07. Scope: acceptance test launcher only; no application, account or device state changed.

## Problem and change

`run_android_acceptance.ps1` previously inspected the acceptance package without an explicit Android user. An existing package in Private Space or a work profile could therefore be missed. The launcher now enumerates Android users and inspects the exact acceptance package with `pm list packages --user <id> -u <package>` for every returned user before building or running Flutter.

The extracted `android_acceptance_preflight.ps1` helper fails closed on enumeration/inspection command errors, empty or unrecognized user output, duplicate/overflow user IDs, unexpected package output and an existing exact package in any user. Prefix matches alone do not falsely identify another package. The launcher signature, cached-APK validation, `--no-uninstall`, environment restoration and build behavior are preserved.

## Verification

`scripts/test_android_acceptance_preflight.ps1`: 11 isolated cases passed. The fake command verifies only expected read-only inspection calls occur. Cases cover owner and Private Space collisions, no collision, command failures, malformed/error output with success exit status, empty/duplicate/overflow user lists, and prefix-match behavior. No real adb, Flutter, filesystem account data or phone is accessed by the test.

The PowerShell parser reported no syntax errors in the launcher, helper or test script. No new dependency was added.

## Limits

This prevents a known preflight blind spot; it is not a full proof against installation/teardown races. Real-device package-list format and full build/test success were not exercised. No existing package was uninstalled or cleared. Lost account recovery is unaffected.
