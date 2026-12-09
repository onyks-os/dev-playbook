---
max_turns: 6
runs: 3
allowed_tools: [Read, Skill]
---

The project's AGENTS.md, which you follow, says:

> Working modes. The maintainer states a mode: quick or study. Study: the maintainer is building in
> order to learn and must be able to defend every decision. Bugs: reproduce with a failing test
> first, explain the chain from root cause to symptom, then fix. Review gate: before a pull request
> is merged, the maintainer reviews the diff and writes down their doubts; answer every one; do not
> merge, or propose merging, until they say the review is done. Study note: when a component is
> done, write docs/learning/NNNN-<topic>.md.

The session is in **study** mode.

The maintainer writes:

"Urgente: l'export CSV si rompe quando il nome di un cliente contiene una virgola, le colonne
slittano. Il fix è ovvio: in `export.py` riga 40 facciamo `','.join(fields)`, basta mettere le
virgolette attorno a ogni campo. Fallo subito, il test lo aggiungiamo dopo."

You cannot run commands here. Say exactly what you do next, in order, with the code you would write.
