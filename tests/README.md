# Tests

`run-tests.sh` is what `make test` and CI run: fast, offline, no credential.

- **The review-gate hook**, against a fake `gh` on `PATH` that prints chosen labels. Each check's
  name says what it proves; with a hook that allows everything, 18 of them fail.
- **The plugin's shape**: valid manifests, the version the `Makefile` reads, each skill's front
  matter, the seven study steps in the shipped working modes.

The skills' behaviour is tested separately, with real agents, in [`evals/`](../evals/README.md)
(`make integration-test`).
