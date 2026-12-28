---
runner: inspect-ai
runnerVersion: "0.3.57"
ciWorkflow: .github/workflows/evals.yml
gatesOn:
  - pull-request
  - scheduled
thresholdsFile: docs/testing/grader-thresholds.md
---

# Valid declaration with thresholdsFile

The optional field is present and well-shaped. Expect exit 0.
