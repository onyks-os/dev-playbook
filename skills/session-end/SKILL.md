---
name: session-end
description: Use when a work session is ending, the maintainer says to stop or wrap up for the day, or the context is about to run out, while there is uncommitted or unpushed work.
---

# Session end

The next session, human or agent, starts from what is committed, not from the chat. This skill
leaves the work on a branch with a draft pull request that says where things stand.

## Steps

1. **Branch.** If on the default branch, create one first:
   `git switch -c wip/<topic>`. Never commit session work on `main`.
2. **Check.** Run `make verify` (or the project's test command). Report the result as it is; a
   red result does not stop the commit, it goes in the pull request under *Left*.
3. **Commit.** Stage the work by name, not `git add -A`: no secrets, scratch files or handoff
   notes. `git commit -s` (the DCO sign-off), with a message that says what changed.
4. **Push.** `git push -u origin HEAD`.
5. **Draft pull request.** Create it, or update the existing one's body:

   ```bash
   gh pr create --draft --title "<what this branch does>" --body-file <file>
   gh pr edit <number> --body-file <file>     # when it already exists
   ```

   The body has three sections:

   ```markdown
   ## Done
   What works now, with the tests that show it.
   ## Left
   What is unfinished or failing, the next step first. Shortcuts taken, if any.
   ## Learned
   The ADRs and study notes written in this session, and the open questions.
   ```

6. **Stop there.** Do not mark the pull request ready and do not merge: that waits for the
   maintainer's review (the **review-gate** skill).

Say what was committed and the pull request link, in one short message.
