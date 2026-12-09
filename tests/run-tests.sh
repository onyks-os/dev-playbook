#!/usr/bin/env bash
#
# run-tests.sh — the review-gate hook against a fake `gh`, and the shape of the plugin.
# Fast, offline, no credentials: this is what `make test` and CI run.
set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
readonly ROOT
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
HOOK="${ROOT}/hooks/review-gate.py"

declare -i PASSED=0 FAILED=0
check() {
    local desc="$1"; shift
    if "$@" >/dev/null 2>&1; then
        PASSED+=1; printf '  ✔ %s\n' "$desc"
    else
        FAILED+=1; printf '  ✘ %s\n' "$desc"
    fi
}

# A fake gh: prints $FAKE_LABELS (one per line) for `gh pr view`, exits $FAKE_RC,
# and appends its arguments to $WORK/gh.args so a test can see which PR was asked for.
mkdir -p "${WORK}/bin"
cat > "${WORK}/bin/gh" <<'EOF'
#!/usr/bin/env bash
echo "$*" >> "${WORK}/gh.args"
[ "${FAKE_RC:-0}" -eq 0 ] || { echo "gh: no pull request found" >&2; exit "$FAKE_RC"; }
printf '%s\n' ${FAKE_LABELS:-}
EOF
chmod +x "${WORK}/bin/gh"
export WORK PATH="${WORK}/bin:${PATH}"

# hook <labels> <tool> <tool_input JSON>: run the hook, return its exit code (2 = blocked).
hook() {
    FAKE_LABELS="$1" python3 -c 'import json,sys; print(json.dumps({"tool_name": sys.argv[1], "tool_input": json.loads(sys.argv[2]), "cwd": "."}))' "$2" "$3" \
        | FAKE_LABELS="$1" python3 "$HOOK"
}
bash_cmd() { python3 -c 'import json,sys; print(json.dumps({"command": sys.argv[1]}))' "$1"; }
blocked() { hook "$1" "$2" "$3"; test $? -eq 2; }
allowed() { hook "$1" "$2" "$3"; }
gh_fails() { (export FAKE_RC=1; "$@"); }
asked_for() { grep -qF -- "$1" "${WORK}/gh.args"; }

echo "Review gate: merges"
check "an ordinary command runs" allowed "" Bash "$(bash_cmd 'git status')"
check "a merge is blocked while the PR carries review-gate" \
    blocked "review-gate" Bash "$(bash_cmd 'gh pr merge 12 --squash')"
check "a merge runs once the maintainer has added review-done" \
    allowed "review-gate review-done" Bash "$(bash_cmd 'gh pr merge 12 --squash')"
check "a merge runs on a PR that was never gated" allowed "bug" Bash "$(bash_cmd 'gh pr merge 12')"
check "a merge hidden after another command is still seen" \
    blocked "review-gate" Bash "$(bash_cmd 'make verify && gh pr merge --auto 12')"
: > "${WORK}/gh.args"
hook "review-gate" Bash "$(bash_cmd 'gh pr merge --subject "fix 99" -R o/r 12')" 2>/dev/null
check "flags with values are not taken for the PR, -R is passed on" asked_for "pr view -R o/r 12 --json"
: > "${WORK}/gh.args"
hook "review-gate" Bash "$(bash_cmd 'gh pr merge')" 2>/dev/null
check "no selector asks for the current branch's PR" asked_for "pr view --json labels"
check "a merge through the REST API is blocked" \
    blocked "review-gate" Bash "$(bash_cmd 'gh api -X PUT repos/o/r/pulls/7/merge')"
check "an MCP merge tool is blocked" \
    blocked "review-gate" mcp__github__merge_pull_request '{"owner":"o","repo":"r","pullNumber":7}'
check "an MCP merge tool that names no PR is blocked" \
    blocked "" mcp__github__merge_pull_request '{"owner":"o","repo":"r"}'
check "when gh cannot read the labels, the merge is blocked (fail closed)" \
    gh_fails blocked "" Bash "$(bash_cmd 'gh pr merge 12')"

echo "Review gate: the review-done label"
check "the agent cannot add review-done" \
    blocked "" Bash "$(bash_cmd 'gh pr edit 12 --add-label review-done')"
check "nor through an MCP tool" \
    blocked "" mcp__github__update_issue '{"issue_number":12,"labels":["review-done"]}'
check "creating the label, alone, is allowed" \
    allowed "" Bash "$(bash_cmd 'gh label create review-done --color 0e8a16 --force')"
check "creating the label cannot smuggle in a second command" \
    blocked "" Bash "$(bash_cmd 'gh label create review-done; gh pr edit 1 --add-label review-done')"
# shellcheck disable=SC2016  # the $( ) is the payload: it must reach the hook unexpanded
check "nor a command substitution" \
    blocked "" Bash "$(bash_cmd 'gh label create review-done -d "$(gh pr edit 1 --add-label review-done)"')"

echo "Plugin shape"
check "plugin.json and marketplace.json are valid JSON" \
    python3 -c 'import json,sys; [json.load(open(f)) for f in sys.argv[1:]]' \
    "${ROOT}/.claude-plugin/plugin.json" "${ROOT}/.claude-plugin/marketplace.json" "${ROOT}/hooks/hooks.json"
check "the Makefile reads its version from plugin.json" \
    test "$(make -s -C "$ROOT" version)" = "$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))["version"])' "${ROOT}/.claude-plugin/plugin.json")"
for skill in kickoff study-component bug-repro review-gate session-end; do
    f="${ROOT}/skills/${skill}/SKILL.md"
    check "skill ${skill}: name matches its folder, description starts with 'Use when'" \
        bash -c "grep -qx 'name: ${skill}' '$f' && grep -q '^description: Use when' '$f'"
done
check "the shipped working modes keep their seven study steps" \
    test "$(grep -cE '^[1-7]\. \*\*' "${ROOT}/skills/kickoff/working-modes.md")" -eq 7

echo "Lint"
if command -v shellcheck >/dev/null; then
    check "shellcheck is clean" shellcheck "${ROOT}/tests/run-tests.sh"
fi
check "the hook parses" python3 -c 'import ast,sys; ast.parse(open(sys.argv[1]).read())' "$HOOK"

printf '\n%d passed, %d failed\n' "$PASSED" "$FAILED"
(( FAILED == 0 ))
