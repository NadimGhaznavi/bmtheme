#!/usr/bin/env bash
# bmtheme versions are annotated Git tags. The changelog travels with the theme.
set -euo pipefail
cd "$(dirname "$0")/.."

fail() { echo "Release stopped: $*" >&2; exit 1; }
branch=$(git branch --show-current)
candidate=$(git rev-parse --verify HEAD)
record=$(git rev-parse --git-path bmforge-release-checkpoint)

check_candidate() {
    [[ $branch == feat/* && $(git branch --show-current) == "$branch" &&
       $(git rev-parse HEAD) == "$candidate" ]] || fail "Expected the reviewed feature branch and commit."
    local changes
    changes=$(git status --porcelain)
    [[ -z $changes ]] || fail "Commit pending changes first."
}

check_candidate
if [[ ${1:-} == --record-checkpoint ]]; then
    [[ $# == 3 && $2 == "$candidate" && $3 =~ [^[:space:]] && ! $3 =~ [[:cntrl:]] ]] ||
        fail "Supply the full candidate SHA and one line of verification evidence."
    tmp=$(mktemp "$record.XXXXXX")
    printf 'release passed %s\n%s\n' "$candidate" "$3" > "$tmp"
    mv -T "$tmp" "$record"
    echo "Recorded checkpoint for $candidate"
    exit 0
fi

[[ $# == 2 && $1 =~ ^(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)$ ]] ||
    fail "Expected a major.minor.patch version and codename."
next="feat/maint-${BASH_REMATCH[1]}.${BASH_REMATCH[2]}.$((BASH_REMATCH[3]+1))"
[[ $2 =~ [^[:space:]] && ! $2 =~ [[:cntrl:]] ]] || fail "Invalid codename."
tag="v$1"
message="Release $1: $2"

check_record() {
    [[ -f $record && ! -L $record ]] || fail "Missing release checkpoint."
    local header evidence
    {
        IFS= read -r header && IFS= read -r evidence &&
        [[ $header == "release passed $candidate" && $evidence =~ [^[:space:]] && ! $evidence =~ [[:cntrl:]] ]]
    } < "$record" || fail "Invalid or stale release checkpoint."
    cmp -s "$record" <(printf '%s\n%s\n' "$header" "$evidence") || fail "Malformed checkpoint."
    echo "$evidence"
}

check_refs() {
    git merge-base --is-ancestor origin/main main || fail "Update main first."
    if git show-ref --verify --quiet refs/remotes/origin/dev; then
        git merge-base --is-ancestor origin/dev dev || fail "Update dev first."
    fi
    git merge-base --is-ancestor main dev && git merge-base --is-ancestor dev "$candidate" ||
        fail "Expected main, dev and the reviewed feature in ancestry order."
    for ref in "refs/tags/$tag" "refs/heads/$next" "refs/remotes/origin/$next"; do
        if git show-ref --verify --quiet "$ref"; then fail "$ref already exists."; fi
    done
}

evidence=$(check_record)
git fetch --tags origin
check_refs
[[ $(grep -Fxc '## [Unreleased]' CHANGELOG.md) == 1 ]] || fail "Missing unique Unreleased heading."
if grep -Fq "## [$1]" CHANGELOG.md; then fail "Version already in changelog."; fi
printf '%s\n%s %s\n%s\nPush main, dev and %s to %s, then create %s.\n' \
    "$message" "$branch" "$candidate" "$evidence" "$tag" "$(git remote get-url origin)" "$next"
[[ -t 0 ]] || fail "Interactive confirmation required."
read -r -p 'Publish bmtheme? [y/N] ' answer
[[ $answer == [yY] ]] || fail "Cancelled."

check_candidate
[[ $(check_record) == "$evidence" ]] || fail "Checkpoint changed."
check_refs
git switch dev
git merge --no-ff "$candidate" -m "Merge $branch for $tag"
sed -i "/^## \\[Unreleased\\]$/a\\\\n## [$1] - $(date +%F)" CHANGELOG.md
git commit -m "$message" -- CHANGELOG.md
git switch main
git merge --no-ff dev -m "$message"
git tag -a "$tag" -m "$message"
git switch dev
git merge --ff-only main
git push --atomic origin refs/heads/main refs/heads/dev "refs/tags/$tag"
git switch -c "$next"
