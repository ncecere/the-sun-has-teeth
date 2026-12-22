#!/bin/bash
# Publishes the last local commit to GitHub as one commit: tools/publish.sh "what changed" [v0.1.1]
# Left out: the raw image sheets, and the author's email (GitHub's private address is used).
set -euo pipefail; cd "$(dirname "$0")/.."; msg=${1:?say what changed}; tag=${2:-}
[[ -z $(git status --porcelain) ]] || { echo "commit your changes first"; exit 1; }
me=$(gh api user --jq '"\(.login) \(.id)"'); export GIT_AUTHOR_NAME=${me% *} GIT_AUTHOR_EMAIL="${me#* }+${me% *}@users.noreply.github.com"
export GIT_COMMITTER_NAME=$GIT_AUTHOR_NAME GIT_COMMITTER_EMAIL=$GIT_AUTHOR_EMAIL GIT_INDEX_FILE=$(mktemp -u)
git read-tree HEAD
git ls-files assets/source/gen | grep -vE '\.(md|txt|json)$' | git update-index --force-remove --stdin
tree=$(git write-tree); rm -f "$GIT_INDEX_FILE"; unset GIT_INDEX_FILE
if git grep -nIE '/Users/[a-z]|/home/[a-z]' "$tree" -- ':!.github' ':!tools/publish.sh' | head -5 | grep .; then echo "somebody's own folders are named above"; exit 1; fi
git fetch -q origin 2>/dev/null || true; parent=$(git rev-parse -q --verify origin/main || true)
c=$(printf '%s\n' "$msg" | git commit-tree "$tree" ${parent:+-p $parent})
git push origin "$c:refs/heads/main"
if [[ -n $tag ]]; then GIT_COMMITTER_NAME=$GIT_AUTHOR_NAME git tag -a "$tag" "$c" -m "$tag"; git push origin "refs/tags/$tag"; fi
echo "published $c $tag"
