#!/usr/bin/env python3
"""Python runner and input validator for tst-legacy-code-characterization."""

import argparse
import json
import sys
from pathlib import Path
from typing import Any, Dict, List

SKILL_SPEC: Dict[str, Any] = json.loads(r"""{
  "id": "110",
  "slug": "tst-legacy-code-characterization",
  "title": "Writing Characterization Tests Before Refactoring Legacy Systems",
  "description": "Safely wraps untested legacy code in characterization tests (golden-master / approval tests) to lock down actual current behavior before refactoring or extracting seams.",
  "category": "Testing, Debugging & Quality",
  "language": "en",
  "nd30Compliant": false,
  "inputsRequired": [
    {
      "field": "Legacy Target",
      "detail": "File path, function/class name, and call sites of the legacy component."
    },
    {
      "field": "Input Matrix",
      "detail": "Representative real-world inputs, feature flags, and boundary combinations."
    },
    {
      "field": "Side-Effect Seams",
      "detail": "Global singletons, static DB calls, clocks, or file writes that block in-process testing."
    },
    {
      "field": "Known Quirks",
      "detail": "Suspected bugs or edge behaviors that callers may currently depend on."
    }
  ],
  "workflowSteps": [
    {
      "stepTitle": "Map Inputs, Outputs, and Hidden Side Effects",
      "actions": [
        "Inspect the legacy code and its callers to list all inputs, global reads, DB/network calls, and return/mutation outputs.",
        "Identify the minimal seam needed to invoke the unit in a test harness without altering logic."
      ]
    },
    {
      "stepTitle": "Create a Probe Test to Observe Actual Behavior",
      "actions": [
        "Write a test calling the legacy code with representative inputs and assert a dummy sentinel value or log the output.",
        "Record the actual observed output (including exceptions and side effects) as the golden-master expectation."
      ]
    },
    {
      "stepTitle": "Expand to a Combinatorial Input Matrix",
      "actions": [
        "Cover all branches, null/empty cases, legacy flags, and boundary values across a parameterized matrix.",
        "Verify with line/branch coverage that every critical path in the legacy block is exercised."
      ]
    },
    {
      "stepTitle": "Flag Accidental Quirks Separately",
      "actions": [
        "Add clear comments on tests that lock in surprising or buggy legacy behavior (`// Characterization: current prod returns 0 here`).",
        "Confirm with stakeholders before changing any characterized behavior in a later PR."
      ]
    },
    {
      "stepTitle": "Refactor Safely Behind the Safety Net",
      "actions": [
        "Perform incremental refactors while keeping all characterization tests green.",
        "Replace coarse golden-master tests with focused unit tests once the new modular boundaries are stable."
      ]
    }
  ],
  "rules": [
    "Preserve-First Rule: Separate 'characterize + refactor' commits from 'behavior change' commits.",
    "Minimal-Seam Rule: Use automated IDE/AST-safe extractions (Extract Method, Parameterize) when breaking dependencies.",
    "Coverage Gate: Aim for high branch coverage on the target legacy block before starting structural edits."
  ],
  "pitfalls": [
    "Assuming legacy behavior is a bug and 'fixing' it mid-refactor, silently breaking downstream callers that depended on it.",
    "Rewriting a legacy module from scratch without characterization tests, missing dozens of undocumented edge cases.",
    "Over-mocking global state in a way that skips executing the real legacy branching logic."
  ],
  "checklist": [
    "Characterization test suite capturing actual current outputs across branches.",
    "Documented list of any surprising legacy behaviors observed.",
    "Branch coverage report confirming the target legacy code is covered.",
    "Safe refactoring completed with all characterization tests passing."
  ]
}""")


def build_template() -> Dict[str, str]:
    """Create starter JSON keyed by every required field."""
    return {item["field"]: "" for item in SKILL_SPEC["inputsRequired"]}


def validate_payload(payload: Dict[str, Any]) -> Dict[str, Any]:
    """Validate input JSON against required fields."""
    missing: List[str] = []
    present: List[str] = []
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        val = payload.get(field)
        if val is None or (isinstance(val, str) and not val.strip()):
            missing.append(field)
        else:
            present.append(field)
    total = len(SKILL_SPEC["inputsRequired"])
    score = round((len(present) / total) * 100, 1) if total else 100.0
    return {
        "skill": SKILL_SPEC["slug"],
        "ready": len(missing) == 0,
        "readinessPercent": score,
        "presentFields": present,
        "missingFields": missing,
    }


def render_runbook(payload: Dict[str, Any]) -> str:
    """Render structured Markdown runbook from supplied inputs."""
    lines = [
        f"# Runbook: [{SKILL_SPEC['id']}] {SKILL_SPEC['title']}",
        f"- Category: {SKILL_SPEC['category']}",
        "",
        "## Provided Inputs",
    ]
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        lines.append(f"- **{field}**: {payload.get(field, '<missing>')}")
    lines.append("")
    lines.append("## Workflow Steps")
    for idx, step in enumerate(SKILL_SPEC["workflowSteps"], start=1):
        lines.append(f"{idx}. **{step['stepTitle']}**")
        for act in step["actions"]:
            lines.append(f"   - {act}")
    lines.append("")
    lines.append("## Checklist")
    for chk in SKILL_SPEC["checklist"]:
        lines.append(f"- [ ] {chk}")
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description=f"Runner for {SKILL_SPEC['slug']}")
    parser.add_argument("--info", action="store_true")
    parser.add_argument("--checklist", action="store_true")
    parser.add_argument("--template", metavar="FILE")
    parser.add_argument("--validate", metavar="FILE")
    parser.add_argument("--runbook", metavar="FILE")
    args = parser.parse_args()

    if args.template:
        out_path = Path(args.template)
        out_path.write_text(json.dumps(build_template(), indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        print(f"Wrote starter input template to {out_path}")
        return 0
    if args.validate:
        data = json.loads(Path(args.validate).read_text(encoding="utf-8"))
        report = validate_payload(data)
        print(json.dumps(report, indent=2, ensure_ascii=False))
        return 0 if report["ready"] else 2
    if args.runbook:
        data = json.loads(Path(args.runbook).read_text(encoding="utf-8"))
        print(render_runbook(data))
        return 0
    if args.checklist:
        for idx, chk in enumerate(SKILL_SPEC["checklist"], start=1):
            print(f"{idx}. [ ] {chk}")
        return 0

    print(json.dumps({
        "id": SKILL_SPEC["id"],
        "slug": SKILL_SPEC["slug"],
        "title": SKILL_SPEC["title"],
        "category": SKILL_SPEC["category"],
        "requiredInputCount": len(SKILL_SPEC["inputsRequired"]),
        "workflowStepCount": len(SKILL_SPEC["workflowSteps"]),
    }, indent=2, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
