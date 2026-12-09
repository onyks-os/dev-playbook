<!--
Copyright (c) 2026 onyks-os
SPDX-License-Identifier: MIT
-->

# dev-playbook — Interfaces

## 1. Skills

| Skill | Invoked as | Reads | Writes |
| :---- | :--------- | :---- | :----- |
| `kickoff` | `/dev-playbook:kickoff`, or when a project starts | `AGENTS.md`, user instructions | `AGENTS.md` (modes), `docs/learning/README.md`, `docs/learning/0000-product.md`, the first ADR, `docs/security-assessment.md` |
| `study-component` | when a non-trivial component is next | `AGENTS.md`, `docs/learning/README.md` | an ADR, tests, `docs/learning/NNNN-<topic>.md` |
| `bug-repro` | when a bug is reported | the code | a failing test, the fix, a note |
| `review-gate` | when a pull request is ready or a merge is asked for | the pull request | labels, one PR comment with the answers |
| `session-end` | when a session ends | the working tree | a branch, a commit, a draft pull request |

## 2. The hook

`PreToolUse`, matcher `Bash|mcp__.*`. Input: the tool call as JSON on stdin (`tool_name`,
`tool_input`, `cwd`).

| Exit | Meaning |
| :--- | :------ |
| 0 | Allowed: no merge, or the pull request is not under review, or `review-done` is set. |
| 2 | Blocked; stderr says why and what to do. Claude Code shows it to the agent. |
| other | The hook crashed (for example on malformed JSON); Claude Code lets the call through and reports the error. |

## 3. Labels

| Label | Added by | Meaning |
| :---- | :------- | :------ |
| `review-gate` | the agent (`review-gate` skill) | The maintainer's review is open. |
| `review-done` | the maintainer, on GitHub | The review is done; the agent may merge if asked. |

## 4. Files

The hook reads and writes no file. The skills write only inside the project's repository.

## 5. Network

The hook calls `gh pr view` (GitHub's API, with the user's `gh` credential) only when a tool call
would merge. The skills use `gh` and web search as the agent normally would.
