# Learning notes

What was learned while building dev-playbook, one note per component or bug worth remembering.
They are written in studio mode (see `AGENTS.md`), and belong to the maintainer: edit them, add
questions, cross things out.

ADRs in `docs/decisions/` say *what* was decided. These notes say what you need to know to have
made that decision yourself.

## Naming

`NNNN-<topic>.md`, numbered in order. `0000-product.md` is the product study: the problem, the users,
the existing alternatives, and where this project differs.

## Shape of a note

```markdown
# NNNN — <topic>

## Context
What we were building and which constraints mattered.

## Concepts
Each concept used, in two or three sentences, with a link to its authoritative documentation.

## The decision
What we chose, what my own proposal was, and why the final design differs from it, if it does.
Link the ADR.

## How it is tested
What the tests prove, and which one fails if the core logic breaks.

## Bugs met
How each one was reproduced, its root cause, and how the fix addresses that cause.

## Open questions
What I still do not fully understand, and what to study next.
```

## Index

| # | Topic | ADR |
| :-- | :---- | :-- |
| 0000 | [Product](0000-product.md) | — |
| 0001 | [The review-gate hook](0001-review-gate-hook.md) | [0003](../decisions/0003-review-gate-enforced-by-a-plugin-hook.md) |
