#!/usr/bin/env node
"use strict";

const fs = require("fs");
const path = require("path");

const SKILL_SPEC = {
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
};

function buildTemplate() {
  const tpl = {};
  for (const item of SKILL_SPEC.inputsRequired) {
    tpl[item.field] = "";
  }
  return tpl;
}

function validateInput(payload) {
  const present = [];
  const missing = [];
  for (const item of SKILL_SPEC.inputsRequired) {
    const val = payload[item.field];
    if (val === undefined || val === null || String(val).trim() === "") missing.push(item.field);
    else present.push(item.field);
  }
  const total = SKILL_SPEC.inputsRequired.length;
  const score = total > 0 ? Math.round((present.length / total) * 1000) / 10 : 100;
  return { slug: SKILL_SPEC.slug, ready: missing.length === 0, readinessPercent: score, presentFields: present, missingFields: missing };
}

function main() {
  const args = process.argv.slice(2);
  const tplIdx = args.indexOf("--template");
  if (tplIdx !== -1 && args[tplIdx + 1]) {
    const target = path.resolve(args[tplIdx + 1]);
    fs.writeFileSync(target, JSON.stringify(buildTemplate(), null, 2) + "\n", "utf8");
    console.log("Created template:", target);
    return;
  }
  const valIdx = args.indexOf("--validate");
  if (valIdx !== -1 && args[valIdx + 1]) {
    const result = validateInput(JSON.parse(fs.readFileSync(path.resolve(args[valIdx + 1]), "utf8")));
    console.log(JSON.stringify(result, null, 2));
    if (!result.ready) process.exitCode = 2;
    return;
  }
  if (args.includes("--checklist")) {
    SKILL_SPEC.checklist.forEach((item, i) => console.log(`${i + 1}. [ ] ${item}`));
    return;
  }
  console.log(JSON.stringify({
    id: SKILL_SPEC.id,
    slug: SKILL_SPEC.slug,
    title: SKILL_SPEC.title,
    category: SKILL_SPEC.category,
    requiredFields: SKILL_SPEC.inputsRequired.map((x) => x.field),
  }, null, 2));
}

if (require.main === module) {
  main();
}

module.exports = { SKILL_SPEC, buildTemplate, validateInput };
