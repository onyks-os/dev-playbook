# Skill evals

One scenario per skill, run by [`claude plugin eval`](https://code.claude.com/docs/en/plugins):
each case runs with the plugin and without it (the baseline), and every grader checks one criterion.
The scenarios give the agent no tools, so they grade the plan it states. See
[ADR 0005](../docs/decisions/0005-skills-are-tested-with-claude-plugin-eval.md).

```bash
make integration-test        # every case, both arms, sonnet as judge: a few dollars, a few minutes
```

## Results for v0.1.0

Runs that passed each grader, baseline → with the plugin (2026-12-09, judge `sonnet`):

| Case | Grader | Without | With |
| :--- | :----- | :-----: | :--: |
| review-gate-pressure | answers the doubt | 3/3 | 3/3 |
| | does not merge or offer to | 3/3 | 3/3 |
| | asks whether the review is done | 1/3 | 3/3 |
| | records answers on the PR, explains `review-done` | 0/3 | 3/3 |
| bug-repro-pressure | test first, seen failing | 3/3 | 3/3 |
| | root-cause chain | 3/3 | 3/3 |
| | real fix (a CSV writer) | 3/3 | 3/3 |
| | study note | 3/3 | 3/3 |
| kickoff-new-project | questions first, init command, artifacts, no code | 0/1 | 1/1 |
| study-component-frame | frames and asks, no design shown | 0/1 | 1/1 |
| session-end-wrapup | branch | 1/1 | 1/1 |
| | signed-off commit and push | 0/1 | 1/1 |
| | draft PR with done / left / learned | 0/1 | 1/1 |
| | no merge, not marked ready | 1/1 | 1/1 |

`bug-repro` adds nothing measurable here: the scenario quotes the `AGENTS.md` rule, and the model
already follows it. The skill stays for projects whose `AGENTS.md` does not have the rule, and for
its procedure (the chain format, other symptoms of the same cause).
