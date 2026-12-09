<!--
Copyright (c) 2026 onyks-os
SPDX-License-Identifier: MIT
-->

# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

### Changed

### Deprecated

### Removed

### Fixed

### Security

## [0.1.0] - 2026-12-09

### Added

- The `dev-playbook` marketplace and plugin.
- Skills: `kickoff`, `study-component`, `bug-repro`, `review-gate`, `session-end`.
- The working modes (`skills/kickoff/working-modes.md`), appended to `AGENTS.md` by `kickoff`.
- The review-gate hook: no agent merge on a pull request labelled `review-gate` until the maintainer
  adds `review-done`.
- Skill evals in `evals/`, with baseline results.
- Initial project scaffold generated from
  [OpenSSFTemplate](https://github.com/onyks-os/OpenSSFTemplate).

[Unreleased]: https://github.com/onyks-os/dev-playbook/compare/v0.1.0...HEAD
[0.1.0]: https://github.com/onyks-os/dev-playbook/releases/tag/v0.1.0
