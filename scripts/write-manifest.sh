#!/usr/bin/env bash
# Records the exact wordpress-develop commit, toolchain versions, and active
# container configuration into a timestamped, committable manifest file.
# Contains only environment metadata -- never vulnerability details.
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
LAB_DIR="${REPO_ROOT}/wordpress-develop"
MANIFEST_DIR="${REPO_ROOT}/.security-research/manifests"

mkdir -p "${MANIFEST_DIR}"

TIMESTAMP="$(date -u +%Y%m%dT%H%M%SZ)"
MANIFEST_FILE="${MANIFEST_DIR}/${TIMESTAMP}.md"

if [[ -d "${LAB_DIR}/.git" ]]; then
  WP_COMMIT="$(git -C "${LAB_DIR}" rev-parse HEAD)"
  WP_BRANCH="$(git -C "${LAB_DIR}" rev-parse --abbrev-ref HEAD)"
else
  WP_COMMIT="unknown -- ${LAB_DIR} not found, run scripts/setup-lab.sh first"
  WP_BRANCH="unknown"
fi

NODE_VERSION="not installed"
command -v node >/dev/null 2>&1 && NODE_VERSION="$(node -v)"

NPM_VERSION="not installed"
command -v npm >/dev/null 2>&1 && NPM_VERSION="$(npm -v)"

DOCKER_VERSION="not installed"
command -v docker >/dev/null 2>&1 && DOCKER_VERSION="$(docker --version)"

CONTAINER_CONFIG="(docker not available)"
if command -v docker >/dev/null 2>&1; then
  if docker info >/dev/null 2>&1; then
    CONTAINER_CONFIG="$(docker ps --filter "label=com.docker.compose.project" --format '{{.Names}}\t{{.Image}}\t{{.Status}}' 2>/dev/null)"
    if [[ -z "${CONTAINER_CONFIG}" ]]; then
      CONTAINER_CONFIG="(no containers running)"
    fi
  else
    CONTAINER_CONFIG="(docker daemon not running)"
  fi
fi

cat > "${MANIFEST_FILE}" <<EOF
# Audit Manifest -- ${TIMESTAMP}

This manifest contains only environment/version metadata for reproducibility.
It must never contain vulnerability details, credentials, or evidence.

## WordPress source

- Directory: ${LAB_DIR}
- Commit: ${WP_COMMIT}
- Branch: ${WP_BRANCH}

## Toolchain versions

- Node.js: ${NODE_VERSION}
- npm: ${NPM_VERSION}
- Docker: ${DOCKER_VERSION}

## Active container configuration

\`\`\`
${CONTAINER_CONFIG}
\`\`\`
EOF

echo "Manifest written to ${MANIFEST_FILE}"
