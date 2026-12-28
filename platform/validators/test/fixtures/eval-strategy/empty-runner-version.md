---
runner: inspect-ai
runnerVersion: ""
ciWorkflow: .github/workflows/evals.yml
gatesOn:
  - pull-request
  - scheduled
---

# Empty runnerVersion

Expect exit 1 naming `runnerVersion`.
