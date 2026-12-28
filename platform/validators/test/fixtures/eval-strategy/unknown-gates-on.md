---
runner: inspect-ai
runnerVersion: "0.3.57"
ciWorkflow: .github/workflows/evals.yml
gatesOn:
  - pull-request
  - on-demand
---

# Unknown gatesOn value

Expect exit 1 naming `gatesOn[1]` and listing the allowed events.
