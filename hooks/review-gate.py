#!/usr/bin/env python3
"""PreToolUse hook: the agent cannot merge a pull request whose review is still open.

A pull request labelled `review-gate` is under review. Until the maintainer adds `review-done` on
GitHub, this hook refuses the agent's merges (`gh pr merge`, `gh api .../pulls/N/merge`, an MCP
merge tool) and any attempt by the agent to add `review-done` itself. Exit code 2 blocks the tool
call and shows the message to the agent.

It guards against a merge by mistake, not against an agent set on getting around it: see
docs/security-assessment.md.
"""

import json
import re
import shlex
import subprocess
import sys

GATE, DONE = "review-gate", "review-done"
OPERATORS = {";", "&", "&&", "|", "||", "(", ")", ";;", "|&", "<", ">", ">>"}
# Flags of `gh pr merge` that take a value, so the token after them is not the PR selector.
VALUE_FLAGS = {"-A", "--author-email", "-b", "--body", "-F", "--body-file", "-t", "--subject",
               "--match-head-commit", "-R", "--repo"}
API_MERGE = re.compile(r"repos/([^/\s'\"]+/[^/\s'\"]+)/pulls/(\d+)/merge\b")


def deny(reason: str) -> None:
    print(f"review-gate: {reason}", file=sys.stderr)
    sys.exit(2)


def tokens(command: str) -> list[str]:
    lexer = shlex.shlex(command, posix=True, punctuation_chars=True)
    lexer.whitespace_split = True
    try:
        return list(lexer)
    except ValueError:  # unbalanced quotes: let the shell report it, we cannot read it
        return command.split()


def is_label_create(command: str) -> bool:
    """`gh label create review-done …` alone: creating the label attaches it to nothing."""
    if "$(" in command or "`" in command:
        return False
    toks = tokens(command)
    return toks[:4] == ["gh", "label", "create", DONE] and not OPERATORS & set(toks)


def merge_targets(command: str) -> list[list[str]]:
    """The `gh pr view` arguments naming each pull request the command would merge."""
    found = [["-R", repo, num] for repo, num in API_MERGE.findall(command)]
    toks = tokens(command)
    for i in range(len(toks) - 2):
        if toks[i:i + 3] != ["gh", "pr", "merge"]:
            continue
        selector, repo, j = [], [], i + 3
        while j < len(toks) and toks[j] not in OPERATORS:
            tok = toks[j]
            if tok in ("-R", "--repo") and j + 1 < len(toks):
                repo = ["-R", toks[j + 1]]
            elif tok.startswith(("-R=", "--repo=")):
                repo = ["-R", tok.split("=", 1)[1]]
            elif not tok.startswith("-") and not selector and toks[j - 1] not in VALUE_FLAGS:
                selector = [tok]
            j += 1
        found.append(repo + selector)  # no selector: the current branch's pull request
    return found


def labels(view_args: list[str], cwd: str | None) -> set[str]:
    cmd = ["gh", "pr", "view", *view_args, "--json", "labels", "--jq", ".labels[].name"]
    try:
        out = subprocess.run(cmd, capture_output=True, text=True, cwd=cwd, timeout=20, check=False)
    except (OSError, subprocess.TimeoutExpired) as err:
        deny(f"cannot read the pull request's labels ({err}). Ask the maintainer to merge it.")
    if out.returncode != 0:
        deny(f"cannot read the pull request's labels ({out.stderr.strip()}). "
             "Ask the maintainer to merge it.")
    return set(out.stdout.split())


def main() -> None:
    event = json.load(sys.stdin)
    tool = event.get("tool_name", "")
    tool_input = event.get("tool_input") or {}
    cwd = event.get("cwd")
    text = tool_input.get("command", "") if tool == "Bash" else json.dumps(tool_input)

    if DONE in text and not (tool == "Bash" and is_label_create(text)):
        deny(f"only the maintainer adds the `{DONE}` label, on GitHub, when they say the review is "
             "done. Ask them.")

    if tool == "Bash":
        targets = merge_targets(text)
    elif "merge" in tool.lower():
        number = next((tool_input[k] for k in ("pullNumber", "pull_number", "number")
                       if k in tool_input), None)
        owner, repo = tool_input.get("owner"), tool_input.get("repo")
        if number is None or not owner or not repo:
            deny(f"cannot tell which pull request {tool} would merge. Ask the maintainer.")
        targets = [["-R", f"{owner}/{repo}", str(number)]]
    else:
        return

    for view_args in targets:
        names = labels(view_args, cwd)
        if GATE in names and DONE not in names:
            deny(f"this pull request is under review (label `{GATE}`). Answer the maintainer's "
                 f"doubts; do not merge or propose merging until they say the review is done "
                 f"and add `{DONE}` themselves.")


if __name__ == "__main__":
    main()
