#!/usr/bin/env bash
# Dumps current WordPress, PHP, web server, and MySQL container logs into a
# timestamped folder under .security-research/evidence/logs/. Evidence is
# gitignored and must never be committed or shared outside this machine.
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TIMESTAMP="$(date -u +%Y%m%dT%H%M%SZ)"
LOG_DIR="${REPO_ROOT}/.security-research/evidence/logs/${TIMESTAMP}"

if ! command -v docker >/dev/null 2>&1; then
  echo "ERROR: Docker is not installed or not on PATH. Install Docker Desktop and retry." >&2
  exit 1
fi

if ! docker info >/dev/null 2>&1; then
  echo "ERROR: Docker is installed but the daemon is not running. Start Docker Desktop and retry." >&2
  exit 1
fi

containers="$(docker ps -a --filter "label=com.docker.compose.project" --format '{{.Names}}' 2>/dev/null || true)"

if [[ -z "${containers}" ]]; then
  echo "ERROR: no wp-env containers found. Run scripts/setup-lab.sh and scripts/lab.sh start first." >&2
  exit 1
fi

mkdir -p "${LOG_DIR}"

status=0
while IFS= read -r container; do
  [[ -z "${container}" ]] && continue
  echo "Capturing logs for ${container} ..."
  if ! docker logs "${container}" > "${LOG_DIR}/${container}.log" 2>&1; then
    echo "WARNING: failed to capture logs for ${container}" >&2
    status=1
  fi
done <<< "${containers}"

echo "Logs captured to ${LOG_DIR}"
exit "${status}"
