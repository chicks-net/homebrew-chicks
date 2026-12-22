# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Repository Purpose

This is a Homebrew tap repository for distributing Christopher Hicks' software via [Homebrew](https://brew.sh/). Users can install packages from this tap with:

```bash
brew tap chicks-net/chicks
brew install chicks-net/chicks/<formula-name>
```

## Current Formulas

- **chicks-text-tools** - Text manipulation utilities (comify, ruler, roll, closefh)
  - Source: <https://github.com/chicks-net/chicks-home>
  - Depends on `lsof`
  - Formula file: `Formula/chicks-text-tools.rb`

- **chicks-git-tools** - Git/GitHub automation utilities (repos-summary, github_fix_https, apply-ruleset, add-scorecard)
  - Source: <https://github.com/chicks-net/chicks-home>
  - Depends on `git`, `gh`, `jq`
  - Formula file: `Formula/chicks-git-tools.rb`
  - Includes GitHub ruleset templates in `share/chicks-git-tools/rulesets/`

- **chicks-monitoring-tools** - System and network monitoring utilities (watch_constate, watch_zk_conns, host_scanner, haproxy_stats, ip2smokeping)
  - Source: <https://github.com/chicks-net/chicks-home>
  - Runtime requirements: `netstat` (pre-installed on macOS), optional Perl modules (DateTime, Net::Telnet)
  - Formula file: `Formula/chicks-monitoring-tools.rb`

- **google-plus-posts-dumper** - Google+ Takeout to Markdown converter
  - Source: <https://github.com/chicks-net/google-plus-posts-dumper>
  - Depends on `rust` (build-time only)
  - Formula file: `Formula/google-plus-posts-dumper.rb`
  - First Rust-based formula in the tap

- **ctm** - Control Time Machines Corp. network clocks over UDP
  - Source: <https://github.com/chicks-net/ctm>
  - Installs prebuilt binaries from the GitHub release for macOS/Linux
    (amd64/arm64); falls back to `go build` (`go` build-time dep) otherwise
  - Formula file: `Formula/ctm.rb`
  - First formula in the tap to install prebuilt release binaries

- **curses-clock** - Big curses clock drawn with PSF fonts (binary is `cclock`)
  - Source: <https://github.com/chicks-net/curses-clock>
  - Builds the C source with `make install`; depends on `pkgconf` (build), `glib`,
    `json-glib`, and `ncurses` (`uses_from_macos`)
  - Fonts go to `pkgshare/fonts`, compiled in via `FONTDIR`
  - Formula file: `Formula/curses-clock.rb`

- **chicks-desktop** - Meta-package for full desktop environment setup
  - Source: <https://github.com/chicks-net/chicks-home> (tarball used as placeholder; Brewfile and setup script generated inline)
  - Depends on 50+ CLI formulae (agg, bat, git, gh, just, ripgrep, starship, etc.) plus `chicks-git-tools`
  - Installs setup script and Brewfile to `pkgshare`; casks and dotfile setup are handled by the setup script
  - Formula file: `Formula/chicks-desktop.rb`
  - Bundle file: `Brewfile`

## Casks

- **gh-observer** - Terminal UI for watching GitHub Actions workflows
  - Source: <https://github.com/fini-net/gh-observer>
  - Depends on `gh` (formula)
  - Cask file: `Casks/gh-observer.rb`
  - Installed as a GitHub CLI extension via `postflight`
  - The cask's `version` and `sha256` are refreshed by a daily job,
    `.github/workflows/gh-observer-update.yml` (logic in
    `.github/scripts/update-gh-observer-cask.sh`); Renovate cannot do it
    because its Homebrew manager only reads `Formula/` files

## Testing Formulas

The complete formula test suite uses `just` command runner:

```bash
just test-chicks-text-tools
```

This command:

1. Taps `chicks-net/chicks` if not already tapped
2. Copies local formula to tap directory (`$(brew --repository)/Library/Taps/chicks-net/homebrew-chicks`)
3. Installs formula from source: `brew install --build-from-source chicks-net/chicks/chicks-text-tools`
4. Verifies each tool works (comify, ruler, roll)
5. Runs formula test suite: `brew test chicks-text-tools`
6. Runs strict audit: `brew audit --strict --online chicks-text-tools`
7. Runs style check: `brew style Formula/*.rb`

To uninstall:

```bash
just uninstall-chicks-text-tools
```

For chicks-git-tools:

```bash
just test-chicks-git-tools
```

To uninstall:

```bash
just uninstall-chicks-git-tools
```

For chicks-monitoring-tools:

```bash
just test-chicks-monitoring-tools
```

To uninstall:

```bash
just uninstall-chicks-monitoring-tools
```

For google-plus-posts-dumper:

```bash
just test-google-plus-posts-dumper
```

**Note:** This is a Rust project and will take several minutes to compile from source.

To uninstall:

```bash
just uninstall-google-plus-posts-dumper
```

For curses-clock:

```bash
just test-curses-clock
```

To uninstall:

```bash
just uninstall-curses-clock
```

For the gh-observer cask, check for a new upstream release (dry run) or
update the cask and open a PR (what the daily job does):

```bash
just update-gh-observer
```

```bash
just update-gh-observer-pr
```

For chicks-desktop:

```bash
just test-chicks-desktop
```

**Note:** This meta-package depends on 50+ formulae and may take significant time to install.

To uninstall:

```bash
just uninstall-chicks-desktop
```

To run the desktop setup script (installs casks, clones chicks-home, creates symlinks):

```bash
just setup-chicks-desktop
```

To validate the Brewfile without installing:

```bash
just validate-brewfile
```

### Ruby Coverage Harness

`spec/` holds an RSpec suite that loads every formula and cask against a
recording stub of the Homebrew DSL, executing every Ruby line - including
all four os/cpu platform branches via the stub's arch cycling. CI runs it
in `.github/workflows/ruby-tests.yml` and uploads SimpleCov's lcov report
to Codecov with tokenless OIDC auth. It is execution coverage only;
`brew test` remains the source of truth for real behavior. Local run:

```bash
brew install ruby && bundle install && bundle exec rspec
```

## Creating New Formula Files

When adding new Formula files to this tap:

1. Place them in a `Formula/` directory at the repository root
2. Formula files should be named using the formula name (e.g., `foo.rb` for a formula named "foo")
3. Use `brew create <URL>` as a starting point to generate a formula template
4. Test locally with the complete test suite (see Testing section)
5. Add a `just test-<formula-name>` recipe following the pattern in `justfile:16-72`

Key Formula conventions:

- Class names are CamelCase (e.g., `class FooBar < Formula`)
- Use `url` and `sha256` for source downloads
- Define `install` method for installation steps
- Add comprehensive `test do` block to verify installation

## Development Workflow

This repo uses `just` (command runner) for all development tasks. The workflow is command-line based using `just` and the GitHub CLI (`gh`).

### Standard development cycle

1. `just branch <name>` - Create a new feature branch (format: `$USER/YYYY-MM-DD-<name>`)
2. Make changes and commit (last commit message becomes PR title)
3. `just pr` - Create PR, push changes, and watch checks (waits 8s for GitHub API)
4. `just merge` - Squash merge PR, delete branch, return to main, and pull latest
5. `just sync` - Return to main branch and pull latest (escape hatch)

### Additional workflow commands

- `just` or `just list` - Show all available recipes
- `just prweb` - Open current PR in browser
- `just pr_checks` - Watch GitHub Actions checks and display Claude/Copilot reviews
- `just again` - Push changes, update PR description, and re-run checks
- `just pr_update` - Update PR description with current commit list
- `just release <version>` - Create a GitHub release with auto-generated notes
- `just release_age` - Check how long since last release
- `just compliance_check` - Run custom repo compliance checks
- `just shellcheck` - Run shellcheck on all bash scripts in just recipes

## GitHub Actions

Workflows run on PRs and pushes to main:

- **brew-formula-test** - Tests all formulas on ubuntu-latest and macos-latest
- **markdownlint** - Enforces markdown standards using `markdownlint-cli2`
- **checkov** - Security scanning for GitHub Actions
- **actionlint** - Lints GitHub Actions workflow files
- **auto-assign** - Automatically assigns issues/PRs to `chicks-net`
- **claude-code-review** - Claude AI review automation
- **claude** - Additional Claude integration
- **gh-observer-update** - Runs daily (not on PRs or pushes); opens a PR when
  a new `fini-net/gh-observer` release is out
  - Opens the PR with the `GH_OBSERVER_UPDATE_TOKEN` repo secret, because a PR
    opened with the workflow's own token never gets the required checks. The
    upstream release lookup uses the workflow's own token, so the secret's
    token is only ever sent to this repository
  - To create or renew that token: GitHub, Settings, Developer settings,
    Personal access tokens, Fine-grained tokens, Generate new token. Use
    resource owner `chicks-net`, repository access limited to
    `homebrew-chicks`, and repository permissions Contents and Pull
    requests set to read and write. Then store it with
    `gh secret set GH_OBSERVER_UPDATE_TOKEN --repo chicks-net/homebrew-chicks`

Run markdown linting locally: `markdownlint-cli2 **/*.md`

## Architecture Notes

- `.just/` directory contains modular just recipes imported by main justfile:
  - `gh-process.just` - Core git/GitHub workflow (branch, pr, merge, etc.)
  - `compliance.just` - Repository compliance checks
  - `shellcheck.just` - Shell script linting
  - `pr-hook.just` - Optional pre-PR hooks (currently not used)
- `docs/openssf-badge-passing.md` and `docs/openssf-badge-silver.md` are
  copy-paste companions for the OpenSSF Best Practices badge form; update
  them when the evidence they cite changes
- Main branch is `main` (referenced throughout gh-process.just)
- PR descriptions auto-generated from commit messages with "Done" and "Meta" sections
- The tap follows naming convention `homebrew-chicks` which makes it accessible as `chicks-net/chicks`
