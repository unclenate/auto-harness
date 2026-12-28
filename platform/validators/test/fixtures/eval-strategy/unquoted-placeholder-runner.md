---
runner: [[EVAL_RUNNER]]
runnerVersion: "0.3.57"
ciWorkflow: .github/workflows/evals.yml
gatesOn:
  - pull-request
  - scheduled
---

# Unfilled runner placeholder, unquoted

YAML reads the token as a nested list. Expect exit 1 naming `runner` as a placeholder.
