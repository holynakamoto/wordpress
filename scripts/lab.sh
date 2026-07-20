#!/usr/bin/env bash
# Wrapper around the official wordpress-develop npm/wp-env toolchain, so the
# researcher never has to remember the underlying paths or command names.
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
LAB_DIR="${REPO_ROOT}/wordpress-develop"

usage() {
  cat <<'EOF'
Usage: scripts/lab.sh <command> [args]

Commands:
  start              First-run install (npm ci/install, build:dev, env:start, env:install)
                     or start an already-installed lab.
  stop               Stop the lab without deleting its data.
  reset --confirm    Destructively reset lab containers and data. Requires --confirm.
  cli -- <args>      Run WP-CLI inside the lab, e.g. scripts/lab.sh cli -- core version
  test               Run the WordPress PHP test suite.
EOF
}

require_lab_dir() {
  if [[ ! -d "${LAB_DIR}" ]]; then
    echo "ERROR: ${LAB_DIR} not found. Run scripts/setup-lab.sh first." >&2
    exit 1
  fi
}

check_tool_versions() {
  if ! command -v docker >/dev/null 2>&1; then
    echo "ERROR: Docker is not installed or not on PATH. Install Docker Desktop and retry." >&2
    exit 1
  fi

  if ! docker info >/dev/null 2>&1; then
    echo "ERROR: Docker is installed but the daemon is not running. Start Docker Desktop and retry." >&2
    exit 1
  fi

  if ! command -v node >/dev/null 2>&1; then
    echo "ERROR: Node.js is not installed or not on PATH. Install Node.js 20.x and retry." >&2
    exit 1
  fi

  local node_major
  node_major="$(node -v | sed -E 's/^v([0-9]+).*/\1/')"
  if [[ "${node_major}" != "20" ]]; then
    echo "ERROR: Node.js 20.x is required, found $(node -v). Install Node.js 20.x and retry." >&2
    exit 1
  fi

  if ! command -v npm >/dev/null 2>&1; then
    echo "ERROR: npm is not installed or not on PATH. Install npm 10.x (bundled with Node.js 20.x) and retry." >&2
    exit 1
  fi

  local npm_major
  npm_major="$(npm -v | cut -d. -f1)"
  if [[ "${npm_major}" != "10" ]]; then
    echo "ERROR: npm 10.x is required, found $(npm -v). Install npm 10.x and retry." >&2
    exit 1
  fi
}

cmd_start() {
  require_lab_dir
  check_tool_versions

  (
    cd "${LAB_DIR}"

    if [[ -f package-lock.json ]]; then
      if npm ci --dry-run >/dev/null 2>&1; then
        echo "Installing dependencies with npm ci ..."
        npm ci
      else
        echo "ERROR: package-lock.json is out of sync with package.json (npm ci would fail)." >&2
        echo "Resolve the lockfile drift manually — this script will not silently run npm install to regenerate it." >&2
        exit 1
      fi
    else
      echo "No package-lock.json found, falling back to npm install ..."
      npm install
    fi

    npm run build:dev
    npm run env:start
    npm run env:install
  )
}

cmd_stop() {
  require_lab_dir
  ( cd "${LAB_DIR}" && npm run env:stop )
}

cmd_reset() {
  echo "WARNING: this destructively deletes all lab containers and data." >&2
  echo "Preserve any evidence (.security-research/evidence/) and needed database state before continuing." >&2

  if [[ "${1:-}" != "--confirm" ]]; then
    echo "ERROR: refusing to reset without --confirm. Re-run as: scripts/lab.sh reset --confirm" >&2
    exit 1
  fi

  require_lab_dir
  check_tool_versions
  ( cd "${LAB_DIR}" && npm run env:reset )
}

cmd_cli() {
  require_lab_dir
  check_tool_versions

  if [[ "${1:-}" == "--" ]]; then
    shift
  fi

  ( cd "${LAB_DIR}" && npm run env:cli -- "$@" )
}

cmd_test() {
  require_lab_dir
  check_tool_versions
  ( cd "${LAB_DIR}" && npm run test:php )
}

main() {
  if [[ $# -eq 0 ]]; then
    usage
    exit 1
  fi

  local command="$1"
  shift

  case "${command}" in
    start) cmd_start "$@" ;;
    stop) cmd_stop "$@" ;;
    reset) cmd_reset "$@" ;;
    cli) cmd_cli "$@" ;;
    test) cmd_test "$@" ;;
    *)
      usage
      exit 1
      ;;
  esac
}

main "$@"
