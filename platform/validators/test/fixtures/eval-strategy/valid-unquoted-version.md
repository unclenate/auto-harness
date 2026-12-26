---
runner: inspect-ai
runnerVersion: 1.4
ciWorkflow: .github/workflows/evals.yml
gatesOn:
  - pull-request
  - scheduled
---

# Unquoted numeric version

YAML reads 1.4 as a number; it is still a pin. Expect exit 0.
