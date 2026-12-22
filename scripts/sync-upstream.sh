#!/usr/bin/env bash
# Merge the newest upstream tag into the fork branch and publish <upstream-tag>-ui.N.
# The tag push is what starts the image build.
#
# Env:
#   UPSTREAM_URL     required on first run, e.g. https://github.com/org/app.git
#   UPSTREAM_REMOTE  default: upstream
#   FORK_BRANCH      default: ui
#
# Usage: scripts/sync-upstream.sh [--dry-run] [--no-push]
# Exit:  0 = up to date or merged, 2 = conflict (nothing pushed), 3 = no tag found, 1 = other
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

DRY_RUN=0
PUSH=1
for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY_RUN=1 ;;
    --no-push) PUSH=0 ;;
    *) echo "unknown option: $arg" >&2; exit 1 ;;
  esac
done

BRANCH="${FORK_BRANCH:-ui}"
UPSTREAM_REMOTE="${UPSTREAM_REMOTE:-upstream}"
UPSTREAM_URL="${UPSTREAM_URL:-}"

if [ "$(git rev-parse --is-shallow-repository)" = "true" ]; then
  echo "!! shallow clone: merges are impossible here" >&2
  echo "   run: git fetch --unshallow" >&2
  exit 1
fi

if ! git remote get-url "$UPSTREAM_REMOTE" >/dev/null 2>&1; then
  if [ -z "$UPSTREAM_URL" ]; then
    echo "!! remote '$UPSTREAM_REMOTE' missing and UPSTREAM_URL not set" >&2
    exit 1
  fi
  echo "-> adding remote $UPSTREAM_REMOTE"
  git remote add "$UPSTREAM_REMOTE" "$UPSTREAM_URL"
fi

echo "-> fetching tags from $UPSTREAM_REMOTE"
git fetch --tags --prune "$UPSTREAM_REMOTE"

LATEST=$(git tag -l 'v*' | grep -E '^v[0-9]+\.[0-9]+\.[0-9]+$' | sort -V | tail -1)
if [ -z "$LATEST" ]; then
  echo "!! no upstream tag found" >&2
  exit 3
fi
echo "-> newest upstream tag: $LATEST"

CURRENT_BRANCH=$(git rev-parse --abbrev-ref HEAD)
if [ "$CURRENT_BRANCH" != "$BRANCH" ]; then
  echo "-> switching to $BRANCH"
  git checkout "$BRANCH"
fi

if git merge-base --is-ancestor "$LATEST" HEAD; then
  echo "== $LATEST already contained, nothing to do"
  exit 0
fi

BASE=$(git describe --tags --abbrev=0 HEAD 2>/dev/null || echo no-tag)
echo "-> merging $LATEST into branch based on $BASE"

if [ "$DRY_RUN" = "1" ]; then
  echo "--dry-run: merge not performed"
  git --no-pager log --oneline "HEAD..$LATEST" | head -20
  exit 0
fi

set +e
git -c user.name="fork-bot" -c user.email="fork-bot@localhost" \
    merge --no-ff --no-edit -m "merge upstream $LATEST" "$LATEST"
MERGE_RC=$?
set -e

if [ "$MERGE_RC" -ne 0 ]; then
  echo "!! conflict while merging $LATEST" >&2
  git --no-pager diff --name-only --diff-filter=U >&2
  git merge --abort 2>/dev/null || true
  echo "!! tree restored, nothing pushed" >&2
  exit 2
fi

# <upstream-tag>-ui.N, N scanned so a second merge does not collide
N=1
while git rev-parse -q --verify "refs/tags/${LATEST}-ui.${N}" >/dev/null; do
  N=$((N + 1))
done
NEW_TAG="${LATEST}-ui.${N}"
git tag -a "$NEW_TAG" -m "fork image $NEW_TAG"

if [ "$PUSH" = "1" ]; then
  echo "-> pushing $BRANCH and $NEW_TAG"
  git push origin "$BRANCH"
  git push origin "$NEW_TAG"
else
  echo "-> --no-push: $NEW_TAG set locally"
fi

echo "== done: $NEW_TAG"
