# Changelog

All notable changes to this project are documented here.
The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and the project uses [Semantic Versioning](https://semver.org/).

## [Unreleased]

## [0.2.1] - 2026-12-29

### Fixed
- The name review was skipped when the rows were already in `titles.tsv`
  from an earlier run (one that was interrupted, run with `-y` or with
  `--print-names`). The review now lists every file that is about to be
  searched for, with rows added in this run marked `new`.
- The test suite failed in the Nix build sandbox (`nix build` and
  `nix run` of v0.2.0), which has no `/usr/bin/env` for the test stubs.

## [0.2.0] - 2026-12-29

### Changed
- Files that already carry a poster-embed cover are found before anything
  else and left out of the run: they are no longer added to `titles.tsv`,
  shown for review or searched. `--force` still processes them. When every
  file has one, poster-embed exits with "nothing to do".
- An existing `titles.tsv` is no longer rewritten. Rows for new files are
  appended; existing rows, comments and rows for files that are gone stay as
  they are.
- The name review only lists names guessed in the current run.

## [0.1.0] - 2026-11-20

First public release.

### Added
- Guess "Title (Year)" from release-style filenames; guesses are written to
  `posters/titles.tsv` for review and correction.
- Poster search through TMDB (API key), IMDb and the iTunes Store (no key),
  with interactive choice between candidates and manual URL / file fallback.
- Cover embedding for MKV (in place with `mkvpropedit`) and MP4/M4V
  (lossless ffmpeg remux that keeps the file's mtime, permissions, owner and
  hard links).
- Embedded covers are tagged "poster-embed Cover Image": tagged files are
  skipped on re-runs, foreign covers are only replaced after a
  `Y/n/yall` prompt (or with `-y` / `--force`).
- `--reset-all` to strip every embedded image from the MKVs in a directory,
  confirmed per file (`N/y/yall`).
- TMDB key lookup: `-k`, `$TMDB_API_KEY`, or
  `~/.config/poster-embed/api_key`; when none is found the key is asked for,
  checked against TMDB and saved.
- `--version`, man page, bash/zsh/fish completions, Makefile, Arch PKGBUILD
  and Nix flake.

[Unreleased]: https://github.com/code-IM-perfect/poster-embed/compare/v0.2.1...HEAD
[0.2.1]: https://github.com/code-IM-perfect/poster-embed/compare/v0.2.0...v0.2.1
[0.2.0]: https://github.com/code-IM-perfect/poster-embed/compare/v0.1.0...v0.2.0
[0.1.0]: https://github.com/code-IM-perfect/poster-embed/releases/tag/v0.1.0
