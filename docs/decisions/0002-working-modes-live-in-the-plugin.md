<!--
Copyright (c) 2026 onyks-os
SPDX-License-Identifier: MIT
-->

# ADR 0002: Working modes live in the plugin

## Status

Accepted (v0.1.0)

## Context

The skills apply the **Working modes** section of a project's `AGENTS.md` (quick and study). That
section was first written for one maintainer's template layer
([TemplateRepository](https://github.com/onyks-os/TemplateRepository)), which appends it to every
repository it scaffolds. dev-playbook is meant for anyone starting an open-source project to learn,
most of whom will not use that layer: in their repositories the section the skills point to would
not exist.

## Decision

We decided that the plugin holds the canonical text, `skills/kickoff/working-modes.md`, with
generic mode names (*quick*, *study*). The `kickoff` skill appends it to `AGENTS.md` when the
section is missing. TemplateRepository keeps its own copy, preceded by a short personal header (the
maintainer's language and their names for the modes), and refreshes the copy from the pinned
release with its bump script. The skills refer to the section; they never restate it.

### Alternatives Considered

| Alternative | Why it was rejected |
| :---------- | :------------------ |
| A `SessionStart` hook that injects the modes into every session | Claude Code only. `AGENTS.md` is read by every agent (Codex, Copilot, Gemini…), which is why the rules live there. |
| Each skill restates the rules it needs | Five copies that drift, and a project's own edits to `AGENTS.md` would be ignored. |
| Keep the text only in TemplateRepository | The plugin would not work for anyone else. |

## Consequences

* **Pros**:
  * One canonical text, in the repository that versions and tests it.
  * A project can edit its `AGENTS.md` copy and the skills follow the edit.
* **Cons**:
  * Two copies (plugin and TemplateRepository); they agree only through the bump script.
  * The learning-note shape (`skills/kickoff/learning-README.md`) is duplicated the same way and is
    not synced yet.
* **Neutral / follow-up work**:
  * A test in this repository checks the shipped text keeps its seven study steps.

## References

* [Working modes](../../skills/kickoff/working-modes.md)
