# Filling Out the OpenSSF Best Practices Badge (Passing)

This is a copy-paste companion for working through the badge form at
`https://www.bestpractices.dev/projects/NNNNN` (swap in the real project
number once homebrew-chicks is registered; see
[Before you start](#before-you-start)). Once passing is in the bag,
[the silver-tier companion](openssf-badge-silver.md) covers the next level.

The goal here is the classic **passing** badge. The project page also shows
"Baseline Level 1/2/3" meters. That's a separate, newer OpenSSF Baseline
initiative and out of scope for this document.

The format is borrowed from the guides written for
[fini-net/gh-observer](https://github.com/fini-net/gh-observer) and
DNSControl. A Homebrew tap is a slightly odd fit for a form written with
compiled software in mind: the "product" here is a pile of Ruby formula
files plus some shell glue, and the actual programs live upstream. That
means more N/A answers in the crypto section than usual, and a couple of
places where "build" really means "`brew install --build-from-source`."
That's fine. N/A is a scored answer, not a dodge.

The tap already does most of what passing asks for: signed releases with
SLSA provenance, gitleaks, zizmor, checkov, Scorecard, and `brew audit
--strict` on every formula. There are two real gaps, listed in
[Fix these before you submit](#fix-these-before-you-submit). Handle those
first, or you'll be clicking **Unmet** on a MUST.

## Before you start

homebrew-chicks isn't registered on bestpractices.dev yet (as of
2026-12-04, a search for it comes back empty). Register it with the
`chicks-net` GitHub account:

1. Log in at <https://www.bestpractices.dev/> with GitHub.
2. Click **Get Your Badge Now!** and enter
   `https://github.com/chicks-net/homebrew-chicks`.
3. Note the project number it assigns. Both guides use `NNNNN` as a
   placeholder, so search and replace it once you have the real one.

The site auto-fills a surprising number of answers from the repository.
Check every auto-filled answer against this guide rather than trusting the
robot.

## How the form works

- Log in at <https://www.bestpractices.dev/> as `chicks-net`, open the
  project page, and click **Edit**.
- The passing tier has 67 criteria in six sections: Basics (13), Change
  Control (9), Reporting (8), Quality (13), Security (16), Analysis (8).
  The section counters (`0/13`, etc.) tell you what's left.
- Each criterion takes one of four answers: **Met**, **Unmet**, **N/A**
  (where offered), or **Future**. To earn the passing badge, every MUST and
  MUST NOT criterion has to be Met. Every SHOULD has to be Met, *or* Unmet
  with a justification. Every SUGGESTED criterion has to be answered (Met,
  Unmet, or Future).
- Criteria tagged **(URL)** below require a URL *inside the justification
  text*. The form won't accept a Met answer for those without one. The
  paste-ready justifications already include the full URL, so paste the
  whole thing.
- The Evidence URL column uses `blob/main/...` as shorthand for
  `https://github.com/chicks-net/homebrew-chicks/blob/main/...`. Stick
  with `blob/main/...` links so they keep working as the code moves.
- Save after each section. The form is long, and its session timeout is
  not something you want to discover the hard way. (Ask me how I know.)
- If a justification is a general comment rather than a rationale, start
  it with `//` and a space.

## Fix these before you submit

Two repo gaps touch MUST criteria. Each is a small, separate PR.

- **No written test policy (criteria 38 and 40).** Every formula ships
  with a `test do` block and a `just test-<formula>` recipe, and the RSpec
  harness loads every formula and cask in CI, but nothing *says* that's
  the rule. The testing workflow lives in CLAUDE.md, which is written for
  robots. Add a short section to `.github/CONTRIBUTING.md`, something
  like:

  ```markdown
  ## Testing

  Every formula and cask must have automated tests, and pull requests
  that add or substantially change one must add or update them:

  - a `test do` block in the formula that exercises the installed tools
  - a `just test-<formula-name>` recipe that installs from source, runs
    the tools, and runs `brew test`, `brew audit --strict --online`, and
    `brew style`
  - the RSpec coverage harness in `spec/` must still load it cleanly
    (`bundle exec rspec`)

  Bug fixes should include a test that fails without the fix where that's
  practical. CI must pass before a pull request is merged.
  ```

  While you're in there, add `brew`, `ruby`, and `bundler` to the
  "Development requirements" list. It currently names only `just`, `gh`,
  and `bash`, which is how you build the PR workflow, not the formulas.
- **SECURITY.md has no response goal (criteria 28-30, and silver).**
  The email disclosure channel satisfies "private reporting," but there's
  no stated timeline and GitHub's private vulnerability reporting is
  *disabled* on the repo. Turn it on (Settings → Code security → Private
  vulnerability reporting), add it to SECURITY.md as the preferred
  channel alongside the email address, and state a goal like "initial
  response within 14 days." That last sentence is what criterion 30 and
  silver's `vulnerability_response_process` actually measure.

Two hygiene items that don't block the badge, but that you shouldn't
accidentally cite as evidence:

- **`brew-formula-test.yml` only runs `just test-chicks-text-tools`.** CI
  does *not* install every formula on every PR. What CI does cover is
  `brew style Formula/*.rb` (inside that recipe) and the RSpec harness
  across every formula and cask. The tables below are worded around that
  on purpose. Don't claim CI installs everything.
- **Issue #77** (`brew audit` fails on the gh-observer cask) is open. It's
  a test-recipe bug, not a security issue, but it's the kind of thing a
  reviewer clicks on.

## Verify before you answer

These criteria make claims that only the maintainer can confirm. Spend
five minutes on each before clicking the radio button. The badge is
self-certified, so honesty is the whole product:

- **13 `maintained`**: is there a release and reasonable commit activity
  within roughly the last year? (At time of writing: v1.2 shipped
  2026-11-21, so yes, comfortably.)
- **25 `report_responses` / 26 `enhancement_responses`**: scan the issue
  list for the last 2–12 months. Have most reports and requests gotten
  some reply, even if the reply was "no"? Almost every issue so far was
  filed by the maintainer as a to-do list, so this is easy, but it's
  still worth a look.
- **30 `vulnerability_report_response`**: N/A only holds if no one has
  reported a vulnerability in the last 6 months. Check the inbox as well
  as GitHub (once private reporting is on).
- **57 `vulnerabilities_fixed_60_days`**: confirm there's no publicly
  known vulnerability in the tap itself older than 60 days. Vulnerabilities
  in upstream tools belong to those projects, but if a formula pins a
  known-vulnerable upstream version, bump it before answering.
- **62 `static_analysis_fixed`**: as of this writing the open code
  scanning alerts are Scorecard posture items (BranchProtection,
  CodeReview, Fuzzing, PinnedDependencies, CIIBestPractices) and three
  zizmor `artipacked` *notes*. None is a medium-or-higher vulnerability in
  the tap's code. Confirm that still holds on the
  [code scanning page](https://github.com/chicks-net/homebrew-chicks/security/code-scanning).
  Fixing the zizmor notes (add `persist-credentials: false` to the
  remaining checkouts) is a five-minute job if you want a clean slate.

## Quick facts for the General section

These are the short-answer fields at the top of the Basics section, before
the scored criteria.

| Field | Answer |
| --- | --- |
| Human-readable name | `homebrew-chicks` |
| Brief description | `Homebrew tap for Christopher Hicks' software: text, git/GitHub, and monitoring utilities, ctm, google-plus-posts-dumper, the gh-observer cask, and a desktop-setup meta-package.` |
| Project URL | `https://github.com/chicks-net/homebrew-chicks` |
| VCS repository URL | `https://github.com/chicks-net/homebrew-chicks` (same thing, and that's fine) |
| License | `GPL-2.0-only` (pick it from the SPDX dropdown; GitHub detects the LICENSE as GPL-2.0) |
| Implementation languages | `Ruby, Shell` |
| CPE name | Leave blank. There's no CPE entry for this project. |

## Basics (13 criteria)

| # | Criterion (level) | Answer | Paste-ready justification | Evidence URL |
| --- | --- | --- | --- | --- |
| 1 | `description_good` (MUST) | Met | The README explains that this is a Homebrew tap for installing the maintainer's software, then describes each formula and cask: what the tools do and how to install them. | `blob/main/README.md` |
| 2 | `interact` (MUST) | Met | The README documents how to obtain the software (`brew tap` and `brew install` commands for each formula), how to give feedback (GitHub issues, with feedback explicitly welcomed), and how to contribute (links to the Code of Conduct and CONTRIBUTING.md). | `blob/main/README.md` |
| 3 | `contribution` (MUST) (URL) | Met | Contributions go through GitHub pull requests and the issue tracker. The step-by-step process is documented at https://github.com/chicks-net/homebrew-chicks/blob/main/.github/CONTRIBUTING.md | `blob/main/.github/CONTRIBUTING.md` |
| 4 | `contribution_requirements` (SHOULD) (URL) | Met *(after the CONTRIBUTING.md fix)* | The requirements for acceptable contributions are in https://github.com/chicks-net/homebrew-chicks/blob/main/.github/CONTRIBUTING.md: discuss major changes in an issue first, follow the Code of Conduct, include tests for new or changed formulas, and pass CI (brew style, brew audit, RSpec, linters). | `blob/main/.github/CONTRIBUTING.md` |
| 5 | `floss_license` (MUST) | Met | Released under the GNU GPL version 2, which is OSI-approved and FSF-free. | `blob/main/LICENSE` |
| 6 | `floss_license_osi` (SUGGESTED) | Met | GPL-2.0 is approved by the Open Source Initiative. | `blob/main/LICENSE` |
| 7 | `license_location` (MUST) (URL) | Met | The license is in the standard top-level LICENSE file: https://github.com/chicks-net/homebrew-chicks/blob/main/LICENSE | `blob/main/LICENSE` |
| 8 | `documentation_basics` (MUST) | Met | The README covers tapping, installing each formula and cask, usage examples for the bundled tools and rulesets, the chicks-desktop setup script, Homebrew tap trust, and how to verify release signatures and SLSA provenance. | `blob/main/README.md` |
| 9 | `documentation_interface` (MUST) | Met | The external interface is the tap itself (`brew tap`, `brew install chicks-net/chicks/<name>`) plus the installed tools. The README documents every formula and cask with install commands and usage, and the formulas themselves are standard Homebrew DSL. | `blob/main/README.md` |
| 10 | `sites_https` (MUST) | Met | The repository, release downloads, and every formula `url` are GitHub HTTPS URLs. | `https://github.com/chicks-net/homebrew-chicks` |
| 11 | `discussion` (MUST) | Met | Discussion happens in GitHub issues and pull requests: searchable, URL-addressable, open to new participants, and usable without proprietary client software. | `https://github.com/chicks-net/homebrew-chicks/issues` |
| 12 | `english` (SHOULD) | Met | All documentation, code comments, and issue discussions are in English. | `blob/main/README.md` |
| 13 | `maintained` (MUST) | Met *(verify first)* | The project is actively maintained: 12 tagged releases (v0.1 through v1.2, the latest on 2026-11-21), regular commits, and Renovate keeps formulas and workflows current. | `https://github.com/chicks-net/homebrew-chicks/releases` |

## Change Control (9 criteria)

| # | Criterion (level) | Answer | Paste-ready justification | Evidence URL |
| --- | --- | --- | --- | --- |
| 14 | `repo_public` (MUST) | Met | The source repository is publicly readable on GitHub. | `https://github.com/chicks-net/homebrew-chicks` |
| 15 | `repo_track` (MUST) | Met | Git records what changed, who changed it, and when for every commit. | `https://github.com/chicks-net/homebrew-chicks/commits/main/` |
| 16 | `repo_interim` (MUST) | Met | All work happens on public per-PR branches that are squash-merged to main, so every interim version between releases is public. | `https://github.com/chicks-net/homebrew-chicks/commits/main/` |
| 17 | `repo_distributed` (SUGGESTED) | Met | The project uses git. | `https://github.com/chicks-net/homebrew-chicks` |
| 18 | `version_unique` (MUST) | Met | Every release has a unique version identifier and a matching git tag (v0.1 through v1.2). | `https://github.com/chicks-net/homebrew-chicks/tags` |
| 19 | `version_semver` (SUGGESTED) | Met | Tags use `vMAJOR.MINOR` semantic-versioning style, and the release workflow only triggers on `v*` tags. | `blob/main/.github/workflows/release.yml` |
| 20 | `version_tags` (SUGGESTED) | Met | Every release is identified by a git tag, and pushing that tag is what triggers the signing and provenance workflow. | `https://github.com/chicks-net/homebrew-chicks/tags` |
| 21 | `release_notes` (MUST) (URL) | Met | Every release has human-readable release notes on the GitHub releases page (https://github.com/chicks-net/homebrew-chicks/releases), generated from merged pull requests by `gh release create --generate-notes` via the `just release` recipe. | `https://github.com/chicks-net/homebrew-chicks/releases` |
| 22 | `release_notes_vulns` (MUST, N/A) | N/A | No publicly known vulnerabilities (no CVEs or published GitHub advisories) have been fixed in any release of this tap. | `https://github.com/chicks-net/homebrew-chicks/security/advisories` |

## Reporting (8 criteria)

| # | Criterion (level) | Answer | Paste-ready justification | Evidence URL |
| --- | --- | --- | --- | --- |
| 23 | `report_process` (MUST) (URL) | Met | Bug reports go through the GitHub issue tracker, with issue templates, as described in https://github.com/chicks-net/homebrew-chicks/blob/main/.github/CONTRIBUTING.md. Security-sensitive reports follow SECURITY.md. | `https://github.com/chicks-net/homebrew-chicks/issues` |
| 24 | `report_tracker` (SHOULD) | Met | The GitHub issue tracker is used for individual issues. | `https://github.com/chicks-net/homebrew-chicks/issues` |
| 25 | `report_responses` (MUST) | Met *(verify first)* | The maintainer acknowledges and triages the majority of bug reports; responses need not include fixes. | `https://github.com/chicks-net/homebrew-chicks/issues?q=is%3Aissue` |
| 26 | `enhancement_responses` (SHOULD) | Met *(verify first)* | The maintainer responds to enhancement requests, including ones that get declined with a rationale. Formula requests are tracked as enhancement issues. | `https://github.com/chicks-net/homebrew-chicks/issues?q=is%3Aissue+label%3Aenhancement` |
| 27 | `report_archive` (MUST) (URL) | Met | Issues and pull requests are publicly archived and searchable at https://github.com/chicks-net/homebrew-chicks/issues?q= | `https://github.com/chicks-net/homebrew-chicks/issues?q=` |
| 28 | `vulnerability_report_process` (MUST) (URL) | Met | The vulnerability reporting process is published in https://github.com/chicks-net/homebrew-chicks/blob/main/.github/SECURITY.md | `blob/main/.github/SECURITY.md` |
| 29 | `vulnerability_report_private` (MUST) (URL) | Met | Vulnerabilities can be reported privately by email (and, once enabled, through GitHub private vulnerability reporting), as documented in the Confidential Disclosure section of https://github.com/chicks-net/homebrew-chicks/blob/main/.github/SECURITY.md | `blob/main/.github/SECURITY.md` |
| 30 | `vulnerability_report_response` (MUST, N/A) | N/A *(verify first)* | No vulnerability reports have been received in the last 6 months. | (none) |

## Quality (13 criteria)

| # | Criterion (level) | Answer | Paste-ready justification | Evidence URL |
| --- | --- | --- | --- | --- |
| 31 | `build` (MUST) | Met | Formulas are built and installed from modified source with `brew install --build-from-source chicks-net/chicks/<formula>`; each `just test-<formula>` recipe copies the local formula into the tap and does exactly that. | `blob/main/justfile` |
| 32 | `build_common_tools` (SUGGESTED) | Met | Built with Homebrew itself, the standard package manager this tap targets; task automation uses `just`, a widely used FLOSS command runner. | `blob/main/justfile` |
| 33 | `build_floss_tools` (SHOULD) | Met | The whole toolchain (Homebrew, Ruby, Bundler, RSpec, just, bash) is FLOSS. | `blob/main/Gemfile` |
| 34 | `test` (MUST) | Met | Two FLOSS test suites: each formula's `test do` block runs via `brew test`, driven by `just test-<formula>` recipes that also install from source and smoke-test every tool; and an RSpec harness (`bundle exec rspec`) that loads every formula and cask against a stub of the Homebrew DSL. Both are documented. | `blob/main/justfile` |
| 35 | `test_invocation` (SHOULD) | Met | Standard invocations: `brew test <formula>` (wrapped by `just test-<formula>`) and `bundle exec rspec`. | `blob/main/justfile` |
| 36 | `test_most` (SUGGESTED) | Met | The RSpec harness executes 100% of formula and cask lines, including all four OS/CPU platform branches. Every formula has a `test do` block that exercises its installed tools. | `blob/main/spec/formula_spec.rb` |
| 37 | `test_continuous_integration` (SUGGESTED) | Met | CI runs the RSpec harness (with Codecov upload) on every pull request and push to main that touches formulas, casks, or specs, and the Brew Formula workflow installs and tests a formula and runs `brew style` across all formulas on Ubuntu and macOS. | `blob/main/.github/workflows/ruby-tests.yml` |
| 38 | `test_policy` (MUST) | **TODO** (Met after the CONTRIBUTING.md fix) | CONTRIBUTING.md requires that new or substantially changed formulas and casks come with automated tests: a `test do` block, a `just test-<formula>` recipe, and a clean RSpec harness run. | `blob/main/.github/CONTRIBUTING.md` |
| 39 | `tests_are_added` (MUST) | Met | Recent major additions shipped with tests: the ctm formula (#76) added its `test do` block and a `just test-ctm` recipe in the same PR, and the RSpec coverage harness (#158) brought tests for every existing formula and cask. | `https://github.com/chicks-net/homebrew-chicks/pull/76` |
| 40 | `tests_documented_added` (SUGGESTED) | Met *(after the CONTRIBUTING.md fix)* | The testing policy is written down in CONTRIBUTING.md's Testing section. | `blob/main/.github/CONTRIBUTING.md` |
| 41 | `warnings` (MUST) | Met | `brew style` (Homebrew's RuboCop configuration) and `brew audit --strict --online` check every formula; shellcheck checks the shell in just recipes (`just shellcheck`); actionlint, zizmor, checkov, and markdownlint check workflows and docs in CI. | `blob/main/justfile` |
| 42 | `warnings_fixed` (MUST) | Met | Style, audit, and lint findings fail the corresponding CI checks and get fixed before merge; for example, #137 fixed findings from a newly added Homebrew RuboCop cop. | `https://github.com/chicks-net/homebrew-chicks/pull/137` |
| 43 | `warnings_strict` (SUGGESTED) | Met | Formulas are held to Homebrew's strictest settings: `brew audit --strict --online` plus the full `brew style` cop set, with new cops adopted as Homebrew adds them. | `blob/main/justfile` |

## Security (16 criteria)

| # | Criterion (level) | Answer | Paste-ready justification | Evidence URL |
| --- | --- | --- | --- | --- |
| 44 | `know_secure_design` (MUST) | Met | The maintainer has decades of system administration and security operations experience and applies secure design throughout: every download pinned by SHA-256, keyless-signed releases with SLSA provenance, least-privilege workflow permissions, harden-runner on CI jobs, `persist-credentials: false` checkouts, and OIDC instead of long-lived tokens. | `blob/main/.github/workflows/release.yml` |
| 45 | `know_common_errors` (MUST) | Met | The common errors for a package tap are supply-chain errors: unpinned or plaintext downloads, workflow injection, over-privileged CI tokens, and leaked secrets. Each is countered: `brew audit` rejects unpinned or non-HTTPS sources, zizmor and checkov flag workflow injection and excessive permissions, and gitleaks scans for secrets. | `blob/main/.github/workflows/zizmor.yml` |
| 46 | `crypto_published` (MUST) | Met | The only cryptography in use is published and standard: SHA-256 checksums for every formula download, and Sigstore (ECDSA P-256) keyless signatures for releases. There's no homegrown crypto. | `blob/main/Formula/ctm.rb` |
| 47 | `crypto_call` (MUST) | Met | Crypto is never reimplemented: Homebrew performs SHA-256 verification of downloads, and cosign/Sigstore performs release signing. | `blob/main/.github/workflows/release.yml` |
| 48 | `crypto_floss` (MUST) | Met | Every cryptographic implementation used (Homebrew's checksum verification, cosign/Sigstore) is FLOSS. | `blob/main/.github/workflows/release.yml` |
| 49 | `crypto_keylength` (MUST, N/A) | N/A | The project generates and manages no cryptographic keys. Release signing is Sigstore keyless, using short-lived certificates. | (none) |
| 50 | `crypto_working` (MUST, N/A) | Met | No broken algorithms are used: downloads are verified with SHA-256 and releases are signed with ECDSA P-256 via Sigstore. | `blob/main/Formula/ctm.rb` |
| 51 | `crypto_weaknesses` (MUST, N/A) | Met | Nothing depends on algorithms with known serious weaknesses (no MD5 or SHA-1); Homebrew requires SHA-256 for formula checksums. | `blob/main/Formula/ctm.rb` |
| 52 | `crypto_pfs` (MUST, N/A) | N/A | The tap implements no network protocol. Downloads are performed by Homebrew over HTTPS to GitHub, which negotiates ephemeral key exchange. | (none) |
| 53 | `crypto_password_storage` (MUST, N/A) | N/A | The project doesn't authenticate users or store passwords. | (none) |
| 54 | `crypto_random` (MUST, N/A) | N/A | The project generates no keys or nonces. | (none) |
| 55 | `delivery_mitm` (MUST) | Met | The tap is delivered by git over HTTPS from GitHub. Every formula pins an HTTPS `url` and a `sha256`, and Homebrew refuses any download whose checksum doesn't match. Release bundles are also cosign-signed with SLSA provenance. | `blob/main/README.md` |
| 56 | `delivery_unsigned` (MUST NOT) | Met | Hashes are never fetched over plain HTTP: formula checksums live in the formula files themselves (delivered via git over HTTPS), and release checksums and signatures are published only on the HTTPS GitHub releases page. | `blob/main/README.md` |
| 57 | `vulnerabilities_fixed_60_days` (MUST) | Met *(verify first)* | There are no unpatched vulnerabilities of medium or higher severity that have been publicly known for more than 60 days. Renovate proposes upstream version bumps for formulas and actions on a weekday schedule. | `blob/main/.github/renovate.json` |
| 58 | `vulnerabilities_critical_fixed` (SHOULD) | Met | Critical vulnerabilities are fixed rapidly; SECURITY.md commits to shipping security updates in new releases with a note in the release notes. None have been reported. | `blob/main/.github/SECURITY.md` |
| 59 | `no_leaked_credentials` (MUST NOT) | Met | No valid private credentials are in the repository. gitleaks scans the full git history on every push and pull request, GitHub secret scanning with push protection is enabled, and CI uses OIDC rather than stored tokens wherever possible. | `blob/main/.github/workflows/gitleaks.yml` |

## Analysis (8 criteria)

| # | Criterion (level) | Answer | Paste-ready justification | Evidence URL |
| --- | --- | --- | --- | --- |
| 60 | `static_analysis` (MUST) | Met | Static analysis runs on every push and pull request: `brew style` (RuboCop) and `brew audit --strict` for the Ruby formulas, zizmor, checkov, and actionlint for workflows, and gitleaks for secrets. OpenSSF Scorecard runs weekly. | `blob/main/.github/workflows/zizmor.yml` |
| 61 | `static_analysis_common_vulnerabilities` (SUGGESTED) | Met | zizmor and checkov look for common vulnerability classes in the CI/CD code (template injection, credential persistence, excessive permissions, unpinned actions), with results in GitHub code scanning. | `blob/main/.github/workflows/zizmor.yml` |
| 62 | `static_analysis_fixed` (MUST) | Met *(verify first)* | Findings are triaged in GitHub code scanning. No medium or higher severity exploitable vulnerabilities are open; the remaining alerts are Scorecard posture items and informational notes. | `https://github.com/chicks-net/homebrew-chicks/security/code-scanning` |
| 63 | `static_analysis_often` (SUGGESTED) | Met | Static analysis runs on every push to main and every pull request, plus a weekly Scorecard run. | `blob/main/.github/workflows/scorecards.yml` |
| 64 | `dynamic_analysis` (SUGGESTED) | **Unmet, with justification** | The tap is declarative Ruby metadata and short shell scripts; there's no fuzzing or other dynamic analysis tool in use. Real behavior is checked by installing formulas from source and running `brew test` on macOS and Linux. Fuzzing applies to the upstream projects, several of which do it. | (none) |
| 65 | `dynamic_analysis_unsafe` (SUGGESTED, N/A) | N/A | The tap is written in Ruby and shell, both memory-safe. Compiled code (Go, Rust) belongs to the upstream projects. | `blob/main/Formula/ctm.rb` |
| 66 | `dynamic_analysis_enable_assertions` (SUGGESTED) | **Unmet, with justification** | No dynamic analysis tool is used (see dynamic_analysis), so there's no assertion-enabled analysis build. Shell recipes run with `set -euo pipefail` so failures stop immediately. | (none) |
| 67 | `dynamic_analysis_fixed` (MUST, N/A) | N/A | No dynamic analysis is performed, so there are no dynamic-analysis findings to fix. | (none) |

## After you submit

- Replace every `NNNNN` in both guides with the real project number, so
  the placeholder never leaks into the README badge snippet.
  `grep -rn NNNNN docs/ README.md` should come back empty afterward.
- All six section counters should read full, and the project page should
  flip to "in_progress" or "passing" depending on how the SHOULD and
  SUGGESTED items came out.
- Add the badge to the README next to the Scorecard badge, using the
  snippet the project page gives you:
  `[![OpenSSF Best Practices](https://www.bestpractices.dev/projects/NNNNN/badge)](https://www.bestpractices.dev/projects/NNNNN)`
  (silver's `documentation_achievements` criterion wants this anyway, and
  it closes the Scorecard `CIIBestPracticesID` alert).
- The badge is a snapshot, not a one-time event. Revisit the form when
  things change: most importantly, if a vulnerability is ever published
  against the tap (criterion 22 flips from N/A), if vulnerability reports
  start arriving (criterion 30 flips from N/A), or if maintenance goes
  quiet.

## Keeping these honest

A few answers quote facts that go stale on their own: the release count
and latest release date (13 `maintained`, 18 `version_unique`), the
example PR numbers (39, 42, and silver's 31), the open code scanning
alerts (62), and silver's coverage number and commit counts. Re-check
them against the releases page, `gh pr view`, and the code scanning page
before pasting, and refresh this guide when you cut a release. Note that
a shallow CI checkout has no tags, so count releases with
`gh release list`, not `git tag`.
