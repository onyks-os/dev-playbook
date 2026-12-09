<!--
Copyright (c) 2026 onyks-os
SPDX-License-Identifier: MIT
-->

# ADR 0003: Review gate enforced by a plugin hook

## Status

Accepted (v0.1.0)

## Context

In study mode the maintainer reviews every pull request and the agent must not merge, or propose
merging, until they say the review is done. That rule is only text, and the moment it matters is
the moment the agent is told "CI is green, it's late, let's merge". The mechanism must work with no per-repository
setup, because the plugin is generic.

## Decision

We decided to ship a `PreToolUse` hook, `hooks/review-gate.py`, that runs before every `Bash` and
MCP tool call. A pull request labelled `review-gate` is under review until it also carries
`review-done`. The hook refuses (exit code 2) the agent's `gh pr merge`, `gh api …/pulls/N/merge`
and MCP merge tools on such a pull request, and refuses any tool call by the agent that mentions
`review-done`, except creating the label on its own. When it cannot read the labels it refuses
(fail closed). The `review-gate` skill opens the gate; only the maintainer closes it, on GitHub.

### Alternatives Considered

| Alternative | Why it was rejected |
| :---------- | :------------------ |
| Instructions only | They held in the baseline evals (no merge in 3 of 3 runs), but nothing enforces them, and a merge to `main` is the one step that is hard to take back. |
| A required status check plus branch protection on GitHub | Works for every agent and the human too, but needs setup in every repository; a generic plugin must work with none. Recommended on top. |
| A local marker file the agent writes when the review is done | The agent could write it; a label added on GitHub is the maintainer's act. |

## Consequences

* **Pros**:
  * Zero setup: installing the plugin enables the gate; opening it is one label.
  * The block message tells the agent what to do instead.
* **Cons**:
  * It stops a merge by mistake, not an agent set on bypassing it (a push to `main`, a script it
    wrote first, another tool). See the threat model.
  * Claude Code only.
  * A Python start-up on every `Bash` call (tens of milliseconds).
* **Neutral / follow-up work**:
  * Requires `python3` and `gh`.

## References

* [Working modes](../../skills/kickoff/working-modes.md)
