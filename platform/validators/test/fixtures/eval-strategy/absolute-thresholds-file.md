---
runner: inspect-ai
runnerVersion: "0.3.57"
ciWorkflow: .github/workflows/evals.yml
gatesOn:
  - pull-request
  - scheduled
thresholdsFile: /tmp/thresholds.md
---

# Absolute thresholdsFile

Expect exit 1 naming `thresholdsFile`.
