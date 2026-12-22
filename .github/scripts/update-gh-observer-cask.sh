#!/usr/bin/env bash
# Keep the gh-observer cask's `version` and `sha256` in step with the latest
# fini-net/gh-observer release.
#
# The cask wraps `gh extension install fini-net/gh-observer`, which installs
# whatever upstream currently ships, so these two stanzas only describe the
# tag tarball brew downloads and checks before postflight runs. Renovate
# cannot maintain them: its homebrew manager only reads files under Formula/.
# This script does that small job instead - daily on GitHub Actions
# (.github/workflows/gh-observer-update.yml) or by hand
# (`just update-gh-observer`, `just update-gh-observer-pr`).
#
# Usage: update-gh-observer-cask.sh [--dry-run]
#
#   --dry-run  report the bump that would be made; leave the cask, git and
#              GitHub untouched
#
# Without --dry-run this force-pushes a single commit onto BRANCH and opens
# (or refreshes) a pull request against the default branch. BRANCH belongs to
# this job: anything else committed there is overwritten. Run it from an
# up-to-date checkout of the default branch. On GitHub Actions the commit is
# authored by github-actions[bot] and the pull request is opened with the
# GH_OBSERVER_UPDATE_TOKEN secret (see the workflow); elsewhere both use your
# own git and gh credentials.
#
# Needs: git, gh, curl, `sort -V`, and sha256sum or shasum.

set -euo pipefail

CASK_FILE=${CASK_FILE:-Casks/gh-observer.rb}
UPSTREAM_REPO=${UPSTREAM_REPO:-fini-net/gh-observer}
BRANCH=${BRANCH:-update/gh-observer}

DRY_RUN=false
case "${1:-}" in
	'') ;;
	--dry-run) DRY_RUN=true ;;
	*)
		echo "usage: $0 [--dry-run]" >&2
		exit 2
		;;
esac

# Print the value of the first `<name> "..."` stanza in the cask
cask_stanza() {
	awk -v stanza="$1" '
		$0 ~ ("^[[:space:]]*" stanza " \"") && !found {
			sub(/^[[:space:]]*[^"]*"/, "")
			sub(/".*$/, "")
			print
			found = 1
		}
	' "$CASK_FILE"
}

# sha256 of the file a URL serves
sha256_of_url() {
	if command -v sha256sum >/dev/null 2>&1; then
		curl -fsSL "$1" | sha256sum | awk '{ print $1 }'
	else
		curl -fsSL "$1" | shasum -a 256 | awk '{ print $1 }'
	fi
}

if [[ ! -f "$CASK_FILE" ]]; then
	echo "error: cask not found: $CASK_FILE (run from the repository root)" >&2
	exit 1
fi

current_version=$(cask_stanza version)
if [[ -z "$current_version" ]]; then
	echo "error: no version stanza in $CASK_FILE" >&2
	exit 1
fi
url_template=$(cask_stanza url)
if [[ "$url_template" != *'#{version}'* ]]; then
	echo "error: url stanza in $CASK_FILE has no #{version} placeholder" >&2
	exit 1
fi

# `releases/latest` skips drafts and prereleases, so this is the newest
# full release, not just the newest tag.
# This one lookup deliberately runs on the workflow's own token (GITHUB_TOKEN)
# and not on the pull request token: gh prefers GH_TOKEN, so the token to
# use is named here. Reading a public repository needs nothing more, while
# the upstream owner can have personal access token policies that reject
# the pull request token outright, even for public data. Outside GitHub
# Actions GITHUB_TOKEN is normally unset, and an empty GH_TOKEN makes gh
# fall back to the saved login.
latest_tag=$(GH_TOKEN="${GITHUB_TOKEN:-}" gh api "repos/$UPSTREAM_REPO/releases/latest" --jq .tag_name)
if [[ "$latest_tag" != v* ]]; then
	echo "error: latest release tag '$latest_tag' does not start with v" >&2
	exit 1
fi
latest_version=${latest_tag#v}

if [[ "$latest_version" == "$current_version" ]]; then
	echo "gh-observer cask is current at v$current_version"
	exit 0
fi
newest=$(printf '%s\n%s\n' "$current_version" "$latest_version" | sort -V | tail -n 1)
if [[ "$newest" != "$latest_version" ]]; then
	echo "gh-observer cask v$current_version is ahead of the latest release v$latest_version; leaving it"
	exit 0
fi

new_url=${url_template//'#{version}'/$latest_version}
new_sha256=$(sha256_of_url "$new_url")
if [[ ! "$new_sha256" =~ ^[0-9a-f]{64}$ ]]; then
	echo "error: could not hash $new_url" >&2
	exit 1
fi

# Rewrite only the version and sha256 stanzas; the replacement text is a
# version number and a hex digest, so awk's `&` and `\` never come into play
updated=$(mktemp)
trap 'rm -f "$updated"' EXIT
awk -v new_version="$latest_version" -v new_sha256="$new_sha256" '
	/^[[:space:]]*version "/ && !version_done {
		sub(/".*"/, "\"" new_version "\"")
		version_done = 1
	}
	/^[[:space:]]*sha256 "/ && !sha256_done {
		sub(/".*"/, "\"" new_sha256 "\"")
		sha256_done = 1
	}
	{ print }
' "$CASK_FILE" > "$updated"

echo "gh-observer cask v$current_version -> v$latest_version ($new_sha256)"

if [[ "$DRY_RUN" == true ]]; then
	diff -u "$CASK_FILE" "$updated" || true
	echo "(dry run: $CASK_FILE left unchanged)"
	exit 0
fi

# The bump must be the only change in the commit, so refuse to build on a
# cask somebody is already editing
if ! git diff --quiet -- "$CASK_FILE" >/dev/null 2>&1; then
	echo "error: $CASK_FILE has uncommitted changes (or this is not a git checkout); commit or stash them first" >&2
	exit 1
fi

git checkout -B "$BRANCH"
cat "$updated" > "$CASK_FILE"

if [[ "$(cask_stanza version)" != "$latest_version" || "$(cask_stanza sha256)" != "$new_sha256" ]]; then
	git restore -- "$CASK_FILE"
	echo "error: edit did not land in $CASK_FILE; restored it" >&2
	exit 1
fi
if command -v ruby >/dev/null 2>&1; then
	ruby -c "$CASK_FILE" >/dev/null
fi

subject="Update gh-observer cask to v$latest_version"
release_notes_url="https://github.com/$UPSTREAM_REPO/releases/tag/$latest_tag"
body="version $current_version -> $latest_version
sha256 $new_sha256

Release notes: $release_notes_url"

git add -- "$CASK_FILE"
if [[ -n "${GITHUB_ACTIONS:-}" ]]; then
	git -c user.name='github-actions[bot]' -c user.email='41898282+github-actions[bot]@users.noreply.github.com' \
		commit -m "$subject" -m "$body"
else
	git commit -m "$subject" -m "$body"
fi

# actions/checkout leaves no credentials behind (persist-credentials is
# false), so let git borrow the token gh is using for the push
if [[ -n "${GITHUB_ACTIONS:-}" ]]; then
	gh auth setup-git
fi
git push --force --set-upstream origin "$BRANCH"

pr_body="Bumps the gh-observer cask from v$current_version to v$latest_version.

- version \`$latest_version\`
- sha256 \`$new_sha256\` (of $new_url)

Release notes: $release_notes_url

The cask installs whatever \`gh extension install\` currently ships, so this only refreshes the tarball brew checks before postflight."

existing_pr=$(gh pr list --head "$BRANCH" --state open --json number --jq '.[0].number // empty')
if [[ -n "$existing_pr" ]]; then
	gh pr edit "$BRANCH" --title "$subject" --body "$pr_body"
else
	gh pr create --head "$BRANCH" --title "$subject" --body "$pr_body"
fi

# The label Renovate's pull requests carry (see .github/renovate.json), when
# the repository has it. Assignment is left to auto-assign.yml, which runs on
# the pull request like on any other
if [[ "$(gh label list --json name --jq 'any(.[]; .name == "dependencies")')" == true ]]; then
	gh pr edit "$BRANCH" --add-label dependencies
fi

echo "pull request: $(gh pr view "$BRANCH" --json url --jq .url)"
