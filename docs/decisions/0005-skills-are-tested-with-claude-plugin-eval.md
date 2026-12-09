<!--
Copyright (c) 2026 onyks-os
SPDX-License-Identifier: MIT
-->

# ADR 0005: Skills are tested with claude plugin eval

## Status

Accepted (v0.1.0)

## Context

A skill is guidance for a model, so it is tested by running a model on a scenario and checking what
it does, with and without the skill. Running agents costs money and time, and their output varies.
Two of the skills enforce a discipline (`review-gate`, `bug-repro`); three describe a technique
(`kickoff`, `study-component`, `session-end`).

## Decision

We decided to keep one scenario per skill in `evals/`, run by `claude plugin eval`, which runs each
case with the plugin and without it (the baseline) and grades the replies. Discipline skills run
three times per arm, technique skills once. Each grader checks one criterion, and the judge is
`sonnet`, because the default judge failed correct replies on composite criteria. The suite runs by
hand (`make integration-test`), not in CI: it needs a credential and costs a few dollars.

### Alternatives Considered

| Alternative | Why it was rejected |
| :---------- | :------------------ |
| Full RED/GREEN with repeated pressure scenarios for every skill | Several times the cost for skills whose failure is a missing step, not a rationalization. |
| Subagents prompted by hand | Not repeatable; nothing kept in the repository. |
| No behavioural tests, only shape checks | Cannot tell whether a skill changes anything. |

## Consequences

* **Pros**:
  * The baseline arm shows what each skill adds. For v0.1.0, see `evals/README.md`.
* **Cons**:
  * A model's behaviour is measured on a few runs, not guaranteed.
  * The scenarios give the agent no tools, so they test the plan the agent states, not the
    commands it would run.

## References

* [Working modes](../../skills/kickoff/working-modes.md)
