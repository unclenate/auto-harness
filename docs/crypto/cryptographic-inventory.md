<!--
Copyright 2026 Nate DiNiro <UncleNate@gmail.com>
SPDX-License-Identifier: MIT OR Apache-2.0
Part of auto-harness — see LICENSE-MIT and LICENSE-APACHE at repository root.
-->

# Cryptographic Inventory — auto-harness

**Owner:** @unclenate
**Last reviewed:** 2026-12-22
**Status:** trial. This is the first inventory written to the format
[OPP-0073](../opportunities/OPP-0073-post-quantum-crypto-agility.md) proposes. No module
requires it and no validator reads it yet. Its purpose is to find out whether the format
can be filled in honestly for a real repository.

**Regime followed:** none is binding on this project. NIST IR 8547 (final, 2026-10-27) is
used as the reference for dates: the public-key algorithms below are deprecated after 2030
and disallowed after 2035.

This repository ships documents, shell and Ruby validators, and small Python reference
tools. It runs no service, holds no user data, and issues no certificates or tokens. Its
cryptography is what its tools and its code host use on its behalf.

## Entries

### 1. Commit signatures

- **Where:** every commit; `git` configured with `gpg.format = ssh` and `commit.gpgsign = true`
- **Purpose:** signature
- **Algorithm and parameters:** Ed25519 (SSH signature), read from the configured key on 2026-12-22
- **Control:** project (the maintainer's key, held in a password manager's SSH agent)
- **Runtime that decides it:** the key type; Git and the code host accept what OpenSSH produces
- **Exposure:** authenticity only, but long-lived: a signature made today is expected to be
  verifiable for the life of the repository. A forged signature on a new commit matters;
  decrypting nothing is at stake.
- **State:** `classical-accepted-until` 2030-12-31. Reason: neither OpenSSH signatures nor
  the code host's verification support a post-quantum signature algorithm today, so there
  is nothing to move to.
- **Last reviewed:** 2026-12-22

### 2. Git object identifiers, including pinned actions

- **Where:** the repository's object format (`sha1`); every `uses:` line in
  `.github/workflows/`, which pins an action to a 40-character commit identifier
- **Purpose:** integrity (hash). Not public-key, listed because SHA-1 also ends in 2030.
- **Algorithm and parameters:** SHA-1, with Git's collision-detecting variant
- **Control:** platform (Git and the code host)
- **Runtime that decides it:** the repository's object format, fixed at creation
- **Exposure:** integrity of history and of the supply-chain pins. The pins are the
  repository's main defense against a changed action.
- **State:** `classical-accepted-until` 2030-12-31. Reason: the code host does not accept
  SHA-256 repositories, so migration is not available. Unaffected by quantum attack in
  the way signatures are; the date is NIST's for SHA-1.
- **Last reviewed:** 2026-12-22

### 3. TLS to the code host

- **Where:** `git` over HTTPS to the remote; the `gh` CLI; CI runners fetching the repository
- **Purpose:** key establishment
- **Algorithm and parameters:** TLS 1.3 observed on 2026-12-22 from the maintainer's
  machine. Key-exchange group: `unknown`. The system `curl` did not report it, and its TLS
  library predates post-quantum groups.
- **Control:** platform default on both ends
- **Runtime that decides it:** the TLS library each client links (the system library for
  `git` and `curl` on the maintainer's machine; the runner image in CI)
- **Exposure:** low. The repository is public, so recorded traffic decrypted later reveals
  nothing confidential. Credentials in transit are short-lived tokens.
- **State:** `not-assessed`. Whether the code host negotiates a hybrid group, and whether
  each client offers one, has not been checked.
- **Last reviewed:** 2026-12-22

### 4. Packages installed in CI

- **Where:** `.github/workflows/harness.yml`: `npm install -g markdownlint-cli2@0.23.2`,
  `pip install pyyaml==6.0.2`, `apt-get install ripgrep`
- **Purpose:** key establishment (TLS to the registries) and, for `apt`, signature
  verification of package indexes
- **Algorithm and parameters:** `unknown`
- **Control:** platform default (the runner image and each registry)
- **Runtime that decides it:** the runner image's TLS library and package tools
- **Exposure:** integrity at the time of use. Versions are pinned; content hashes are not.
- **State:** `not-assessed`
- **Last reviewed:** 2026-12-22

### 5. Content hashes in records

- **Where:** `platform/agents/aws-mcp/read-set/` (snapshot hash) and the sample project's
  posture (three hashes); `build_candidates.py`
- **Purpose:** integrity (hash)
- **Algorithm and parameters:** SHA-256
- **Control:** project code
- **Runtime that decides it:** Python's standard library
- **Exposure:** detecting that a file changed. No secrecy and no signature.
- **State:** `not-applicable`. Reason: SHA-256 is not among the algorithms the transition
  retires.
- **Last reviewed:** 2026-12-22

## What is not here

- **Consumer projects.** This inventory covers this repository, not projects that adopt
  the harness.
- **The maintainer's own machine** beyond the signing key: disk encryption, password
  manager, SSH transport. `git` uses HTTPS here, so SSH key exchange is not in the path.
- **The code host's internals:** how it stores, signs, or serves the repository.
- **Tools that reach other services** during development (an AWS proxy, model APIs). None
  is part of what the repository ships.

## What filling this in showed

1. **Most entries are decided by someone else.** Four of five are platform-controlled.
   For a repository like this the inventory is mostly a list of dependencies on other
   parties' timelines, which is still worth knowing.
2. **`unknown` and `not-assessed` are honest and common.** The TLS group could not be read
   with the tools at hand. A format that forced a value would have produced a guess.
3. **Hashes needed a purpose the format lacked.** The proposed purpose list is all
   public-key uses. Entries 2 and 5 used "integrity (hash)", which the list should gain.
4. **The state list has no value for "nothing to migrate to yet".**
   `classical-accepted-until` with a reason carries it, but two of five entries are in
   that position for the same cause, and a reviewer cannot tell that from a deliberate
   deferral.
5. **A date in `classical-accepted-until` is a guess when the dependency sets the pace.**
   2030 is NIST's date, not a plan.
