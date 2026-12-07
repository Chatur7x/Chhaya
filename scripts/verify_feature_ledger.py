#!/usr/bin/env python3
"""Validate ledger structure; this does not establish feature acceptance."""

import csv
import sys
from collections import Counter
from pathlib import Path


HEADER = [
    "id", "feature", "requirement", "register_evidence", "release_status",
    "current_run", "implementation_status", "assessment_evidence",
]
IMPLEMENTATION_STATUSES = {
    "implemented but unverified", "partially implemented", "not implemented",
}
RELEASE_STATUSES = {"NOT RELEASE VERIFIED", "RELEASE VERIFIED"}
LEDGER = Path(__file__).resolve().parents[1] / "docs/feature-verification-127.csv"


def validate(path: Path) -> list[dict[str, str]]:
    with path.open(newline="", encoding="utf-8-sig") as source:
        rows = list(csv.reader(source, strict=True))
    if not rows or rows[0] != HEADER:
        raise ValueError("Ledger must have the expected eight-column header")
    if len(rows) != 128:
        raise ValueError("Ledger must contain exactly 127 feature rows")
    for expected_id, row in enumerate(rows[1:], 1):
        if len(row) != len(HEADER):
            raise ValueError(f"Feature {expected_id}: expected eight fields, got {len(row)}")
        if row[0] != str(expected_id):
            raise ValueError(f"Feature IDs must be unique and ordered 1–127; expected {expected_id}")
        if any(not cell.strip() for cell in row):
            raise ValueError(f"Feature {expected_id}: empty field")
        if row[6] not in IMPLEMENTATION_STATUSES:
            raise ValueError(f"Feature {expected_id}: unknown implementation status")
        if row[4] not in RELEASE_STATUSES:
            raise ValueError(f"Feature {expected_id}: unknown release status")
    return [dict(zip(HEADER, row)) for row in rows[1:]]


def main() -> int:
    try:
        rows = validate(LEDGER)
    except (ValueError, OSError, csv.Error) as error:
        print(f"Feature ledger validation failed: {error}", file=sys.stderr)
        return 1
    print("Valid structure: 127 ordered features, eight fields each")
    for field in ("implementation_status", "release_status"):
        print(f"{field}: {dict(Counter(row[field] for row in rows))}")
    print("Structural validation is not release verification.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
