# 0001 — The review-gate hook

## Context

The one piece of code in the plugin. The rule "do not merge until the maintainer says the review is
done" had to hold without any setup in the user's repository. [ADR 0003](../decisions/0003-review-gate-enforced-by-a-plugin-hook.md).

## Concepts

- **Hooks**: commands Claude Code runs at fixed points of a session. A `PreToolUse` hook receives
  the tool call as JSON on stdin before it runs; exit code 2 blocks the call and its stderr is shown
  to the agent. [Hooks reference](https://code.claude.com/docs/en/hooks).
- **Plugin hooks**: a plugin declares them in `hooks/hooks.json`; `${CLAUDE_PLUGIN_ROOT}` is the
  plugin's installed folder. [Plugins reference](https://code.claude.com/docs/en/plugins-reference).
- **Fail closed**: when the check cannot decide (no network, `gh` not signed in), refuse. A blocked
  merge costs a minute; a wrong merge costs a revert.
- **Shell tokenizing**: `shlex` with `punctuation_chars=True` splits `a && b; c` into words and
  operators, so a merge after another command is still found.
  [shlex](https://docs.python.org/3/library/shlex.html).

## The decision

A label pair, `review-gate` (open) and `review-done` (closed by the maintainer on GitHub), read
with `gh pr view --json labels`. The agent may create the `review-done` label but never attach it:
any tool call mentioning it is refused, except `gh label create review-done` alone, with no other
command or substitution.

## How it is tested

`tests/run-tests.sh` runs the hook against a fake `gh` that prints chosen labels. Each case names
what it proves: a gated merge is blocked; `review-done` lets it through; a merge after `&&` is seen;
`-R` and value flags are parsed; the REST and MCP routes are blocked; a `gh` failure blocks; the
agent cannot add `review-done`, even hidden behind `;` or `$( )`. With a hook that allows
everything, 18 of the checks fail.

## Bugs met

None yet.

## Open questions

- Commands run through a script the agent wrote first are not seen. Is a GitHub-side check worth
  its setup cost?
