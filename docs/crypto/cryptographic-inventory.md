<!--
Copyright 2026 Nate DiNiro <UncleNate@gmail.com>
SPDX-License-Identifier: MIT OR Apache-2.0
Part of auto-harness — see LICENSE-MIT and LICENSE-APACHE at repository root.
-->

# Cryptographic Inventory — auto-harness

**Owner:** @unclenate
**Last reviewed:** 2026-12-23
**Module:** `management/crypto-agility`
**Posture:** [`pqc-migration-posture.md`](pqc-migration-posture.md)

This was the first inventory written to the format
[OPP-0073](../opportunities/OPP-0073-post-quantum-crypto-agility.md) proposed, and the
format changed because of it. The overlay now requires this file. No validator reads its
contents yet.

This repository ships documents, shell and Ruby validators, and small Python reference
tools. It runs no service, holds no user data, and issues no certificates or tokens. Its
cryptography is what its tools and its code host use on its behalf.

## Entries

### 1. Commit signatures on branches

- **Where:** every commit the maintainer makes on a branch; `git` configured with
  `gpg.format = ssh` and `commit.gpgsign = true`
- **Purpose:** `signature`
- **Algorithm and parameters:** Ed25519 (SSH signature), read from the configured key on
  2026-12-22 and again on 2026-12-23
- **Control:** `project-code` (the maintainer's key, held in a password manager's SSH agent)
- **Runtime that decides it:** the key type; Git and the code host accept what OpenSSH produces
- **Exposure:** authenticity during review. These signatures do **not** reach `main`:
  pull requests are squash-merged, which replaces the branch commits with one new commit
  (entry 6). They persist only on the code host's record of the pull request.
- **State:** `no-migration-target`. Reason: neither OpenSSH signatures nor the code host's
  verification support a post-quantum signature algorithm. Look again by 2027-06-30.
- **Last reviewed:** 2026-12-23

### 2. Git object identifiers, including pinned actions

- **Where:** the repository's object format (`sha1`); every `uses:` line in
  `.github/workflows/`, which pins an action to a 40-character commit identifier
- **Purpose:** `integrity-hash`. Not public-key; listed because SHA-1 also ends in 2030.
- **Algorithm and parameters:** SHA-1, with Git's collision-detecting variant
- **Control:** `platform-default` (Git and the code host)
- **Runtime that decides it:** the repository's object format, fixed at creation
- **Exposure:** integrity of history and of the supply-chain pins. The pins are the
  repository's main defense against a changed action.
- **State:** `no-migration-target`. Reason: the code host does not accept SHA-256
  repositories. Not exposed to quantum attack the way signatures are; NIST's date for
  SHA-1 is 2030. Look again by 2027-06-30.
- **Last reviewed:** 2026-12-23

### 3. TLS to the code host

- **Where:** `git` over HTTPS to the remote; the `gh` CLI; CI runners fetching the repository
- **Purpose:** `key-establishment`
- **Algorithm and parameters:** TLS 1.3 with the X25519 group, observed on 2026-12-23 from
  the maintainer's machine with OpenSSL 4.1.1. A connection offering only the hybrid group
  X25519MLKEM768 was refused with a handshake failure. What the CI runners negotiate:
  `unknown`.
- **Control:** `platform-default` on both ends
- **Runtime that decides it:** the code host's edge, and the TLS library each client links
- **Exposure:** low. The repository is public, so recorded traffic decrypted later reveals
  nothing confidential. Credentials in transit are short-lived tokens.
- **State:** `no-migration-target`. Reason: the code host's web endpoint did not accept a
  hybrid group on the day tested. One endpoint, one client, one day. Look again by
  2027-06-30.
- **Last reviewed:** 2026-12-23

### 4. Packages installed in CI

- **Where:** `.github/workflows/harness.yml`: `apt-get install` of `ripgrep` and
  `shellcheck`, `brew install` of `ripgrep` and `bash`, `npm install -g
  markdownlint-cli2@0.23.2`, `pip install pyyaml==6.0.2`
- **Purpose:** `key-establishment` (TLS to each registry) and `signature` (verification of
  package indexes by `apt` and of bottles by `brew`)
- **Algorithm and parameters:** `unknown`
- **Control:** `platform-default` (the runner image and each registry)
- **Runtime that decides it:** the runner image's TLS library and package tools
- **Exposure:** integrity at the time of use. Two of six packages are pinned to a version;
  none is pinned to a content hash.
- **State:** `not-assessed`
- **Last reviewed:** 2026-12-23

### 5. Content hashes in records

- **Where:** `platform/agents/aws-mcp/read-set/` (snapshot hash) and the sample project's
  posture (three hashes); `build_candidates.py`
- **Purpose:** `integrity-hash`
- **Algorithm and parameters:** SHA-256
- **Control:** `project-code`
- **Runtime that decides it:** Python's standard library
- **Exposure:** detecting that a file changed. No secrecy and no signature.
- **State:** `not-applicable`. Reason: SHA-256 is not among the algorithms the transition
  retires.
- **Last reviewed:** 2026-12-23

### 6. Commit signatures on `main`

- **Where:** every squash-merge commit on `main`: 194 of the most recent 200 commits on
  2026-12-23. The other six are older direct commits.
- **Purpose:** `signature`
- **Algorithm and parameters:** RSA with SHA-256 (an OpenPGP version 4 signature), read from
  the signature packets. The key size was not read.
- **Control:** `provider-managed`. The code host creates the merge commit and signs it with
  its own key.
- **Runtime that decides it:** the code host
- **Exposure:** long-lived authenticity. This is the signature on the history people
  actually clone. It says the code host made the commit, not that the maintainer did.
- **State:** `no-migration-target`. Reason: the project cannot choose this algorithm, and
  the code host offers no alternative. Look again by 2027-06-30.
- **Last reviewed:** 2026-12-23

### 7. The code host's TLS certificate

- **Where:** the certificate presented at the remote's HTTPS endpoint
- **Purpose:** `certificate`
- **Algorithm and parameters:** ECDSA on P-256 with SHA-256, observed 2026-12-23
- **Control:** `provider-managed`
- **Runtime that decides it:** the code host and its certificate authority
- **Exposure:** authenticity at the time of use
- **State:** `no-migration-target`. Reason: provider-decided. Look again by 2027-06-30.
- **Last reviewed:** 2026-12-23

## What is not here

- **Consumer projects.** This inventory covers this repository, not projects that adopt
  the harness.
- **The maintainer's own machine** beyond the signing key: disk encryption, password
  manager, SSH transport. `git` uses HTTPS here, so SSH key exchange is not in the path.
- **The code host's internals:** how it stores, signs, or serves the repository.
- **Tools that reach other services** during development (an AWS proxy, model APIs). None
  is part of what the repository ships.

## What filling this in showed

Written before the format was final. Findings 3 and 4 became changes to the format, and
the entries above now use them.

1. **Most entries are decided by someone else.** Four of five are platform-controlled.
2. **`unknown` and `not-assessed` are honest and common.** The TLS group could not be read
   with the tools at hand.
3. **Hashes needed a purpose the format lacked.** It gained `integrity-hash`.
4. **The state list had no value for "nothing to migrate to yet".** It gained
   `no-migration-target`, used by entries 1 and 2.
5. **A date in `classical-accepted-until` is a guess when the dependency sets the pace.**

## Review log

### 2026-12-23 — first review

Every entry was re-checked against the repository and the tools, not re-read.

| Entry | Checked how | Result |
|-------|-------------|--------|
| 1 | Read the Git signing settings and the key type; then read what signs the commits on `main` | **Incomplete as written.** The maintainer's signatures do not reach `main`. Entry narrowed to branches; entry 6 added |
| 2 | Read the object format and the length of each pinned action identifier | Confirmed |
| 3 | Connected with a TLS library that reports the group, then offered only the hybrid group | **Changed** from `not-assessed`: X25519 negotiated, hybrid refused |
| 4 | Read every install command in the workflow | **Incomplete as written.** Three package installs were missing |
| 5 | Searched the code for hash and signing calls | Confirmed |
| 6, 7 | New | Found during this review |

What the review showed about reviewing: a date bump would have recorded none of this.
Three of five entries changed and two were added, a day after an author who had just
read the repository wrote them. The most important correction came from asking what
signs the history people clone, which the first pass answered from configuration instead
of from the commits.
