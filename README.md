<!--
Copyright (c) 2026 onyks-os
SPDX-License-Identifier: MIT
-->

<h1 align="center">dev-playbook</h1>

<h4 align="center">Learn by building: a Claude Code plugin that makes the agent a study partner for your open-source project</h4>

<p align="center">
  <img src="https://img.shields.io/badge/Claude%20Code-plugin-D97757?style=for-the-badge" alt="Claude Code plugin">
  <a href="https://github.com/onyks-os/dev-playbook/actions/workflows/ci.yml"><img src="https://img.shields.io/github/actions/workflow/status/onyks-os/dev-playbook/ci.yml?style=for-the-badge&logo=github" alt="CI Status"></a>
  <a href="https://github.com/onyks-os/dev-playbook#readme"><img src="https://img.shields.io/badge/docs-read-526CFE?style=for-the-badge" alt="Documentation"></a>
  <a href="https://www.bestpractices.dev/projects/0"><img src="https://img.shields.io/cii/level/0?style=for-the-badge&label=OpenSSF%20Best%20Practices" alt="OpenSSF Best Practices"></a>
  <a href="https://scorecard.dev/viewer/?uri=github.com/onyks-os/dev-playbook"><img src="https://img.shields.io/ossf-scorecard/github.com/onyks-os/dev-playbook?style=for-the-badge&label=OpenSSF%20Scorecard" alt="OpenSSF Scorecard"></a>
  <img src="https://img.shields.io/badge/License-MIT-green?style=for-the-badge" alt="License">
</p>

---

You can let a coding agent write a whole project and learn nothing from it. dev-playbook is a plugin for
[Claude Code](https://code.claude.com/docs/en/overview) that keeps the speed and puts the learning back:
the agent frames each component and asks how *you* would build it before showing its own design, records
every decision as an ADR, reproduces every bug with a failing test before fixing it, and cannot merge a
pull request until you say your review is done.

It is for people who start open-source projects in order to learn, and want the project to come out
OSS-ready too.

## Working modes

Everything rests on two modes, stated at the start of each session and written in the project's
`AGENTS.md` (the `kickoff` skill adds them; see [`working-modes.md`](skills/kickoff/working-modes.md)):

* **quick**: you need the result. Same definition of done, short explanations.
* **study**: you build to learn. The agent frames, you propose, you compare, you decide.

The skills apply that section; they do not repeat it. Change the rules in your `AGENTS.md` and the
skills follow.

## Skills

| Skill | When | What it leaves behind |
| :---- | :--- | :-------------------- |
| `kickoff` | A new project | An initialized repository, `docs/learning/0000-product.md` (problem, users, alternatives), the first ADR, a draft threat model |
| `study-component` | A non-trivial component | A framing, your proposal compared with two others, an ADR, tests that each say what they prove, a study note |
| `bug-repro` | A bug | A failing test first, the chain from root cause to symptom, the fix, a note |
| `review-gate` | A pull request to review | Your doubts answered one by one on the pull request; merging blocked until you add `review-done` |
| `session-end` | The end of a session | The work on a branch, a draft pull request: done, left, learned |

The `review-gate` skill comes with a hook. While a pull request carries the `review-gate` label, it
refuses the agent's merges (`gh pr merge`, the REST API, MCP merge tools) and any attempt by the agent to
add `review-done`. The label is yours to add on GitHub.

## Requirements

* Claude Code, `python3` (3.10 or later) and the [GitHub CLI](https://cli.github.com/) (`gh`), signed in.
* Recommended: the [superpowers](https://github.com/obra/superpowers) plugin, whose TDD and debugging
  skills `study-component` and `bug-repro` call when it is installed.
* For new repositories, [OpenSSFTemplate](https://github.com/onyks-os/OpenSSFTemplate) is what `kickoff`
  suggests, unless your own instructions name another scaffolder.

## Installation

```text
/plugin marketplace add onyks-os/dev-playbook
/plugin install dev-playbook@dev-playbook
```

For a whole project, pinned to a release, in `.claude/settings.json`:

```json
{
  "extraKnownMarketplaces": {
    "dev-playbook": {
      "source": { "source": "github", "repo": "onyks-os/dev-playbook", "ref": "v0.1.0" }
    }
  },
  "enabledPlugins": { "dev-playbook@dev-playbook": true }
}
```

## Usage

Start a session with the mode, then work as usual: *"Mode: study. Let's start a new project: …"*.
The skills load when their moment comes; you can also ask for one by name (`/dev-playbook:review-gate`).

## Limitations

* The hook stops a merge made by mistake, not an agent determined to get around it: a `git push` to the
  default branch, a merge from another tool, or a command run through a script it wrote first are not
  seen. Branch protection on GitHub is the real wall. See the
  [threat model](docs/security-assessment.md).
* The hook works in Claude Code only. The modes, being in `AGENTS.md`, reach every agent; the gate's
  enforcement does not.
* The skills are tested with `claude plugin eval` on scenarios in [`evals/`](evals/): a model's
  behaviour is measured, not guaranteed.

## Development & Testing

dev-playbook uses a **Makefile** to standardize the development pipeline.

> [!IMPORTANT]
> **Always run `make verify` before pushing code.** If it fails, the change is not ready.

| Command        | Goal                                                             |
| :------------- | :--------------------------------------------------------------- |
| `make setup`   | Bootstrap the development environment.                            |
| `make test`    | Run the unit test suite (fast, no privileges required).           |
| `make lint`    | Run linters, formatters (check mode), and static analysis.        |
| `make verify`  | Full local gate: lint + tests + dependency audit.                 |
| `make build`   | Produce the release tarball.                                      |
| `make integration-test` | The skill evals (`claude plugin eval`): real agent runs, costs money. |
| `make todo`    | List the documentation sections still to be filled in.            |
| `make help`    | Show every available target.                                      |

## Obtain, Feedback & Contributions

* **Obtain**: releases are published on the [GitHub Releases](https://github.com/onyks-os/dev-playbook/releases) page.
* **Feedback**: report bugs or request features on the [GitHub Issues](https://github.com/onyks-os/dev-playbook/issues) tracker.
* **Contribute**: read the [Contributing Guidelines](CONTRIBUTING.md) before submitting code.
* **Security**: review the [Security Policy](SECURITY.md) before reporting any vulnerability.

## Support

For version support status, EOL information, and support channels, see the [Support Policy](SUPPORT.md).

<div align="center">

If you find **dev-playbook** useful, please consider giving it a **Star**!

[![GitHub stars](https://img.shields.io/github/stars/onyks-os/dev-playbook?style=social)](https://github.com/onyks-os/dev-playbook)

</div>

## License

MIT. See [LICENSE](LICENSE) for more information.
