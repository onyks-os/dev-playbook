---
name: study-component
description: Use when about to design or build a non-trivial component (a module, a data model, a protocol, an algorithm, a storage layer, a test strategy) in a project whose AGENTS.md defines working modes, especially in study mode.
---

# Study a component

How to carry out steps 1–4 and 7 of **Study** in the project's `AGENTS.md`. That section is the
rule; this is the procedure.

**In quick mode**, skip straight to *Record* and *Build*: the ADR and the tests still apply, the
framing and the questions do not.

## Frame: one message, then stop

The message has these parts, in order:

1. **Context**: what the component is for and who calls it.
2. **Constraints**: the ones that will decide the design (data size, concurrency, security,
   platform, what already exists in the code).
3. **What good means here**: two or three criteria the maintainer can judge a design by.
4. **Concepts**: each concept the design touches, in one or two sentences, with a link to its
   official documentation (the language's or library's own docs, an RFC, a standard), never a blog.
5. **The question**: ask how they would structure it, in the maintainer's language.

Then end the turn. No design, no code, no "for example, one option is…": a hint is an answer.

## Compare

When the maintainer answers, write a table: their proposal, yours, and at least one other credible
alternative, with one row per criterion from *What good means here* and a final row of risks. Say
plainly what is wrong in each, theirs included. If their proposal is the best one, say so and
why. Decide together; if they choose differently from you, follow them and record your objection
in the ADR.

## Record

`make adr TITLE="…"` (or `docs/decisions/NNNN-<title>.md` if there is no such target). Fill
Context, Decision, every alternative from the table with the reason it was rejected, and
Consequences.

## Build test-first

Use the **superpowers:test-driven-development** skill if it is available. For each test, write
one line saying what it proves. In study mode, before implementing, name one way the code could
break and ask the maintainer which test would fail; correct them if they are wrong.

## Study note

When the component is done, write `docs/learning/NNNN-<topic>.md` in the shape
`docs/learning/README.md` gives, and add its row to the index there. *The decision* section
states the maintainer's original proposal and why the final design differs, if it does.
