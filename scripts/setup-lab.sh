#!/usr/bin/env bash
# Clone WordPress/wordpress-develop (trunk) into a gitignored directory at the
# repo root, preserving full Git metadata for later revision/diff analysis.
# Never overwrites an existing checkout, especially one with local changes.
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
LAB_DIR="${REPO_ROOT}/wordpress-develop"
REMOTE_URL="https://github.com/WordPress/wordpress-develop.git"
BRANCH="trunk"

if [[ -d "${LAB_DIR}" ]]; then
  if [[ ! -d "${LAB_DIR}/.git" ]]; then
    echo "ERROR: ${LAB_DIR} exists but is not a git checkout." >&2
    echo "Refusing to touch it — move it aside or remove it manually before re-running." >&2
    exit 1
  fi

  if [[ -n "$(git -C "${LAB_DIR}" status --porcelain)" ]]; then
    echo "ERROR: ${LAB_DIR} already exists and has uncommitted or untracked changes." >&2
    echo "Refusing to overwrite it. Commit, stash, or move it aside before re-running." >&2
    exit 1
  fi

  echo "Existing clean checkout found at ${LAB_DIR} — nothing to do."
  echo "Current commit: $(git -C "${LAB_DIR}" rev-parse HEAD)"
  exit 0
fi

echo "Cloning ${REMOTE_URL} (${BRANCH}) into ${LAB_DIR} ..."
git clone --branch "${BRANCH}" "${REMOTE_URL}" "${LAB_DIR}"
echo "Clone complete at commit $(git -C "${LAB_DIR}" rev-parse HEAD)"
