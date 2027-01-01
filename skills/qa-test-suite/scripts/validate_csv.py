"""Check the bundled BrowserStack CSV layout without third-party packages."""

import argparse
import csv
import sys

HEADERS = (
    "Test Case ID",
    "Title",
    "State",
    "Owner",
    "Priority",
    "Type of Test Case",
    "Automation Status",
    "Description",
    "Preconditions",
    "Template Type",
    "Template Name",
    "Steps",
    "Steps: Additional Data",
    "Expected Result",
    "Issues",
    "Tags",
    "Related Ticket",
    "Execution Scope",
    "Area",
    "DB Validation",
    "Tester",
    "Notes",
    "Attachments",
    "Created At",
    "Created By",
    "Last Updated At",
    "Last Updated By",
    "Project Name",
    "Test Case URL",
    "AI Prompt",
)


def validate(path):
    errors = []
    with open(path, encoding="utf-8-sig", newline="") as stream:
        rows = csv.reader(stream, strict=True)
        if next(rows, None) != list(HEADERS):
            return ["Expected the exact 30 BrowserStack headers in order"]
        count = 0
        for count, row in enumerate(rows, start=1):
            if len(row) != len(HEADERS):
                errors.append(f"Case {count} has {len(row)} fields, expected {len(HEADERS)}")
                continue
            case = dict(zip(HEADERS, row))
            if not case["Title"].strip():
                errors.append(f"Case {count} needs a title")
            if case["Priority"] not in {"High", "Medium", "Low"}:
                errors.append(f"Case {count} has an invalid priority")
        if not count:
            errors.append("No test cases found")
    return errors


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("csv_file")
    args = parser.parse_args()
    try:
        errors = validate(args.csv_file)
    except (csv.Error, OSError, UnicodeError) as exc:
        parser.error(str(exc))
    if errors:
        sys.exit("\n".join(errors))
    print("CSV headers, record widths, titles and priorities passed.")
