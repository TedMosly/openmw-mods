#!/usr/bin/env bash
# Check the actual push destination too, including "HEAD:other-name" pushes.
set -euo pipefail

check_branch() {
  local branch=$1
  local types='build|chore|ci|docs|feat|fix|perf|refactor|revert|style|test'
  if [[ $branch == main || $branch == dependabot/github_actions/* ]]; then
    return
  fi
  if ! [[ $branch =~ ^($types)/[a-z0-9]+(-[a-z0-9]+)*$ ]]; then
    printf 'Invalid branch "%s". Use type/kebab-case, e.g. fix/journal-scroll.\n' "$branch" >&2
    exit 1
  fi
}

if [[ -n ${GITHUB_HEAD_REF:-} ]]; then
  check_branch "$GITHUB_HEAD_REF"
elif [[ -n ${PRE_COMMIT_REMOTE_BRANCH:-} ]]; then
  if [[ $PRE_COMMIT_REMOTE_BRANCH == refs/heads/* ]]; then
    check_branch "${PRE_COMMIT_REMOTE_BRANCH#refs/heads/}"
  fi
elif branch=$(git symbolic-ref --quiet --short HEAD); then
  check_branch "$branch"
fi
