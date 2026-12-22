# project justfile

import? '.just/template-sync.just'
import? '.just/repo-toml.just'
import? '.just/cue-verify.just'
import? '.just/copilot.just'
import? '.just/claude.just'
import? '.just/compliance.just'
import? '.just/gh-process.just'
import? '.just/pr-hook.just'
import? '.just/shellcheck.just'
import? '.just/hooks.just'

# list recipes (default works without naming it)
[group('example')]
list:
	just --list
	@echo "{{GREEN}}Your justfile is waiting for more scripts and snippets{{NORMAL}}"

# Test the chicks-text-tools formula
[group('Formula')]
test-chicks-text-tools:
	#!/usr/bin/env bash
	set -euo pipefail
	echo "{{BLUE}}Testing chicks-text-tools formula...{{NORMAL}}"

	# Ensure tap exists
	if ! grep -q "chicks-net/chicks" < <(brew tap); then
		echo "{{GREEN}}Tapping chicks-net/chicks...{{NORMAL}}"
		brew tap chicks-net/chicks
	fi

	# Copy local formula to tapped repository for testing
	echo "{{GREEN}}Copying formula to tap directory...{{NORMAL}}"
	BREW_REPO="$(brew --repository)"
	TAP_DIR="$BREW_REPO/Library/Taps/chicks-net/homebrew-chicks"
	if [[ ! -d "$TAP_DIR" ]]; then
		echo "{{RED}}Error: Tap directory not found at $TAP_DIR{{NORMAL}}"
		exit 1
	fi
	mkdir -p "$TAP_DIR/Formula"

	# Only copy if source and destination are different files
	if [[ ! Formula/chicks-text-tools.rb -ef "$TAP_DIR/Formula/chicks-text-tools.rb" ]]; then
		cp Formula/chicks-text-tools.rb "$TAP_DIR/Formula/"
		chmod 644 "$TAP_DIR/Formula/chicks-text-tools.rb"
		echo "{{GREEN}}Formula copied successfully{{NORMAL}}"
	else
		echo "{{GREEN}}Formula already in place (symlinked tap directory){{NORMAL}}"
	fi

	# Test installation
	echo "{{GREEN}}Installing formula from source...{{NORMAL}}"
	brew install --build-from-source chicks-net/chicks/chicks-text-tools

	# Verify tools work
	echo "{{GREEN}}Testing comify...{{NORMAL}}"
	echo -e "a\nb\nc" | comify

	echo "{{GREEN}}Testing ruler...{{NORMAL}}"
	ruler

	echo "{{GREEN}}Testing roll...{{NORMAL}}"
	roll d20

	# Run formula tests
	echo "{{GREEN}}Running formula test suite...{{NORMAL}}"
	brew test chicks-text-tools

	# Run brew audit
	echo "{{GREEN}}Running brew audit...{{NORMAL}}"
	brew audit --strict --online chicks-text-tools

	# Run brew style
	echo "{{GREEN}}Running brew style...{{NORMAL}}"
	brew style Formula/*.rb

	echo "{{GREEN}}All tests passed!{{NORMAL}}"

# Uninstall the chicks-text-tools formula
[group('Formula')]
uninstall-chicks-text-tools:
	brew uninstall chicks-text-tools || echo "{{YELLOW}}Formula not installed{{NORMAL}}"

# Test the chicks-git-tools formula
[group('Formula')]
test-chicks-git-tools:
	#!/usr/bin/env bash
	set -euo pipefail
	echo "{{BLUE}}Testing chicks-git-tools formula...{{NORMAL}}"

	# Ensure tap exists
	if ! grep -q "chicks-net/chicks" < <(brew tap); then
		echo "{{GREEN}}Tapping chicks-net/chicks...{{NORMAL}}"
		brew tap chicks-net/chicks
	fi

	# Copy local formula to tapped repository for testing
	echo "{{GREEN}}Copying formula to tap directory...{{NORMAL}}"
	BREW_REPO="$(brew --repository)"
	TAP_DIR="$BREW_REPO/Library/Taps/chicks-net/homebrew-chicks"
	if [[ ! -d "$TAP_DIR" ]]; then
		echo "{{RED}}Error: Tap directory not found at $TAP_DIR{{NORMAL}}"
		exit 1
	fi
	mkdir -p "$TAP_DIR/Formula"

	# Only copy if source and destination are different files
	if [[ ! Formula/chicks-git-tools.rb -ef "$TAP_DIR/Formula/chicks-git-tools.rb" ]]; then
		cp Formula/chicks-git-tools.rb "$TAP_DIR/Formula/"
		chmod 644 "$TAP_DIR/Formula/chicks-git-tools.rb"
		echo "{{GREEN}}Formula copied successfully{{NORMAL}}"
	else
		echo "{{GREEN}}Formula already in place (symlinked tap directory){{NORMAL}}"
	fi

	# Test installation
	echo "{{GREEN}}Installing formula from source...{{NORMAL}}"
	brew install --build-from-source chicks-net/chicks/chicks-git-tools

	# Verify tools work
	echo "{{GREEN}}Testing repos-summary...{{NORMAL}}"
	repos-summary 2>&1 | head -5 || true

	echo "{{GREEN}}Testing github_fix_https...{{NORMAL}}"
	github_fix_https 2>&1 | head -3 || true

	echo "{{GREEN}}Testing apply-ruleset...{{NORMAL}}"
	apply-ruleset 2>&1 || true

	echo "{{GREEN}}Testing add-scorecard...{{NORMAL}}"
	add-scorecard --help

	# Verify rulesets are installed
	echo "{{GREEN}}Checking for bundled rulesets...{{NORMAL}}"
	PKGSHARE="$(brew --prefix)/share/chicks-git-tools"
	ls -la "$PKGSHARE/rulesets/"

	# Run formula tests
	echo "{{GREEN}}Running formula test suite...{{NORMAL}}"
	brew test chicks-git-tools

	# Run brew audit
	echo "{{GREEN}}Running brew audit...{{NORMAL}}"
	brew audit --strict --online chicks-git-tools

	# Run brew style
	echo "{{GREEN}}Running brew style...{{NORMAL}}"
	brew style Formula/*.rb

	echo "{{GREEN}}All tests passed!{{NORMAL}}"

# Uninstall the chicks-git-tools formula
[group('Formula')]
uninstall-chicks-git-tools:
	brew uninstall chicks-git-tools || echo "{{YELLOW}}Formula not installed{{NORMAL}}"

# Test the chicks-monitoring-tools formula
[group('Formula')]
test-chicks-monitoring-tools:
	#!/usr/bin/env bash
	set -euo pipefail
	echo "{{BLUE}}Testing chicks-monitoring-tools formula...{{NORMAL}}"

	# Ensure tap exists
	if ! grep -q "chicks-net/chicks" < <(brew tap); then
		echo "{{GREEN}}Tapping chicks-net/chicks...{{NORMAL}}"
		brew tap chicks-net/chicks
	fi

	# Copy local formula to tapped repository for testing
	echo "{{GREEN}}Copying formula to tap directory...{{NORMAL}}"
	BREW_REPO="$(brew --repository)"
	TAP_DIR="$BREW_REPO/Library/Taps/chicks-net/homebrew-chicks"
	if [[ ! -d "$TAP_DIR" ]]; then
		echo "{{RED}}Error: Tap directory not found at $TAP_DIR{{NORMAL}}"
		exit 1
	fi
	mkdir -p "$TAP_DIR/Formula"

	# Only copy if source and destination are different files
	if [[ ! Formula/chicks-monitoring-tools.rb -ef "$TAP_DIR/Formula/chicks-monitoring-tools.rb" ]]; then
		cp Formula/chicks-monitoring-tools.rb "$TAP_DIR/Formula/"
		chmod 644 "$TAP_DIR/Formula/chicks-monitoring-tools.rb"
		echo "{{GREEN}}Formula copied successfully{{NORMAL}}"
	else
		echo "{{GREEN}}Formula already in place (symlinked tap directory){{NORMAL}}"
	fi

	# Test installation
	echo "{{GREEN}}Installing formula from source...{{NORMAL}}"
	brew install --build-from-source chicks-net/chicks/chicks-monitoring-tools

	# Verify tools are installed (don't run monitoring tools as they loop)
	echo "{{GREEN}}Verifying watch_constate is installed...{{NORMAL}}"
	which watch_constate

	echo "{{GREEN}}Verifying watch_zk_conns is installed...{{NORMAL}}"
	which watch_zk_conns

	echo "{{GREEN}}Verifying graph_constate is installed...{{NORMAL}}"
	which graph_constate

	echo "{{GREEN}}Verifying host_scanner is installed...{{NORMAL}}"
	which host_scanner

	echo "{{GREEN}}Verifying haproxy_stats is installed...{{NORMAL}}"
	which haproxy_stats

	echo "{{GREEN}}Verifying ip2smokeping is installed...{{NORMAL}}"
	which ip2smokeping

	# Run formula tests
	echo "{{GREEN}}Running formula test suite...{{NORMAL}}"
	brew test chicks-monitoring-tools

	# Run brew audit
	echo "{{GREEN}}Running brew audit...{{NORMAL}}"
	brew audit --strict --online chicks-monitoring-tools

	# Run brew style
	echo "{{GREEN}}Running brew style...{{NORMAL}}"
	brew style Formula/*.rb

	echo "{{GREEN}}All tests passed!{{NORMAL}}"

# Uninstall the chicks-monitoring-tools formula
[group('Formula')]
uninstall-chicks-monitoring-tools:
	brew uninstall chicks-monitoring-tools || echo "{{YELLOW}}Formula not installed{{NORMAL}}"

# Test the google-plus-posts-dumper formula
[group('Formula')]
test-google-plus-posts-dumper:
	#!/usr/bin/env bash
	set -euo pipefail
	echo "{{BLUE}}Testing google-plus-posts-dumper formula...{{NORMAL}}"

	# Ensure tap exists
	if ! grep -q "chicks-net/chicks" < <(brew tap); then
		echo "{{GREEN}}Tapping chicks-net/chicks...{{NORMAL}}"
		brew tap chicks-net/chicks
	fi

	# Copy local formula to tapped repository
	echo "{{GREEN}}Copying formula to tap directory...{{NORMAL}}"
	BREW_REPO="$(brew --repository)"
	TAP_DIR="$BREW_REPO/Library/Taps/chicks-net/homebrew-chicks"
	if [[ ! -d "$TAP_DIR" ]]; then
		echo "{{RED}}Error: Tap directory not found at $TAP_DIR{{NORMAL}}"
		exit 1
	fi
	mkdir -p "$TAP_DIR/Formula"

	# Only copy if source and destination are different
	if [[ ! Formula/google-plus-posts-dumper.rb -ef "$TAP_DIR/Formula/google-plus-posts-dumper.rb" ]]; then
		cp Formula/google-plus-posts-dumper.rb "$TAP_DIR/Formula/"
		chmod 644 "$TAP_DIR/Formula/google-plus-posts-dumper.rb"
		echo "{{GREEN}}Formula copied successfully{{NORMAL}}"
	else
		echo "{{GREEN}}Formula already in place (symlinked tap directory){{NORMAL}}"
	fi

	# Install formula (NOTE: Rust compilation takes several minutes)
	echo "{{GREEN}}Installing formula from source (this may take a few minutes)...{{NORMAL}}"
	brew install --build-from-source chicks-net/chicks/google-plus-posts-dumper

	# Verify tool is installed
	echo "{{GREEN}}Verifying google-plus-posts-dumper is installed...{{NORMAL}}"
	which google-plus-posts-dumper

	# Run formula tests
	echo "{{GREEN}}Running formula test suite...{{NORMAL}}"
	brew test google-plus-posts-dumper

	# Run brew audit
	echo "{{GREEN}}Running brew audit...{{NORMAL}}"
	brew audit --strict --online google-plus-posts-dumper

	# Run brew style
	echo "{{GREEN}}Running brew style...{{NORMAL}}"
	brew style Formula/*.rb

	echo "{{GREEN}}All tests passed!{{NORMAL}}"

# Uninstall the google-plus-posts-dumper formula
[group('Formula')]
uninstall-google-plus-posts-dumper:
	brew uninstall google-plus-posts-dumper || echo "{{YELLOW}}Formula not installed{{NORMAL}}"

# Test the ctm formula
[group('Formula')]
test-ctm:
	#!/usr/bin/env bash
	set -euo pipefail
	echo "{{BLUE}}Testing ctm formula...{{NORMAL}}"

	# Ensure tap exists
	if ! grep -q "chicks-net/chicks" < <(brew tap); then
		echo "{{GREEN}}Tapping chicks-net/chicks...{{NORMAL}}"
		brew tap chicks-net/chicks
	fi

	# Copy local formula to tapped repository
	echo "{{GREEN}}Copying formula to tap directory...{{NORMAL}}"
	BREW_REPO="$(brew --repository)"
	TAP_DIR="$BREW_REPO/Library/Taps/chicks-net/homebrew-chicks"
	if [[ ! -d "$TAP_DIR" ]]; then
		echo "{{RED}}Error: Tap directory not found at $TAP_DIR{{NORMAL}}"
		exit 1
	fi
	mkdir -p "$TAP_DIR/Formula"

	# Only copy if source and destination are different
	if [[ ! Formula/ctm.rb -ef "$TAP_DIR/Formula/ctm.rb" ]]; then
		cp Formula/ctm.rb "$TAP_DIR/Formula/"
		chmod 644 "$TAP_DIR/Formula/ctm.rb"
		echo "{{GREEN}}Formula copied successfully{{NORMAL}}"
	else
		echo "{{GREEN}}Formula already in place (symlinked tap directory){{NORMAL}}"
	fi

	# Install formula (installs the prebuilt release binary on supported
	# platforms; pass --build-from-source manually to exercise the go-build
	# fallback path instead)
	echo "{{GREEN}}Installing formula...{{NORMAL}}"
	brew install chicks-net/chicks/ctm

	# Verify tool is installed
	echo "{{GREEN}}Verifying ctm is installed...{{NORMAL}}"
	which ctm

	# Run formula tests
	echo "{{GREEN}}Running formula test suite...{{NORMAL}}"
	brew test ctm

	# Run brew audit
	echo "{{GREEN}}Running brew audit...{{NORMAL}}"
	brew audit --strict --online ctm

	# Run brew style
	echo "{{GREEN}}Running brew style...{{NORMAL}}"
	brew style Formula/*.rb

	echo "{{GREEN}}All tests passed!{{NORMAL}}"

# Uninstall the ctm formula
[group('Formula')]
uninstall-ctm:
	brew uninstall ctm || echo "{{YELLOW}}Formula not installed{{NORMAL}}"

# Test the curses-clock formula
[group('Formula')]
test-curses-clock:
	#!/usr/bin/env bash
	set -euo pipefail
	echo "{{BLUE}}Testing curses-clock formula...{{NORMAL}}"

	# Ensure tap exists
	if ! grep -q "chicks-net/chicks" < <(brew tap); then
		echo "{{GREEN}}Tapping chicks-net/chicks...{{NORMAL}}"
		brew tap chicks-net/chicks
	fi

	# Copy local formula to tapped repository
	echo "{{GREEN}}Copying formula to tap directory...{{NORMAL}}"
	BREW_REPO="$(brew --repository)"
	TAP_DIR="$BREW_REPO/Library/Taps/chicks-net/homebrew-chicks"
	if [[ ! -d "$TAP_DIR" ]]; then
		echo "{{RED}}Error: Tap directory not found at $TAP_DIR{{NORMAL}}"
		exit 1
	fi
	mkdir -p "$TAP_DIR/Formula"

	# Only copy if source and destination are different
	if [[ ! Formula/curses-clock.rb -ef "$TAP_DIR/Formula/curses-clock.rb" ]]; then
		cp Formula/curses-clock.rb "$TAP_DIR/Formula/"
		chmod 644 "$TAP_DIR/Formula/curses-clock.rb"
		echo "{{GREEN}}Formula copied successfully{{NORMAL}}"
	else
		echo "{{GREEN}}Formula already in place (symlinked tap directory){{NORMAL}}"
	fi

	# Install formula (always builds from source)
	echo "{{GREEN}}Installing formula...{{NORMAL}}"
	brew install chicks-net/chicks/curses-clock

	# Verify tool is installed
	echo "{{GREEN}}Verifying cclock is installed...{{NORMAL}}"
	which cclock
	cclock --help

	# Run formula tests
	echo "{{GREEN}}Running formula test suite...{{NORMAL}}"
	brew test curses-clock

	# Run brew audit
	echo "{{GREEN}}Running brew audit...{{NORMAL}}"
	brew audit --strict --online curses-clock

	# Run brew style
	echo "{{GREEN}}Running brew style...{{NORMAL}}"
	brew style Formula/*.rb

	echo "{{GREEN}}All tests passed!{{NORMAL}}"

# Uninstall the curses-clock formula
[group('Formula')]
uninstall-curses-clock:
	brew uninstall curses-clock || echo "{{YELLOW}}Formula not installed{{NORMAL}}"

# Test the gh-observer cask
[group('Cask')]
test-gh-observer:
	#!/usr/bin/env bash
	set -euo pipefail
	echo "{{BLUE}}Testing gh-observer cask...{{NORMAL}}"

	# Ensure tap exists
	if ! grep -q "chicks-net/chicks" < <(brew tap); then
		echo "{{GREEN}}Tapping chicks-net/chicks...{{NORMAL}}"
		brew tap chicks-net/chicks
	fi

	# Copy local cask to tapped repository for testing
	echo "{{GREEN}}Copying cask to tap directory...{{NORMAL}}"
	BREW_REPO="$(brew --repository)"
	TAP_DIR="$BREW_REPO/Library/Taps/chicks-net/homebrew-chicks"
	if [[ ! -d "$TAP_DIR" ]]; then
		echo "{{RED}}Error: Tap directory not found at $TAP_DIR{{NORMAL}}"
		exit 1
	fi
	mkdir -p "$TAP_DIR/Casks"

	# Only copy if source and destination are different files
	if [[ ! Casks/gh-observer.rb -ef "$TAP_DIR/Casks/gh-observer.rb" ]]; then
		cp Casks/gh-observer.rb "$TAP_DIR/Casks/"
		chmod 644 "$TAP_DIR/Casks/gh-observer.rb"
		echo "{{GREEN}}Cask copied successfully{{NORMAL}}"
	else
		echo "{{GREEN}}Cask already in place (symlinked tap directory){{NORMAL}}"
	fi

	# Test installation
	echo "{{GREEN}}Installing cask...{{NORMAL}}"
	brew install --cask chicks-net/chicks/gh-observer

	# Verify extension is installed
	echo "{{GREEN}}Verifying gh observer is installed...{{NORMAL}}"
	grep -q "fini-net/gh-observer" < <(gh extension list)

	# Test that gh observer works (may fail if not in a git repo)
	echo "{{GREEN}}Testing gh observer command...{{NORMAL}}"
	gh observer --help || echo "{{YELLOW}}Note: gh observer requires being in a GitHub repo to show checks{{NORMAL}}"

	# Run brew audit on cask
	echo "{{GREEN}}Running brew audit on cask...{{NORMAL}}"
	brew audit --strict --online --cask gh-observer

	# Run brew style on cask
	echo "{{GREEN}}Running brew style on cask...{{NORMAL}}"
	brew style Casks/*.rb

	echo "{{GREEN}}All tests passed!{{NORMAL}}"

# Uninstall the gh-observer cask
[group('Cask')]
uninstall-gh-observer:
	brew uninstall --cask gh-observer || echo "{{YELLOW}}Cask not installed{{NORMAL}}"

# Report whether the gh-observer cask is behind the latest upstream release
[group('Cask')]
update-gh-observer:
	bash .github/scripts/update-gh-observer-cask.sh --dry-run

# Update the gh-observer cask to the latest release and open a pull request
[group('Cask')]
update-gh-observer-pr:
	bash .github/scripts/update-gh-observer-cask.sh

# Test the chicks-desktop formula
[group('Formula')]
test-chicks-desktop:
	#!/usr/bin/env bash
	set -euo pipefail
	echo "{{BLUE}}Testing chicks-desktop formula...{{NORMAL}}"

	# Ensure tap exists
	if ! grep -q "chicks-net/chicks" < <(brew tap); then
		echo "{{GREEN}}Tapping chicks-net/chicks...{{NORMAL}}"
		brew tap chicks-net/chicks
	fi

	# Copy local formula to tapped repository for testing
	echo "{{GREEN}}Copying formula to tap directory...{{NORMAL}}"
	BREW_REPO="$(brew --repository)"
	TAP_DIR="$BREW_REPO/Library/Taps/chicks-net/homebrew-chicks"
	if [[ ! -d "$TAP_DIR" ]]; then
		echo "{{RED}}Error: Tap directory not found at $TAP_DIR{{NORMAL}}"
		exit 1
	fi
	mkdir -p "$TAP_DIR/Formula"

	# Only copy if source and destination are different files
	if [[ ! Formula/chicks-desktop.rb -ef "$TAP_DIR/Formula/chicks-desktop.rb" ]]; then
		cp Formula/chicks-desktop.rb "$TAP_DIR/Formula/"
		chmod 644 "$TAP_DIR/Formula/chicks-desktop.rb"
		echo "{{GREEN}}Formula copied successfully{{NORMAL}}"
	else
		echo "{{GREEN}}Formula already in place (symlinked tap directory){{NORMAL}}"
	fi

	# Test installation
	echo "{{GREEN}}Installing formula from source...{{NORMAL}}"
	brew install --build-from-source chicks-net/chicks/chicks-desktop

	# Verify setup script is installed
	echo "{{GREEN}}Verifying chicks-desktop-setup is installed...{{NORMAL}}"
	PKGSHARE="$(brew --prefix)/share/chicks-desktop"
	test -x "$PKGSHARE/bin/chicks-desktop-setup"
	echo "{{GREEN}}Setup script found at $PKGSHARE/bin/chicks-desktop-setup{{NORMAL}}"

	# Verify Brewfile is installed
	test -f "$PKGSHARE/Brewfile"
	echo "{{GREEN}}Brewfile found at $PKGSHARE/Brewfile{{NORMAL}}"

	# Run formula tests
	echo "{{GREEN}}Running formula test suite...{{NORMAL}}"
	brew test chicks-desktop

	# Run brew audit
	echo "{{GREEN}}Running brew audit...{{NORMAL}}"
	brew audit --strict --online chicks-desktop

	# Run brew style
	echo "{{GREEN}}Running brew style...{{NORMAL}}"
	brew style Formula/*.rb

	echo "{{GREEN}}All tests passed!{{NORMAL}}"

# Uninstall the chicks-desktop formula
[group('Formula')]
uninstall-chicks-desktop:
	brew uninstall chicks-desktop || echo "{{YELLOW}}Formula not installed{{NORMAL}}"

# Run the chicks-desktop setup script (installs casks, clones chicks-home, creates symlinks)
setup-chicks-desktop:
	#!/usr/bin/env bash
	set -euo pipefail
	PKGSHARE="$(brew --prefix)/share/chicks-desktop"
	if [[ ! -x "$PKGSHARE/bin/chicks-desktop-setup" ]]; then
		echo "{{RED}}Error: chicks-desktop-setup not found. Install chicks-desktop first.{{NORMAL}}"
		exit 1
	fi
	exec "$PKGSHARE/bin/chicks-desktop-setup"

# Verify a release's cosign signature, SLSA provenance, and GitHub attestations (defaults to latest)
# Usage: just verify-release [v0.5]
[group('Release')]
verify-release TAG=`gh release view --json tagName -q .tagName`:
    #!/usr/bin/env bash
    set -euo pipefail

    TAG="{{TAG}}"
    REPO="chicks-net/homebrew-chicks"
    BUNDLE="homebrew-chicks-${TAG}.tar.gz"
    BASE="https://github.com/${REPO}/releases/download/${TAG}"

    echo "{{BLUE}}Verifying release ${TAG} for ${REPO}...{{NORMAL}}"

    # Check required tools
    for tool in cosign slsa-verifier curl gh; do
        if ! command -v "$tool" >/dev/null 2>&1; then
            echo "{{RED}}Error: '$tool' not found. Install with: brew install $tool{{NORMAL}}"
            exit 1
        fi
    done

    WORKDIR="$(mktemp -d)"
    trap 'rm -rf "$WORKDIR"' EXIT
    cd "$WORKDIR"

    echo "{{GREEN}}Downloading assets for ${TAG}...{{NORMAL}}"
    # Use --fail so curl exits non-zero on 4xx/5xx (e.g. 404) instead of
    # silently saving the GitHub "Not Found" error page, which later makes
    # cosign choke with "invalid character 'N' looking for beginning of value".
    for ASSET in "${BUNDLE}" "${BUNDLE}.bundle" "multiple.intoto.jsonl" "checksums.txt"; do
        if ! curl --fail --location --output "${ASSET}" "${BASE}/${ASSET}"; then
            echo "{{RED}}Error: failed to download ${BASE}/${ASSET} (HTTP error)."
            echo "       Release ${TAG} may have no signed assets attached."
            echo "       Check: gh release view ${TAG} --json assets -q '.assets[].name'{{NORMAL}}"
            exit 1
        fi
    done

    echo "{{GREEN}}Verifying cosign keyless signature...{{NORMAL}}"
    cosign verify-blob \
        --bundle "${BUNDLE}.bundle" \
        --certificate-identity-regexp "https://github.com/${REPO}/.github/workflows/release.yml@refs/tags/${TAG}" \
        --certificate-oidc-issuer "https://token.actions.githubusercontent.com" \
        "${BUNDLE}"

    echo "{{GREEN}}Verifying SLSA build provenance...{{NORMAL}}"
    slsa-verifier verify-artifact \
        --provenance-path multiple.intoto.jsonl \
        --source-uri "github.com/${REPO}" \
        --source-tag "${TAG}" \
        "${BUNDLE}"

    echo "{{GREEN}}Verifying GitHub-native attestation...{{NORMAL}}"
    # gh attestation verify prints nothing when not attached to a TTY but
    # still exits 0 on success - GH_FORCE_TTY keeps the output visible.
    # --signer-workflow pins the trust boundary to this release workflow,
    # matching the exact-identity cosign check above; without it, any
    # workflow in the repo could have produced the attestation.
    GH_FORCE_TTY=1 gh attestation verify "${BUNDLE}" \
        --repo "${REPO}" \
        --signer-workflow "${REPO}/.github/workflows/release.yml"

    echo "{{GREEN}}Verifying checksums.txt...{{NORMAL}}"
    # checksums.txt only covers the bundle; regenerate and compare.
    EXPECTED="$(grep -E " ${BUNDLE}\$" checksums.txt | awk '{print $1}')"
    # sha256sum is GNU coreutils (absent on macOS); fall back to shasum -a 256
    if command -v sha256sum >/dev/null 2>&1; then
        ACTUAL="$(sha256sum "${BUNDLE}" | awk '{print $1}')"
    else
        ACTUAL="$(shasum -a 256 "${BUNDLE}" | awk '{print $1}')"
    fi
    if [[ "$EXPECTED" != "$ACTUAL" ]]; then
        echo "{{RED}}Checksum mismatch: expected $EXPECTED, got $ACTUAL{{NORMAL}}"
        exit 1
    fi

    echo "{{GREEN}}All signature and provenance checks passed for ${TAG}!{{NORMAL}}"

# Validate the Brewfile syntax
[group('Formula')]
validate-brewfile:
	#!/usr/bin/env bash
	set -euo pipefail
	echo "{{BLUE}}Validating Brewfile...{{NORMAL}}"
	brew bundle check --file=Brewfile --verbose
	echo "{{GREEN}}Brewfile is valid!{{NORMAL}}"
