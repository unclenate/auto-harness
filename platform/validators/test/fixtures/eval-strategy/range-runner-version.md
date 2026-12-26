---
runner: inspect-ai
runnerVersion: "^1.2.0"
ciWorkflow: .github/workflows/evals.yml
gatesOn:
  - pull-request
  - scheduled
---

# runnerVersion is a range

Not a pin. Expect exit 1 naming `runnerVersion`.
