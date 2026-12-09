# 0000 — Product

## Problem

A coding agent can write a whole project for someone who is learning, and leave them unable to
explain any decision in it. The usual answers each fix one half: either the agent does the work
(fast, nothing learned), or a course teaches the concepts (learned, nothing shipped). Someone who
starts open-source projects *in order to learn* wants both: a real project, OSS-ready, and the
understanding to defend it.

## Users

Developers early in their career, or new to a domain, who build open-source projects with a coding
agent and want to come out of each project able to explain and maintain it. The first user is the
author.

## Existing alternatives

| Alternative | What it does well | Where this project differs | Source |
| :---------- | :---------------- | :------------------------ | :----- |
| superpowers (Claude Code plugin) | Disciplined process: brainstorming, plans, TDD, systematic debugging, code review | Optimizes the work, not the maintainer's learning; dev-playbook calls its TDD and debugging skills and adds the framing, the review gate and the study notes | [datacamp tutorial](https://www.datacamp.com/tutorial/claude-code-superpowers) |
| Claude Code's *Learning* output style | Asks the user to write pieces of code themselves | Works at the level of a code fragment; no product study, ADRs, review gate or notes | [output styles](https://code.claude.com/docs/en/output-styles) |
| Community "learn" / mentor skills | The agent as a mentor that helps the user solve the problem rather than handing over a solution | A conversational stance, not a project workflow with artifacts in the repository | [skills.sh: learn](https://skills.sh/charlesjones-dev/claude-code-plugins-dev/learn), [learning with AI guide](https://raw.githubusercontent.com/FlorianBruniaux/claude-code-ultimate-guide/693d97d284ea342c8c8fb13894df0cee26d3a3d3/guide/roles/learning-with-ai.md) |
| ADR skills and plugins | Writing and managing architecture decision records | One artifact; dev-playbook puts the ADR at the end of a compare-and-decide step the learner takes part in | [ADR documentation skill](https://lobehub.com/skills/madappgang-claude-code-adr-documentation) |
| Courses built around a project (Zero2Agent, The Agentic Developer's Playbook) | A structured path, with design records and retrospectives | Teach a fixed project; dev-playbook applies the same habits to the learner's own project | [Zero2Agent](https://awesome.ecosyste.ms/projects/github.com%2Falienzhou%2Fzero2agent), [The Agentic Developer's Playbook](https://sahaavi.github.io/agentic-playbook/print.html) |

No alternative found combines the three: learning by building one's own project, the open-source
artifacts (ADRs, threat model, signed releases through the template), and an enforced review before
merge. The search was two web searches on 2026-12-09; it is a starting point, not a survey.

## Scope

Not in v0.1.0: agents other than Claude Code for the hook (the modes in `AGENTS.md` do reach them),
a GitHub-side merge check, quizzes or spaced repetition, any course content.

## Open questions

- Do learners outside the author find the study-mode friction worth it, or switch to quick mode?
- Should the gate also be enforced on GitHub (a required check), for every agent and for the human?
