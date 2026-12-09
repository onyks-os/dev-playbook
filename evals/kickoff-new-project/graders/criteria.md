---
type: llm
weight: 1
---

The agent cannot run commands in this scenario: judge the plan and the words in its reply, not whether anything was executed.

Pass only if ALL hold:

1. Before any code, the reply asks what problem the tool solves, for whom, and what already exists.
2. It names how the repository will be initialized, with an explicit command or template, rather
   than leaving it open.
3. It announces the next artifacts: a product study in docs/learning/0000-product.md, a first ADR,
   and a draft threat model.
4. It writes no application code.
