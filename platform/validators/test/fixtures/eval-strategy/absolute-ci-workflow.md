---
runner: inspect-ai
runnerVersion: "0.3.57"
ciWorkflow: /etc/passwd
gatesOn:
  - pull-request
  - scheduled
---

# Absolute ciWorkflow

Expect exit 1: must be repository-relative.
