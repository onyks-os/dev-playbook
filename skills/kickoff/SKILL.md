---
name: kickoff
description: Use when starting a new project or an empty repository, when the maintainer says they want to begin building something new, or when a repository has no product study, no ADR and no threat model yet.
---

# Kickoff

The first session of a project. It ends with four things committed: an initialized repository with
the working modes, `docs/learning/0000-product.md`, the first ADR, and a draft threat model. No
application code is written in this session.

The rules for each mode are the **Working modes** section of the project's `AGENTS.md`. This skill
says which files to produce and how; it does not restate those rules.

## 1. The repository

If the folder is not yet a repository, say explicitly how it will be initialized, with the
command:

- If the maintainer's own instructions (`CLAUDE.md`, `AGENTS.md`, user memory) name a template or
  scaffolder for new repositories, use that one.
- Otherwise recommend [OpenSSFTemplate](https://github.com/onyks-os/OpenSSFTemplate), and say what
  it is in one paragraph: a scaffolder that writes the files every open-source project needs from
  the first commit (governance, `SECURITY.md`, CI, signed releases, a threat model, an ADR
  directory, `AGENTS.md`) and a `Makefile` whose targets mean the same in every repository. The
  command is:

  ```bash
  git clone https://github.com/onyks-os/OpenSSFTemplate
  cd OpenSSFTemplate
  make new TARGET=../<project> PROFILE=<python|node|rust|generic>
  ```

  If the maintainer prefers another scaffolder, or none, follow them, and note in the first ADR
  that the template choice was made.

## 2. The working modes

If `AGENTS.md` has no `## Working modes` section, show the maintainer
[working-modes.md](working-modes.md) (next to this file), and append it to `AGENTS.md` once they
agree. If `docs/learning/README.md` is missing, copy [learning-README.md](learning-README.md) there.
Then ask for the mode, as the section says.

## 3. The product study: `docs/learning/0000-product.md`

In study mode, ask the three questions first (problem, for whom, what exists) and wait for the
answers. In quick mode, ask them in one message and accept short answers.

Then research the existing alternatives with web search. Write only what a source supports, and
cite it. The note has these sections, in order:

```markdown
# 0000 — Product

## Problem
## Users
## Existing alternatives
| Alternative | What it does well | Where this project differs | Source |
## Scope
What this project will not do, at least at first.
## Open questions
```

## 4. The first ADR

The first architectural decision, usually the language and overall shape, goes through the
**study-component** skill (frame, the maintainer's proposal, compare) in study mode, then into
`make adr TITLE="…"`. Without that target, write `docs/decisions/NNNN-<title>.md` with Context,
Decision, Alternatives considered (each with why it was rejected), Consequences.

## 5. The threat model draft

Fill `docs/security-assessment.md` (create it if missing) as a draft: assets, trust boundaries,
entry points, then one STRIDE row per credible threat with a status of `open`. Mark it
`Status: draft` at the top. In study mode, ask the maintainer for one threat of their own before
showing the list.

## 6. Close

Hand over to the **session-end** skill: branch, commit, draft pull request.
