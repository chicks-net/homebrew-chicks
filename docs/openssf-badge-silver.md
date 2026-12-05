# Filling Out the OpenSSF Best Practices Silver Badge

This is the silver-tier companion to
[the passing-badge guide](openssf-badge-passing.md). It uses the same
copy-paste format and targets `https://www.bestpractices.dev/projects/NNNNN`.
Silver's first criterion, `achieve_passing`, means none of this matters
until passing is done, so finish that first.

Silver shows **55 criteria**. Eight of them repeat passing-tier criteria or
are satisfied by passing itself, and the form carries them over:
`achieve_passing`, `contribution_requirements`, `report_tracker`,
`tests_documented_added`, `warnings_strict`, `crypto_weaknesses`,
`static_analysis_common_vulnerabilities`, `dynamic_analysis_unsafe`. **Don't
re-enter those.** This doc covers the remaining 47.

Where passing was mostly "paste evidence for what the repo already does,"
silver has teeth. For homebrew-chicks the honest picture is:

- Several documents silver requires don't exist yet (governance, roadmap,
  architecture, security expectations, a threat model). Drafts are below.
  For a tap they're all short, which is the one upside of the product
  being a directory of Ruby files.
- **`access_continuity` is a real problem, not paperwork.** The repo is
  owned by the *personal* account `chicks-net`, and `chicks-net` is the
  only admin. See the TODO section below.
- **Release bundles aren't bit-for-bit repeatable** yet, but the fix is a
  couple of `tar` flags.
- The coverage gate that sinks most projects is a non-event here: the
  RSpec harness reports 100% line coverage of `Formula/` and `Casks/`.
- Everything else is honest Met or N/A with evidence that already exists.

Work top to bottom: the artifacts first (the form needs URLs pointing at
real files), then the pre-checks and TODOs, then the per-criterion tables.

## How the silver form is organized

The form inherits the passing-tier answers, so you'll see the same six
sections with bigger denominators: Basics (17), Change Control (1),
Reporting (3), Quality (19), Security (13), Analysis (2). The answer
semantics are the same as passing: every MUST Met, every SHOULD Met or
Unmet with a justification, every SUGGESTED answered. Save after each
section.

Same rule as before: **(URL)** criteria need a full URL *inside the
justification text*, and the paste-ready text below includes it.
`blob/main/...` in the Evidence column is shorthand for
`https://github.com/chicks-net/homebrew-chicks/blob/main/...`.

Many silver criteria are **conditional MUSTs** ("MUST, if X") that offer
N/A when X doesn't apply. For a tap that compiles nothing of its own,
stores no passwords, and has no GUI, N/A is the honest answer more often
than you'd expect. N/A is a scored answer, not a dodge.

## Create these artifacts first

The form requires URLs for real, public files. These seven items are
prerequisites, and the tables below assume they exist at the paths shown.
Each is a small, separate PR, or bundle them into one "silver paperwork"
PR if you're feeling efficient.

### 1. `docs/GOVERNANCE.md` (covers `governance` + `roles_responsibilities`)

The form explicitly allows governance and roles in one document, and the
criterion details say maintainer-led is fine: "In small projects, this may
be as simple as 'the project owner and lead makes all final decisions.'"
Draft (fix up the succession section once the access-continuity TODO is
settled):

```markdown
# Project Governance

homebrew-chicks is a maintainer-led project. Final decisions on which
formulas the tap carries, how they're built, and what gets merged rest
with the project owner (@chicks-net). Day to day, anyone may propose a
change through an issue or a pull request, and proposals are discussed
openly there before the maintainer accepts or declines them.

## Roles

- **Maintainer / project owner** (@chicks-net): decides scope, reviews
  and merges pull requests, triages issues and security reports, keeps
  formulas current with their upstream releases, and cuts releases.
- **Automation** (Renovate): proposes dependency and upstream-version
  updates as pull requests. A human reviews and merges them.
- **Contributors**: anyone filing issues or opening pull requests,
  following [CONTRIBUTING.md](../.github/CONTRIBUTING.md) and the
  [Code of Conduct](../.github/CODE_OF_CONDUCT.md).

## Succession

If the maintainer is unable to continue, <SUCCESSOR> can administer the
repository: manage issues, merge pull requests, and publish releases.
Releases are fully scripted (`just release`), and signing is keyless
(Sigstore OIDC from the release workflow), so no private signing keys
need to be handed over.

## Disputes

Disagreements are resolved by discussion in the relevant issue or pull
request. If that doesn't produce agreement, the maintainer decides.
```

### 2. `docs/ROADMAP.md` (covers `documentation_roadmap`)

"Need not be detailed," per the criterion details. The open enhancement
issues make a ready-made starting point:

```markdown
# Roadmap

This is a best-effort statement of direction for the next year, not a
commitment. Items may land out of order or get dropped.

## In scope

- New formulas: megamap (#17), sentry_cdu_dumper (#20), and a
  chicks-new-machine bootstrap formula (#11)
- Verify chicks-desktop end to end on a clean macOS install (#101)
- Fix `brew audit` handling for the gh-observer cask (#77)
- Keep up with Homebrew changes: tap trust, new RuboCop cops, and
  `brew audit` rules as they land
- Extend CI so every formula is installed and tested, not just one

## Out of scope

- Submitting these formulas to homebrew-core
- Packaging other people's software; this tap is for the maintainer's
  own projects

## Maintenance

Upstream version bumps, dependency updates, and security fixes continue
regardless of the feature roadmap.
```

### 3. `docs/ARCHITECTURE.md` (covers `documentation_architecture`)

The closest thing today is "Architecture Notes" in CLAUDE.md, which is
aimed at robots and mostly describes the just recipes. A one-page
architecture doc for a tap should cover:

- **What's in the tap**: `Formula/*.rb` (source-built formulas pulling
  tagged tarballs from chicks-home, google-plus-posts-dumper, and ctm;
  ctm also selects prebuilt release binaries per OS/CPU), `Casks/` (the
  gh-observer cask, installed as a gh extension in `postflight`), and
  the `Brewfile` used by chicks-desktop.
- **How a user gets software**: `brew tap` clones this repo over HTTPS
  → `brew install` evaluates the formula → Homebrew downloads the pinned
  `url`, verifies `sha256`, builds or copies into the prefix → `test do`
  blocks verify the result.
- **How changes flow**: PR → CI (Brew Formula, Ruby Tests, linters,
  security scanners) → squash merge → `just release` tags → `release.yml`
  signs the metadata bundle and publishes SLSA provenance.
- **How updates flow**: upstream tags a release → Renovate opens a PR
  bumping `url`/`sha256` → CI → merge.

### 4. Coding standards section in CONTRIBUTING.md (covers `coding_standards` + `coding_standards_enforced`)

Nothing names a style guide today. Add this after "Development
requirements":

```markdown
## Coding standards

Formulas and casks follow the Homebrew Formula Cookbook
(<https://docs.brew.sh/Formula-Cookbook>) and Cask Cookbook
(<https://docs.brew.sh/Cask-Cookbook>), and must pass `brew style`
(Homebrew's RuboCop configuration) and `brew audit --strict --online`.
Shell in just recipes must pass shellcheck (`just shellcheck`), GitHub
Actions workflows must pass actionlint and zizmor, and Markdown must pass
markdownlint (`markdownlint-cli2`). CI enforces all of these.
```

### 5. A "What to expect" section in SECURITY.md (covers `documentation_security`)

SECURITY.md covers reporting but not *what users can and can't expect*.
Add something like:

```markdown
## What to expect

- **Downloads are pinned.** Every formula pins an HTTPS URL and a SHA-256
  checksum, and Homebrew refuses a download that doesn't match. A
  compromised upstream release can't silently change what you install
  without a visible pull request here.
- **Upstream code is upstream's.** This tap packages software; it doesn't
  audit it. Vulnerabilities in the installed tools belong to their own
  projects, and the tap ships fixes by bumping to fixed versions.
- **Installing runs code.** Like any Homebrew tap, installing a formula
  runs its Ruby `install` block with your privileges. Only tap sources
  you trust, and use Homebrew's tap trust (`brew trust --tap`).
- **chicks-desktop changes your system.** Its setup script installs
  casks, clones a repository, and creates dotfile symlinks in your home
  directory. Read it before running it.
- **Release bundles are signed.** Each release's metadata bundle is
  cosign-signed with SLSA provenance; see the README for verification.
```

### 6. `docs/THREAT_MODEL.md` (covers `implement_secure_design` + `assurance_case`)

`assurance_case` is the heaviest silver criterion. It needs a threat
model, identified trust boundaries, an argument that secure design
principles were applied, and an argument that common implementation
weaknesses are countered. For a tap that's a page or two:

- **Trust boundaries**: upstream release tarballs and binaries (GitHub)
  → formula `url`/`sha256` pins; pull requests (including Renovate's) →
  CI → main; main → tagged release → signed bundle; tap repo → user's
  `brew` (tap trust); chicks-desktop setup script → user's home
  directory.
- **STRIDE per boundary**: tampered upstream artifact (countered by
  SHA-256 pins), malicious or confused bump PR (human review, CI, diff
  of the `sha256` line), workflow injection or token theft in CI
  (zizmor, least-privilege `permissions: {}`, harden-runner,
  `persist-credentials: false`, OIDC instead of stored tokens), forged
  release (keyless cosign signature bound to `release.yml` plus SLSA
  provenance), leaked secrets (gitleaks, push protection).
- **Secure design principles**: least privilege (empty global workflow
  permissions, per-job grants), fail-safe defaults (checksum mismatch
  aborts the install; `set -euo pipefail` in recipes), complete
  mediation (every download goes through Homebrew's checksum check),
  economy of mechanism (formulas are declarative; ctm prefers prebuilt
  signed binaries over building).
- **Common weaknesses and countermeasures**: map each to the tool that
  catches it (`brew audit`, `brew style`, zizmor, checkov, actionlint,
  gitleaks, Scorecard).

### 7. Reproducible release bundle (covers `build_repeatable`)

`release.yml` builds the bundle with a plain `tar -czf`, so file mtimes
(set at checkout time) and gzip's embedded timestamp change every run.
Pin them:

```bash
SOURCE_DATE_EPOCH="$(git log -1 --format=%ct)"
tar --sort=name --mtime="@${SOURCE_DATE_EPOCH}" \
  --owner=0 --group=0 --numeric-owner \
  -cf - Formula/*.rb Brewfile README.md | gzip -n > "${BUNDLE}"
```

The runner is ubuntu-latest, so GNU tar flags are fine. Prove it by
building the same tag twice (or locally with GNU tar) and comparing
`sha256sum` output, then mention it in the README's "Verifying releases"
section so the justification has something to point at.

## TODO: `access_continuity`

This MUST has no N/A. The claim you need to be able to make: if the
maintainer is hit by a bus, someone else can administer the repo (manage
issues, accept changes, publish releases) **within a week**.

Today that's not true. The repository belongs to the personal account
`chicks-net`, and `gh api repos/chicks-net/homebrew-chicks/collaborators`
shows `chicks-net` as the only admin. Three ways to fix it, cheapest
first:

1. **Add a trusted collaborator.** On a personal repo, a collaborator can
   manage issues, merge pull requests, push tags, and create releases,
   which is exactly what the criterion lists. The release workflow signs
   keylessly, so nothing secret needs to change hands.
2. **Designate an account successor** in GitHub's personal account
   settings (Settings → Account → Successor settings). That covers the
   "maintainer is gone for good" case, though it's slower to kick in.
3. **Transfer the repo to an organization** (fini-net, say) with more
   than one owner. Most robust, but it changes the tap name users type
   (`chicks-net/chicks` becomes `fini-net/chicks`), so it's a big hammer
   for a small nail.

Pre-drafted justification once option 1 (ideally with option 2) is done:

> If the maintainer is unable to continue, a second trusted collaborator
> with write access can manage issues, merge pull requests, and publish
> releases within a week, and an account successor is designated for the
> owning GitHub account. Releases are fully scripted (`just release`) and
> signed keylessly via Sigstore OIDC, so no private keys need to be
> transferred. See the succession section of
> https://github.com/chicks-net/homebrew-chicks/blob/main/docs/GOVERNANCE.md

Until one of those happens, this stays a **TODO**, and as a MUST it
blocks silver.

## Pre-checks only you can do

- **6 `bus_factor`**: Renovate authored 97 of the last year's commits and
  the maintainer the other 57. The bus factor is 1, and no amount of
  phrasing changes that. It's a SHOULD, so Unmet with a justification
  doesn't block silver.
- **11 `documentation_current`**: do one read-through of the README for
  drift (formula list, tool names, verification commands with their
  example tag) before answering. CLAUDE.md's formula list is a good
  cross-check.
- **17 `vulnerability_report_credit`**: N/A holds only if no
  vulnerability report was *resolved* in the last 12 months. Check the
  inbox as well as GitHub.
- **33 `regression_tests_added50`**: the criterion is "at least 50% of
  bugs fixed in the last six months got regression tests." The last six
  months' fix-ish commits are mostly just-recipe updates and CI pins
  (`git log --since=6.months -i --grep=fix --oneline`), not bugs in the
  formulas. Look at each real bug fix and ask whether it changed a
  `test do` block, a `just test-*` recipe, or a spec. If there were
  genuinely no formula bugs fixed, say so; if there were, count honestly.
- **34 `test_statement_coverage80`**: re-run `bundle exec rspec` and
  check `coverage/.last_run.json` before answering. The number was 100%
  on 2026-12-04.

## Per-criterion answers

Same conventions as the passing guide. Skip anything listed as carried
over at the top of this doc.

### Basics (15 remaining)

| # | Criterion (level) | Answer | Paste-ready justification | Evidence URL |
| --- | --- | --- | --- | --- |
| 1 | `dco` (SHOULD) (URL) | **Unmet, with justification** | The maintainer signs off commits with a DCO `Signed-off-by:` trailer, but sign-off isn't yet required of outside contributors or enforced in CI. Contributions are accepted under the project's GPL-2.0 license through public pull requests, as described in https://github.com/chicks-net/homebrew-chicks/blob/main/.github/CONTRIBUTING.md | `blob/main/.github/CONTRIBUTING.md` |
| 2 | `governance` (MUST) (URL) | Met *(after artifact 1)* | Governance is documented in https://github.com/chicks-net/homebrew-chicks/blob/main/docs/GOVERNANCE.md: a maintainer-led model with open discussion in issues and pull requests and the maintainer as final decider. | `blob/main/docs/GOVERNANCE.md` |
| 3 | `code_of_conduct` (MUST) (URL) | Met | The project adopts the Contributor Covenant, posted at https://github.com/chicks-net/homebrew-chicks/blob/main/.github/CODE_OF_CONDUCT.md | `blob/main/.github/CODE_OF_CONDUCT.md` |
| 4 | `roles_responsibilities` (MUST) (URL) | Met *(after artifact 1)* | Roles and responsibilities (maintainer, automation, contributors) are documented in https://github.com/chicks-net/homebrew-chicks/blob/main/docs/GOVERNANCE.md; governance and roles share one document, which the criterion permits. | `blob/main/docs/GOVERNANCE.md` |
| 5 | `access_continuity` (MUST) (URL) | **TODO** | See the dedicated TODO section above. Depends on adding a collaborator or successor, not on the repo contents. | `blob/main/docs/GOVERNANCE.md` |
| 6 | `bus_factor` (SHOULD) (URL) | **Unmet, with justification** | The bus factor is 1: a single maintainer authors essentially all non-automated commits. The succession section of https://github.com/chicks-net/homebrew-chicks/blob/main/docs/GOVERNANCE.md documents continuity, and the release process is fully scripted and keyless so another person could pick it up. | `blob/main/docs/GOVERNANCE.md` |
| 7 | `documentation_roadmap` (MUST) (URL) | Met *(after artifact 2)* | The roadmap for the next year is at https://github.com/chicks-net/homebrew-chicks/blob/main/docs/ROADMAP.md | `blob/main/docs/ROADMAP.md` |
| 8 | `documentation_architecture` (MUST) (URL) | Met *(after artifact 3)* | The architecture (tap layout, how installs and updates flow, CI and release pipeline) is documented at https://github.com/chicks-net/homebrew-chicks/blob/main/docs/ARCHITECTURE.md | `blob/main/docs/ARCHITECTURE.md` |
| 9 | `documentation_security` (MUST) (URL) | Met *(after artifact 5)* | What users can and can't expect from the tap's security (pinned downloads, upstream responsibility, install-time code execution, signed releases) is documented in https://github.com/chicks-net/homebrew-chicks/blob/main/.github/SECURITY.md | `blob/main/.github/SECURITY.md` |
| 10 | `documentation_quick_start` (MUST) (URL) | Met | The README opens with a two-command quick start: `brew tap chicks-net/chicks` and `brew install chicks-net/chicks/<formula>`, which gets a new user from nothing to working tools in a minute or two: https://github.com/chicks-net/homebrew-chicks/blob/main/README.md | `blob/main/README.md` |
| 11 | `documentation_current` (MUST) | Met *(verify first)* | Documentation lives in the same repository and is updated in the same pull requests as the formulas it describes; adding a formula adds its README section. | `blob/main/README.md` |
| 12 | `documentation_achievements` (MUST) (URL) | Met *(after adding the badge)* | The README front page shows the OpenSSF Scorecard badge and the OpenSSF Best Practices badge, both linked to their project pages: https://github.com/chicks-net/homebrew-chicks/blob/main/README.md | `blob/main/README.md` |
| 13 | `accessibility_best_practices` (SHOULD) | Met | The tap is used entirely through the `brew` command line, which produces plain-text output that works with screen readers, and the installed tools are CLIs. Documentation is plain Markdown rendered by GitHub. | `blob/main/README.md` |
| 14 | `internationalization` (SHOULD) | **Unmet, with justification** | Documentation and tool output are English-only, and no i18n framework is in place. The user-facing surface is small and technical, and localization isn't on the roadmap. | (none) |
| 15 | `sites_password_security` (MUST) | N/A | The project's only site is its GitHub repository; GitHub handles authentication. The project stores no passwords for external users. | (none) |

### Change Control (1 remaining)

| # | Criterion (level) | Answer | Paste-ready justification | Evidence URL |
| --- | --- | --- | --- | --- |
| 16 | `maintenance_or_update` (MUST) | Met | Users always get the current formulas with `brew update && brew upgrade`, a single standard command with no migration steps. SECURITY.md states that security updates ship in new releases with a note in the release notes. | `blob/main/.github/SECURITY.md` |

### Reporting (2 remaining)

| # | Criterion (level) | Answer | Paste-ready justification | Evidence URL |
| --- | --- | --- | --- | --- |
| 17 | `vulnerability_report_credit` (MUST) (URL) | N/A *(verify first)* | No vulnerability reports were resolved in the last 12 months. | (none) |
| 18 | `vulnerability_response_process` (MUST) (URL) | Met *(after the passing-tier SECURITY.md fix)* | The vulnerability response process (private reporting by email or GitHub private vulnerability reporting, a response goal, fixes shipped in a new release with release notes) is documented in https://github.com/chicks-net/homebrew-chicks/blob/main/.github/SECURITY.md | `blob/main/.github/SECURITY.md` |

### Quality (17 remaining)

| # | Criterion (level) | Answer | Paste-ready justification | Evidence URL |
| --- | --- | --- | --- | --- |
| 19 | `coding_standards` (MUST) (URL) | Met *(after artifact 4)* | The coding standards are the Homebrew Formula and Cask Cookbooks plus shellcheck, actionlint, and markdownlint, as documented in https://github.com/chicks-net/homebrew-chicks/blob/main/.github/CONTRIBUTING.md | `blob/main/.github/CONTRIBUTING.md` |
| 20 | `coding_standards_enforced` (MUST) | Met | Enforcement is automatic: CI runs `brew style` across all formulas and `brew audit --strict --online`, actionlint (which runs shellcheck on workflow scripts), zizmor, and markdownlint on every pull request, and fails on findings. | `blob/main/.github/workflows/brew-formula-test.yml` |
| 21 | `build_standard_variables` (MUST) | N/A | The tap compiles nothing itself. When a formula builds upstream source (Rust, Go), Homebrew's build environment (superenv) manages the standard compiler and linker variables; the formulas add no build layer that drops or overrides them. | (none) |
| 22 | `build_preserve_debug` (SHOULD) | N/A | The tap produces no compiled binaries. Debug-information handling for upstream builds is up to Homebrew and the upstream build systems; the formulas don't strip anything. | (none) |
| 23 | `build_non_recursive` (MUST NOT) | Met | There's no recursive build. Each formula is a self-contained Homebrew build, and upstream builds use cargo or go, which have accurate dependency information. | `blob/main/Formula/google-plus-posts-dumper.rb` |
| 24 | `build_repeatable` (MUST) | **Unmet (fixable)** until artifact 7, then Met | Release bundles are built reproducibly: the release workflow sorts entries, pins mtimes to the release commit's timestamp, normalizes ownership, and strips gzip timestamps, so rebuilding a tag yields the same SHA-256. SLSA provenance records each official build. | `blob/main/.github/workflows/release.yml` |
| 25 | `installation_common` (MUST) | Met | Installation and uninstallation use Homebrew, the standard package manager for macOS and widely used on Linux: `brew install` and `brew uninstall`. | `blob/main/README.md` |
| 26 | `installation_standard_variables` (MUST) | N/A | Installation is performed by Homebrew, which honors its own standard prefix configuration (`HOMEBREW_PREFIX`); the formulas install only into Homebrew-provided paths (`bin`, `pkgshare`, etc.) and perform no custom installation that would need DESTDIR. | (none) |
| 27 | `installation_development_quick` (MUST) | Met | A developer is set up with standard commands: `git clone`, `brew install just ruby`, `bundle install`, then `bundle exec rspec` and `just test-<formula>`, as documented in CONTRIBUTING.md and the repository's testing docs. | `blob/main/.github/CONTRIBUTING.md` |
| 28 | `external_dependencies` (MUST) (URL) | Met | External dependencies are listed in machine-readable form: `depends_on` lines in each formula, the Brewfile, and the Ruby test dependencies in https://github.com/chicks-net/homebrew-chicks/blob/main/Gemfile and Gemfile.lock. | `blob/main/Gemfile` |
| 29 | `dependency_monitoring` (MUST) | Met | Renovate monitors formula upstream versions, GitHub Actions, and Ruby gems and opens update pull requests on a weekday schedule. OpenSSF Scorecard checks for known vulnerabilities weekly. | `blob/main/.github/renovate.json` |
| 30 | `updateable_reused_components` (MUST) | Met | Reused components are referenced, not copied: formulas point at pinned upstream releases, and gems come from Gemfile.lock. Updating means changing a version and checksum, which Renovate automates. Nothing is vendored. | `blob/main/.github/renovate.json` |
| 31 | `interfaces_current` (SHOULD) | Met | Deprecated interfaces are replaced as they surface, e.g. adopting new Homebrew RuboCop cops (#137) and replacing SimpleCov's deprecated `add_filter` (#166). | `https://github.com/chicks-net/homebrew-chicks/pull/166` |
| 32 | `automated_integration_testing` (MUST) | Met | Every pull request and push to main runs automated tests in CI: the RSpec harness across all formulas and casks, and a from-source install plus `brew test` and `brew style` on Ubuntu and macOS. Results are reported on every commit. | `blob/main/.github/workflows/ruby-tests.yml` |
| 33 | `regression_tests_added50` (MUST) | **Verify, then answer** | At least 50% of the bugs fixed in the last six months came with regression tests (formula `test do` changes, just test recipes, or specs). Replace this with the actual count from the pre-check audit. | `https://github.com/chicks-net/homebrew-chicks/commits/main/` |
| 34 | `test_statement_coverage80` (MUST) | Met | SimpleCov reports 100% line coverage of Formula/ and Casks/ from the RSpec harness, which loads every formula and cask against a stub of the Homebrew DSL and cycles through all OS/CPU platform branches. Coverage is uploaded to Codecov on every CI run. | `blob/main/spec/spec_helper.rb` |
| 35 | `test_policy_mandated` (MUST) | Met *(after the passing-tier CONTRIBUTING.md fix)* | CONTRIBUTING.md has a formal written policy requiring tests for new and changed formulas and casks, and CI must pass before merge. | `blob/main/.github/CONTRIBUTING.md` |

### Security (12 remaining)

| # | Criterion (level) | Answer | Paste-ready justification | Evidence URL |
| --- | --- | --- | --- | --- |
| 36 | `implement_secure_design` (MUST) | Met *(after artifact 6)* | The threat model's secure design section maps each principle to the implementation: least privilege (empty global workflow permissions with per-job grants), fail-safe defaults (checksum mismatch aborts installs), complete mediation (every download goes through Homebrew's SHA-256 check), and economy of mechanism (declarative formulas). | `blob/main/docs/THREAT_MODEL.md` |
| 37 | `crypto_algorithm_agility` (SHOULD) | **Unmet, with justification** | The tap's only crypto is SHA-256 checksums, whose algorithm is fixed by Homebrew, and Sigstore signing, whose algorithm is fixed by Sigstore. The project consumes crypto rather than providing it, so there's no algorithm choice to expose. | (none) |
| 38 | `crypto_credential_agility` (MUST) | Met | No credentials are stored in the repository. CI uses per-run OIDC tokens (Codecov, Sigstore) and GitHub Actions secrets, so credentials can be rotated without any code change. | `blob/main/.github/workflows/ruby-tests.yml` |
| 39 | `crypto_used_network` (SHOULD) | Met | All network traffic is HTTPS: tap cloning, formula downloads, and release assets all come from GitHub over TLS. No formula uses a plain HTTP URL. | `blob/main/Formula/ctm.rb` |
| 40 | `crypto_tls12` (SHOULD) | Met | All downloads go to GitHub, which only accepts TLS 1.2 or later. | (none) |
| 41 | `crypto_certificate_verification` (MUST) | Met | Homebrew downloads with curl and git, both of which verify TLS certificates by default; no formula disables verification. | `blob/main/Formula/ctm.rb` |
| 42 | `crypto_verification_private` (MUST) | Met | Certificate verification happens during the TLS handshake, before any request is sent, and is never disabled; the tap sends no private data in requests in any case. | (none) |
| 43 | `signed_releases` (MUST) | Met | Every release bundle is signed with a keyless cosign Sigstore signature and carries SLSA Level 3 provenance and GitHub build attestations. The README documents how to verify each. No private signing keys exist on distribution sites. | `blob/main/README.md` |
| 44 | `version_tags_signed` (SUGGESTED) | **Future** | Release tags aren't signed. Release bundles are signed three ways (see signed_releases). Signing tags with gitsign or SSH keys is a reasonable future step. | (none) |
| 45 | `input_validation` (MUST) | Met | The tap's untrusted inputs are downloaded artifacts, and every one is checked against an allowlist of exactly one value: the pinned SHA-256 in the formula. Formula and cask names are validated by Homebrew before any code runs. | `blob/main/Formula/ctm.rb` |
| 46 | `hardening` (SHOULD) | Met | Hardening measures: SHA-256-pinned downloads; SHA-pinned GitHub Actions; empty global workflow permissions with per-job grants; step-security/harden-runner; `persist-credentials: false` checkouts; OIDC instead of stored tokens; secret scanning with push protection; Homebrew tap trust documented in the README. | `blob/main/.github/workflows/release.yml` |
| 47 | `assurance_case` (MUST) (URL) | Met *(after artifact 6)* | The assurance case is https://github.com/chicks-net/homebrew-chicks/blob/main/docs/THREAT_MODEL.md. It covers the threat model (STRIDE per trust boundary), the trust boundaries (upstream artifacts, pull requests, CI, releases, the user's Homebrew), the argument that secure design principles are applied, and the argument that common weaknesses are countered. | `blob/main/docs/THREAT_MODEL.md` |

### Analysis (0 remaining)

Complete. Both criteria carry over as Met from passing.

## After you submit

- Section counters should read full. The project page flips from
  "passing" to "silver" once every MUST is Met, which realistically means
  after the access-continuity fix and the reproducible-bundle change.
- The badge image updates on its own to show the level; the README snippet
  doesn't change.
- Revisit triggers specific to silver: a resolved vulnerability report
  needs reporter credit (17), a new formula without tests makes the test
  policy claims stale (33-35), and losing the second collaborator means
  re-confirming `access_continuity` (5).
- Gold exists, but one thing at a time. Gold adds two-person review on
  most changes and a bus factor of at least 2, which a one-person tap
  can't honestly claim yet.
