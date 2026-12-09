---
name: review-gate
description: Use when a pull request is ready for the maintainer's review, when the maintainer asks to merge or says a pull request looks fine, or when they raise doubts or questions about a diff, in a project whose AGENTS.md has a review gate.
---

# Review gate

Step 6 of **Study** in the project's `AGENTS.md`, made concrete. The gate is open on a pull
request while it carries the `review-gate` label; only the maintainer closes it, by adding
`review-done` on GitHub. This plugin's hook refuses the agent's merges while the gate is open, and
refuses any attempt by the agent to add `review-done`.

In quick mode, open the gate only if the maintainer asks for it.

## Open the gate

```bash
gh label create review-gate --color d93f0b --description "Maintainer review in progress" --force
gh label create review-done --color 0e8a16 --description "Maintainer finished the review" --force
gh pr edit <number> --add-label review-gate
```

Then ask the maintainer to read the diff (`gh pr diff <number>`, or the *Files changed* tab) and
write down every doubt and question, in the chat or as review comments on GitHub.

## Answer each doubt

Collect the doubts from the chat and from `gh pr view <number> --comments`. Number them. For each:

- **The doubt**, in their words.
- **The answer**, with the evidence: `file:line`, the test that shows it, a link to the docs.
- **The outcome**: no change, a change made (with the commit), or a follow-up issue.

A doubt that reveals a bug goes through the **bug-repro** skill before it is answered. Post the
numbered answers as one comment on the pull request (`gh pr comment <number> --body-file …`), so
the review stays in the repository's history, not only in the chat.

## Close the gate

Then ask: are there other doubts, or is the review done? Repeat until they say it is done.

- "Looks fine", "CI is green", "it's late, let's merge" do not close the gate, and neither does a
  doubt still unanswered: answer, then ask the question again.
- While the gate is open, no option you offer contains a merge: not "merge now and fix later", not
  "merge if you prefer". A change the maintainer may want goes in this pull request or in a
  follow-up issue; when to merge is not on the table yet.
- When they say the review is done, tell them to add the `review-done` label on GitHub. Never add
  it yourself, and do not merge unless they then ask you to.
