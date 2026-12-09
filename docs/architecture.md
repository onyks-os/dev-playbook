<!--
Copyright (c) 2026 onyks-os
SPDX-License-Identifier: MIT
-->

# dev-playbook — Architecture

## 1. Goal

A Claude Code plugin that makes the agent a study partner for an open-source project: the agent
frames each component and waits for the maintainer's proposal, records decisions, reproduces bugs
with tests, and cannot merge until the maintainer's review is done.

**Non-goals:** teaching a curriculum; replacing a process plugin such as superpowers (dev-playbook
calls it when installed); enforcing anything outside Claude Code.

## 2. Components

```mermaid
flowchart LR
    M[".claude-plugin/marketplace.json"] --> P[".claude-plugin/plugin.json"]
    P --> S["skills/*/SKILL.md"]
    P --> H["hooks/hooks.json → review-gate.py"]
    S -- "refer to" --> A["the project's AGENTS.md: Working modes"]
    K["skills/kickoff/working-modes.md"] -- "kickoff appends" --> A
    H -- "gh pr view --json labels" --> G["GitHub"]
```

| Component | Responsibility |
| :-------- | :------------- |
| `marketplace.json` | Lists the one plugin, at the repository root (`source: "./"`). |
| `plugin.json` | Name and version; the `Makefile` and the release read the version from it. |
| `skills/` | Five skills. Each applies a part of the Working modes section and says which files to produce; none restates the rules. |
| `skills/kickoff/working-modes.md` | The canonical text of the modes ([ADR 0002](decisions/0002-working-modes-live-in-the-plugin.md)). |
| `hooks/review-gate.py` | Refuses the agent's merges on a pull request under review ([ADR 0003](decisions/0003-review-gate-enforced-by-a-plugin-hook.md)). |
| `evals/` | One behavioural scenario per skill ([ADR 0005](decisions/0005-skills-are-tested-with-claude-plugin-eval.md)). |

## 3. The review gate, end to end

1. The `review-gate` skill creates the labels and adds `review-gate` to the pull request.
2. Before every `Bash` or MCP call, Claude Code runs the hook with the call as JSON on stdin.
3. The hook finds any merge the call would make, reads that pull request's labels with `gh`, and
   exits 2 (blocked, with a message to the agent) if it carries `review-gate` without `review-done`,
   or if the labels cannot be read.
4. The maintainer adds `review-done` on GitHub; the next merge passes.

## 4. Dependencies

At run time: Claude Code, `python3` 3.10 or later (standard library only), and `gh`. No packages.

## 5. Test environment

`make test` runs `tests/run-tests.sh`: the hook against a fake `gh` on `PATH`, and the shape of the
plugin (manifests, skill front matter, the version). Offline, no credential. `make integration-test`
runs the evals: real agents on the user's credential, by hand.

## 6. Release

A `v<version>` tag runs the release workflow: lint and tests on the tagged tree, a source tarball
(`git archive`), `SHA256SUMS`, Sigstore signatures, and the GitHub release. Users install from the
repository at a tag, not from the tarball, which is there to be verified and archived.
