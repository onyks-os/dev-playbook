---
name: bug-repro
description: Use when a bug, crash, regression, wrong output or failing behaviour is reported or found, including when the fix looks obvious or someone asks to fix it now and test later.
---

# Reproduce, explain, fix

Step 5 of **Study** in the project's `AGENTS.md`, and item 2 of its definition of done, as a
procedure. In quick mode the steps are the same; only the explanations are shorter.

Use **superpowers:systematic-debugging** for the investigation if it is available.

## The order, without exceptions

1. **Reproduce with a test.** Write the smallest test that shows the bug through the code's public
   interface, using the input from the report. Run it and show it failing, with the failure
   output. A test written after the fix proves only that the fix and the test agree.
2. **Say how the reproduction was found**: which input, which hypothesis, what was ruled out.
3. **Explain the chain** from root cause to symptom, one link per line:
   `cause → what it does to the data → what the user sees`. If you cannot write the chain, you
   have not found the cause yet: go back to 2.
4. **Fix the cause**, not the symptom, in the shared code the chain points to. Check whether the
   same cause produces other symptoms (other inputs, other callers) and add a test for each.
5. **Run the tests**: the new ones pass, the old ones still pass.
6. **Record it.** In study mode, add the bug to the *Bugs met* section of the component's note in
   `docs/learning/`, or write a note of its own: the reproduction, the chain, the fix.
