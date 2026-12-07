"""Compare a Lean StatementTypes JSONL export with the source audit fingerprints."""

import argparse
import hashlib
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def digest(value):
    return hashlib.sha256(value.encode("utf-8")).hexdigest()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("export", type=Path, help="output of lake env lean tools/StatementTypes.lean")
    arguments = parser.parse_args()
    reference = json.loads((ROOT / "evidence" / "declarations.json").read_text(encoding="utf-8"))
    data = arguments.export.read_bytes()
    encoding = "utf-16" if data.startswith((b"\xff\xfe", b"\xfe\xff")) else "utf-8-sig"
    records = [json.loads(line) for line in data.decode(encoding).splitlines() if line.strip()]
    actual = {row["name"]: row for row in records}
    expected = {row["name"]: row for row in reference["declarations"]}
    if len(actual) != len(records) or actual.keys() != expected.keys():
        raise SystemExit("Missing, additional or duplicate declarations")
    for name, row in expected.items():
        fields = {"name", "type"} | ({"body"} if "body_sha256" in row else set())
        if set(actual[name]) != fields:
            raise SystemExit(f"Unexpected serialization fields for {name}")
        for field in fields - {"name"}:
            if digest(actual[name][field]) != row[field + "_sha256"]:
                raise SystemExit(f"Fingerprint mismatch for {name}, field {field}")
    audited = sum(row["in_original_audit"] for row in expected.values())
    definitions = sum("body_sha256" in row for row in expected.values())
    print(f"Matched {len(records)} declaration types including all {audited} original audit entries and {definitions} definition bodies.")


if __name__ == "__main__":
    main()
