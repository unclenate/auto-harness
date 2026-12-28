---
runner: inspect-ai
runnerVersion: "*"
ciWorkflow: .github/workflows/evals.yml
gatesOn:
  - pull-request
  - scheduled
---

# runnerVersion: *

Not a pin. Expect exit 1 naming `runnerVersion`.
