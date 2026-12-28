---
runner: inspect-ai
runnerVersion: "0.3.57"
ciWorkflow: .github/workflows/evals.yml
gatesOn:
  - pull-request
  - scheduled
---

# Valid eval-gate declaration

All four required fields, pinned version. Expect exit 0 in `--scan-file` mode.
