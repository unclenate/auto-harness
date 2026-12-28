<!--
Copyright 2026 Nate DiNiro <UncleNate@gmail.com>
SPDX-License-Identifier: MIT OR Apache-2.0
Part of auto-harness — see LICENSE-MIT and LICENSE-APACHE at repository root.
-->

# Transport-Adapter Contract

A **transport adapter** is the swappable seam that carries
[control-loop](control-loop-contract.md) messages to and from a given agent.
The control-loop contract defines *what* a message is (its seven types and
envelope); this contract defines *how* one moves — one shape, reused across
vendors (Claude `SendMessage`, a file poll, a future CLI bridge), so the control
semantics never have to be redefined per transport.

## Operations

Every adapter implements exactly four operations:

| Operation | Signature | Behavior |
|---|---|---|
| `poll` | `poll(agent_id) → [messages]` | Read and return pending inbound messages for `agent_id`, **oldest first**. |
| `post` | `post(message) → None` | Write an outbound message to its recipient's inbox (`message.to`). |
| `ack` | `ack(agent_id, message_id) → None` | Mark a polled message consumed so a later `poll` no longer returns it. Matches the exact `message_id` (the envelope `id`), never a filename fragment. |
| `capabilities` | `capabilities(agent_id) → {types, modes}` | Declare which message types and transport modes the adapter supports. |

## Canonical file store

The reference transport is a local directory tree — one JSON file per message:

```text
.coordination/bus/
  <agent_id>/
    inbox/                 # messages addressed TO this agent
      <ts>-<id>-<type>.json
      .acked/              # consumed messages (audit trail; ack MOVES here, never deletes)
    outbox/                # messages this agent produced FOR remote peers
      <ts>-<id>-<type>.json
      .sent/               # bridged-out messages (durable dispatcher log)
```

- **One message per file**, named `<ts>-<id>-<type>.json` (the sort key is the
  filename, which is why `poll` returns oldest-first by `ts`).
- **Atomic write:** write `<name>.tmp`, then `os.replace` it to `<name>.json`.
  A partial file is never observable by a concurrent `poll`.
- **`ack` moves, never deletes:** a consumed inbox file is moved to
  `inbox/.acked/`, preserving an audit trail.
- **Runtime, not governed.** `.coordination/` is ephemeral runtime state
  (gitignored); the governed artifacts are the two contracts under
  `docs/coordination/`.

## permissionScope mirroring

An adapter MUST NOT `post` a message whose dispatched action would exceed its
own declared permission scope. The store root's permission set is the **ceiling**
for what may be posted into it — mirroring the `tier_ceiling` rule at the
transport layer: a transport can narrow reach, never widen it.

## Poll vs drive

Two interaction shapes:

- **Poll** — the agent asks for its own inbound mail on its own cadence. This is
  the reference loop's default and the v1 shape.
- **Drive** — an orchestrator writes to an agent's inbox and pings it to look.

Both use the same four operations; they differ only in who initiates the read.
v1 reference uses poll.

## Non-native (local-CLI) adapters

The native adapter bridges a Claude session that **polls its own inbox and runs a session**. A **local
CLI** agent (Codex, Copilot, Grok, …) is a different shape: a **headless process invoked *per dispatch***,
not a long-lived poller. A non-native adapter therefore runs a **runner** that, per pending dispatch:
posts `ack` → applies `tier_ceiling` (caps-never-grants) → invokes the CLI **headlessly with the task as
a single un-shell-interpreted argument** (`shell=False`; the task is untrusted data, never executed by the
runner) → posts `done{result}` on success or `block{reason}` on failure (success is judged on output,
not on exit status alone — constraint 4 below) → `ack`s the dispatch out of the inbox. **A dispatch whose effective tier is ≥4 is auto-blocked** (the human gate), never invoked. The
argv builder is a **defense-in-depth second gate**: it refuses to construct any Tier ≥4 or sandbox-bypass
command, so even a mis-capped dispatch cannot become a full-access CLI spawn. The gate also closes the
**argv layer**: the untrusted `task` is bound so it can never separate into its own flag token (codex
after a `--` end-of-options separator; grok/copilot as one `=`-joined value). Without this, a leading-dash
task (`--dangerously-bypass-approvals-and-sandbox`) parses as an *option* and re-opens the sandbox beneath
the tier check, which inspects only the tier number — never the task string.

Four constraints every non-native adapter MUST honor (1–3 verified against real CLIs, OPP-0060; the third
archetype in 1, the correction in 2, and constraint 4 added under OPP-0064 from vendor documentation):

1. **Vendor headless modes are asymmetric on trust tier — declare the gap, never silently over-permit.**
   A vendor's headless flags do not map uniformly onto the six trust tiers. Codex maps ~1:1 (`-s
   read-only` / `-s workspace-write`). **Copilot's non-interactive mode *forces* broad tool permission
   (`--allow-all-tools`) — there is no true read-only headless tier.** An adapter that cannot honor a
   `tier_ceiling` (here, a read-only cap) MUST **declare the gap via `capabilities`** — the same rule the
   "Degraded modes" section below states for a missing message type — and the consumer runs such an
   adapter only at a deliberately low `local_tier` in a scoped working directory. Silently accepting a
   read-only dispatch on a CLI that will auto-approve every tool is a caps-never-grants violation at the
   transport layer. The reference goes one step further and **refuses to construct** such a dispatch: its
   argv builder declares a per-CLI minimum tier (`CLI_MIN_TIER`, copilot ≥ 2) and raises below it, so the
   floor is enforced in code rather than resting on the operator's `local_tier` choice alone.

   That gives three headless permission archetypes so far. The first two come from OPP-0060's probe of
   the real CLIs; the third is read from vendor documentation only, and no adapter for it is shipped:

   | Archetype | CLI | What sets headless permission | Source, date read |
   |---|---|---|---|
   | Sandbox-tiered | Codex | A sandbox flag that maps ~1:1 onto tiers (`-s read-only` / `-s workspace-write`). | The CLI's own `--help`, 2026-08-31 (OPP-0060); not re-read since. |
   | Forced-broad | Copilot | Non-interactive mode forces `--allow-all-tools`; no read-only headless tier. | The CLI's own `--help`, 2026-08-31 (OPP-0060); not re-read since. |
   | Mode-and-policy with soft-deny | Antigravity CLI (`agy`) | An execution mode (`--mode`: `accept-edits`, `auto`, or `plan`; with no `agentMode` setting, `agy -p` runs in `auto` where that mode is available and in `default` otherwise) plus `permissions.allow` rules in the user's settings file; `--dangerously-skip-permissions` approves every tool call. A tool action that needs approval it cannot obtain headlessly is **soft-denied**: the run continues, exits `0`, and prints a notice to `stderr`. | Vendor documentation, read 2026-12-26: [headless mode][agy-headless] (default mode, soft-deny, allow rules, skip flag) and [CLI reference][agy-reference] (`--mode` values). No live run. |

   The third differs from the other two in what the adapter can rely on. Reach is not fixed by one flag:
   it depends on the mode, on settings that live outside the argv, and on whether `auto` is available
   at all (it requires the terminal sandbox and is not offered to business or enterprise accounts —
   [CLI reference][agy-reference], read 2026-12-26). The settings matter most: besides allow rules, the
   same page documents a `toolPermission` preset whose `always-proceed` value "runs commands, web
   requests, and MCP tools without prompting unless an ask or deny rule matches", and a `--settings` flag
   that overrides settings for one session. A settings file can therefore grant broad reach that an argv
   gate never sees; the page also says deny rules apply in every mode, which is the one lever that only
   narrows. An open report in the vendor's tracker says headless mode ignores allow rules (issue 548 in
   `google-antigravity/antigravity-cli`; open when its state was read from the GitHub API on 2026-12-26;
   the thread was not re-read), so the allow-rule lever is documented, not confirmed. And a refused step
   does not fail the run, which is why constraint 4 exists.
   **Unverified without a live run:** whether `plan` mode is read-only when headless (the reference page
   describes it only as researching and outlining steps before writing code — [CLI reference][agy-reference],
   read 2026-12-26); whether any mode can be mapped onto a trust tier the way Codex's sandbox flag can;
   and how the untrusted task is safely bound in the argv. Until those are settled, an adapter for this
   archetype would have to declare the gap via `capabilities`, as for forced-broad.
2. **Reach is bounded by the vendor's headless surface.** No headless CLI → no adapter (a tool that runs
   only inside an editor has nothing for a runner to invoke). Cross-vendor reach is a function of what
   each vendor exposes headlessly, not of the contract; the contract governs the *shape* of
   participation, not its *availability*. A headless surface is necessary, not sufficient, and "has none"
   is a dated fact: the reference README named Antigravity as that case, and its vendor now documents a
   headless mode (`agy -p` / `--print` — [headless mode][agy-headless], read 2026-12-26). No adapter for it is shipped
   here, for two reasons: the invocation has not been exercised in a live run, and the vendor also
   offers an Agent Client Protocol stdio server (`agy acp` — [CLI reference][agy-reference], read
   2026-12-26), which may be a better route than a per-dispatch process. That page describes the
   server as existing "so ACP editors can run Antigravity CLI", so the tool is the agent side and
   something must act as the client. This repository's [`agents/acp`](../../platform/agents/acp/README.md)
   binding describes a governance proxy between a client and an agent and ships no client, so whether
   that route is usable from here is not established.
3. **Model / account selection is operator configuration, not adapter logic.** Pass the model per-call
   (e.g. Codex `-c model=…`), never bake it into the adapter, and let an account/model failure surface as
   a **`block`** (never swallowed). A restricted account rejecting a model is an operator-environment
   condition the adapter reports honestly — not an adapter defect.
4. **Judge success on output, not on exit status — and bound every run.** Exit code `0` says the process
   ended; it does not say the task was done. Two different cases sit behind that, and they need different
   checks.
   *Nothing came back.* A runner MUST post `done` only when the run exited `0` **and** returned a result.
   Exit `0` with empty or whitespace-only output is a `block` whose `reason` says so, and a `block` never
   carries an empty `reason`. Vendors do not promise this case cannot happen: Antigravity's documentation
   says "A run that fails to produce a response exits non-zero" ([headless mode][agy-headless], read
   2026-12-26), but the same tool's issue tracker carried a report of exit `0` with empty output when
   piped, since closed (issue 408 in `google-antigravity/antigravity-cli`; state read from the GitHub API
   2026-12-26). The check costs one line and does not depend on which is true this month.
   *Something came back, but a step was refused.* This is the case exit status cannot show at all. In
   Antigravity's headless mode a tool action that needs approval it cannot obtain is **soft-denied**: "the
   run continues, exits `0`, and prints a notice to `stderr`" (same page, same date). Such a run can still
   print a response (inferred from that sentence, not observed in a live run), so non-empty output is
   necessary, not sufficient. The only signal the page documents for a soft-deny is the `stderr` notice,
   so an adapter for a CLI with this behaviour SHOULD capture `stderr` and treat a permission notice as a
   reason to `block`. The page also documents a `status` field in the `--output-format json` envelope, but
   defines `SUCCESS` only as a run that "completed and produced a response"; it does not say a soft-denied
   run reports anything else, so `status` is not a soft-deny check.
   *Bound every run.* Every invocation MUST carry a time limit set by the adapter, never left to the
   vendor's default, which may be none (`--print-timeout` defaults to `0s`, meaning no limit — same page,
   same date). A run that hits the limit is a `block`; an invoker must turn its timeout into a failing
   result and not let it escape as an exception, or the runner posts nothing.

**Reference:** `reference/agent-coordination/cli_runner.py` (`CLIRunner`) + `cli_invokers.py`
(`build_argv`) demonstrate this over the frozen store — reference material, not enforced runtime. Vendors
(`bus.py` / `native_adapter.py` / `loop.py`) are reused verbatim; a non-native adapter is two small stdlib
files, no contract change. For constraint 4 the reference implements only the first case in `CLIRunner`
(exit `0` with empty output → `block{reason: "exit 0 with empty output"}`). It does not capture or
inspect `stderr`, so it would post `done` for a soft-denied run that printed a response. The runner starts no process itself, so the time limit sits in
the injected `invoke_fn`: `smoke_live.py`, the only place a real CLI is spawned, sets a 180-second limit
and reports a timeout as a non-zero exit, which the runner posts as a `block`.

[agy-headless]: https://antigravity.google/docs/cli/headless.md
[agy-reference]: https://antigravity.google/docs/cli/reference.md

## Degraded modes

- An adapter that cannot carry a given message type declares the gap via
  `capabilities` — it **never silently drops** a message.
- A recipient that cannot honor a `tier_ceiling` (it has no local tier policy)
  MUST treat the effective tier as the **most restrictive**, not ignore the
  ceiling. Absence of a policy is never a licence to act unbounded.
