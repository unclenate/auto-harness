---
runner: inspect-ai
runnerVersion: latest
ciWorkflow: .github/workflows/evals.yml
gatesOn:
  - pull-request
  - scheduled
---

# runnerVersion: latest

Not a pin. Expect exit 1 naming `runnerVersion`.
