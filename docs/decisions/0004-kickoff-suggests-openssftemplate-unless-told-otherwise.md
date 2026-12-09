<!--
Copyright (c) 2026 onyks-os
SPDX-License-Identifier: MIT
-->

# ADR 0004: Kickoff suggests OpenSSFTemplate unless told otherwise

## Status

Accepted (v0.1.0)

## Context

`kickoff` starts a project, often in an empty folder. The repository needs governance, a security
policy, CI, an ADR directory and a threat model before the first component, and the skills rely on
`make adr` and `docs/security-assessment.md`. Users differ: some have their own template.

## Decision

We decided that `kickoff` always names, with the command, how the repository will be initialized.
If the maintainer's own instructions (`CLAUDE.md`, `AGENTS.md`, memory) name a template or
scaffolder, it uses that. Otherwise it recommends
[OpenSSFTemplate](https://github.com/onyks-os/OpenSSFTemplate), explaining in one paragraph what it is.
Where `make adr` is missing, the skills fall back to writing the ADR file by hand.

### Alternatives Considered

| Alternative | Why it was rejected |
| :---------- | :------------------ |
| Hard-code one template | The plugin is generic; people with a template of their own would have to fight it. |
| Leave initialization open | The baseline evals show the agent then starts designing the tool instead of setting up the repository. |
| A plugin option for the template | Plugin options need configuration before first use; a line in `CLAUDE.md` is already where such preferences live. |

## Consequences

* **Pros**:
  * One line in the user's `CLAUDE.md` overrides the default, with no plugin configuration.
* **Cons**:
  * The default points to a project by the same author: stated plainly in the skill and here.

## References

* [Working modes](../../skills/kickoff/working-modes.md)
