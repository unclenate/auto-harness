---
runner: inspect-ai
runnerVersion: "0.3.57"
ciWorkflow: .github/workflows/evals.yml
gatesOn:
  - pull-request
  - scheduled
thresholdsFile: ../thresholds.md
---

# thresholdsFile with a .. segment

Expect exit 1 naming `thresholdsFile`.
