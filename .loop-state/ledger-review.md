# Feature ledger repair and structural gate

Date: 2026-12-07. Role: general. Skills: Ponytail.

## Exact defect and correction

Python's standard CSV reader found 127 feature rows, but feature 1 had nine fields and feature 77 had eleven instead of the expected eight. Unquoted commas split feature 1's current-run evidence and feature 77's assessment evidence. As a result, ordinary CSV readers assigned evidence text to status columns or discarded trailing evidence.

Only those two lines were repaired with CSV quoting. The original evidence text, original feature IDs, all implementation classifications and every release status were preserved. Comparison against `git show HEAD:docs/feature-verification-127.csv`, joining only the two provably spilled fields, established exact logical-cell equality. No feature was reclassified or marked verified.

## Added gate

`scripts/verify_feature_ledger.py` uses only the Python standard library. It rejects wrong headers, field counts, missing or duplicate/reordered IDs, empty evidence and unknown status values. It checks exactly 127 rows in original ID order. The gate validates structure, not whether any feature works or deserves its current status.

`scripts/test_verify_feature_ledger.py` covers correct comma-containing evidence, an extra unquoted field, a missing row, duplicate IDs, unknown status in either status column and missing evidence. This gate is executable locally; wiring it into CI remains a coordinator decision outside this slice's ownership.

## Verification

- `python scripts/verify_feature_ledger.py`: PASS, 127 ordered rows, eight columns.
- `python -m unittest discover -s scripts -p test_verify_feature_ledger.py -v`: PASS, six tests.
- Logical-cell conservation against committed source after repairing the two field splits: PASS.
- `git diff --numstat -- docs/feature-verification-127.csv`: two lines added, two removed.
- Scoped `git diff --check`: PASS (line-ending normalization warnings only).

Recorded categories remain 23 implemented but unverified, 54 partially implemented and 50 not implemented. All 127 release statuses remain `NOT RELEASE VERIFIED`.

No application, account, protocol, credential, generated file or deployment was changed. No device/end-to-end acceptance was performed in this slice.
