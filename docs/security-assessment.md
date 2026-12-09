<!--
Copyright (c) 2026 onyks-os
SPDX-License-Identifier: MIT
-->

# dev-playbook — Security Assessment & Threat Model

The single source of truth for the threat model. Reporting procedures: [`SECURITY.md`](../SECURITY.md).

## 1. Security Objectives

| # | Objective | Rationale |
| :- | :-------- | :-------- |
| O1 | The agent cannot merge a pull request labelled `review-gate` without `review-done` through `gh pr merge`, `gh api …/pulls/N/merge` or an MCP merge tool. | The review gate is the plugin's one enforced promise. |
| O2 | The agent cannot attach `review-done` through any `Bash` or MCP tool call. | Otherwise O1 is self-service. |
| O3 | When the hook cannot read the labels, it blocks. | A failure must not open the gate. |
| O4 | The plugin sends nothing anywhere except the `gh` calls of O1. | It runs inside the user's agent with their credentials. |

## 2. Trust Boundaries & Assets

| Boundary | Untrusted side | Trusted side | Validation performed |
| :------- | :------------- | :----------- | :------------------- |
| B1 | The agent's tool call (JSON from Claude Code) | The hook | Parsed with `json` and `shlex`; never executed or passed to a shell |
| B2 | GitHub's answer to `gh pr view` | The hook | Only compared against two fixed label names |
| B3 | The plugin repository | The user's machine | Pinned to a release tag; Sigstore-signed release |

| Asset | Confidentiality | Integrity | Availability |
| :---- | :-------------- | :-------- | :----------- |
| The default branch of the user's repository | — | High: an unreviewed merge | — |
| The user's `gh` credential | High | — | — |

## 3. Threat Model (STRIDE)

### 3.1 `hooks/review-gate.py`

| STRIDE | Threat | Severity | Mitigation | Status |
| :----- | :----- | :------- | :--------- | :----- |
| S | The agent adds `review-done` itself to pass as the maintainer | High | Any call mentioning `review-done` is blocked, except a lone `gh label create` | Implemented, tested |
| T | A merge hidden in a compound command (`make && gh pr merge`) | Medium | `shlex` tokenizing with operators; every `gh pr merge` in the command is checked | Implemented, tested |
| T | A merge through a script the agent wrote first, a `git push` to `main`, or a tool the matcher does not cover | Medium | None in the hook. Branch protection on GitHub | Accepted, see 4 |
| E | Command injection through the tool call into the hook's `gh` call | High | Arguments passed as a list, no shell; the selector reaches `gh` as one argument | Implemented |
| D | `gh` unavailable or slow blocks every merge | Low | Fail closed is intended; 20-second timeout | Accepted |
| I | The hook leaks the tool call | Low | It writes only to stderr, which goes back to the same agent | Implemented |

### 3.2 Distribution

| STRIDE | Threat | Severity | Mitigation | Status |
| :----- | :----- | :------- | :--------- | :----- |
| T | A compromised plugin repository ships a malicious hook to every user | High | Users pin a tag; releases are signed | Implemented; tag protection not yet set |

## 4. Known Limitations & Residual Risks

| Risk | Severity | Why it is accepted | Compensating control |
| :--- | :------- | :----------------- | :------------------- |
| An agent set on bypassing the gate can (a script, `git push`) | Medium | The hook guards against mistakes; a determined bypass needs an adversarial model of the agent, outside this plugin's scope | Branch protection requiring a review on GitHub |
| Only Claude Code runs the hook | Low | Other agents read the rule in `AGENTS.md` but nothing enforces it | Branch protection |
| A tag can be moved by whoever controls this repository | Low | Tags are the usual pin for marketplaces | A tag ruleset on GitHub (to add); pin a commit SHA for a stronger guarantee |

## 5. Supply Chain Security

- Every release ships `SHA256SUMS` and Sigstore signatures for the source tarball:
  [`docs/verification.md`](verification.md).
- Dependabot watches the GitHub Actions; there are no package dependencies.
- All Actions are pinned to full commit SHAs; `GITHUB_TOKEN` is read-only by default.

## 6. Security Controls Summary

| Control | Type | Where implemented | Verified by |
| :------ | :--- | :---------------- | :---------- |
| Input parsing without a shell | Preventive | `hooks/review-gate.py` | `tests/run-tests.sh` |
| Fail-closed defaults | Preventive | `labels()` in the hook | `tests/run-tests.sh` |
| Least privilege | Preventive | The hook only reads labels | Review |
| Static analysis | Detective | CodeQL, ShellCheck | CI |

## 7. Out of Scope

A malicious model or a compromised Claude Code; the user merging without reviewing; the security of
the projects the skills help build (each has its own threat model, started by `kickoff`).
