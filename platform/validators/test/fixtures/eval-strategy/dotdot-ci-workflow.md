---
runner: inspect-ai
runnerVersion: "0.3.57"
ciWorkflow: .github/../../outside/evals.yml
gatesOn:
  - pull-request
  - scheduled
---

# ciWorkflow with a .. segment

Expect exit 1: must stay inside the repository.
