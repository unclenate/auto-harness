---
runner: inspect-ai
runnerVersion: "0.3.57"
ciWorkflow: .github/workflows/evals.yml
gatesOn: pull-request
---

# gatesOn is not a list

Expect exit 1: must be a list.
