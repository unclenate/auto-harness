---
runner: inspect-ai
ciWorkflow: .github/workflows/evals.yml
gatesOn:
  - pull-request
  - scheduled
---

# Missing runnerVersion

Expect exit 1 naming `runnerVersion`.
