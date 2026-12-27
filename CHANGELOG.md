[English](CHANGELOG.md) | [Português (Brasil)](CHANGELOG.pt-BR.md)

# Changelog

All notable changes to this project are documented in this file.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

### Added

- Documentation (`@moduledoc`, `@doc`, `@spec` and comments) for the email,
  password and video URL modules.
- Doctests for the documentation examples.
- Claude skill in `skills/skeleton-cast-lib`.
- ExDoc as a development dependency (`mix docs`).
- Brazilian Portuguese versions of the README, the changelog and the skill
  documents. English is the primary language.

### Changed

- README rewritten, with installation from GitHub and usage examples.
- `mix.lock` updated (Ecto 3.4.5 → 3.15.0), because the old version does not
  compile on Elixir 1.20. The version requirements in `mix.exs` did not change.
