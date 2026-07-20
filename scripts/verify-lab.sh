#!/usr/bin/env bash
# Runs the setup-completion checks from the lab PRD, in order, printing one
# pass/fail summary line per check plus an overall pass/fail count.
set -uo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
LAB_DIR="${REPO_ROOT}/wordpress-develop"
BASE_URL="http://localhost:8889"
ADMIN_USER="admin"
ADMIN_PASS="password"

PASS_COUNT=0
FAIL_COUNT=0

report() {
  local label="$1"
  local status="$2"
  local detail="${3:-}"

  if [[ "${status}" == "pass" ]]; then
    echo "PASS: ${label}"
    PASS_COUNT=$((PASS_COUNT + 1))
  else
    echo "FAIL: ${label}${detail:+ -- ${detail}}"
    FAIL_COUNT=$((FAIL_COUNT + 1))
  fi
}

check_containers() {
  if ! command -v docker >/dev/null 2>&1; then
    report "Docker containers healthy" "fail" "docker not installed"
    return
  fi

  local running unhealthy
  running="$(docker ps --filter "label=com.docker.compose.project" --format '{{.Names}}' 2>/dev/null | wc -l | tr -d ' ')"
  unhealthy="$(docker ps --filter "label=com.docker.compose.project" --format '{{.Status}}' 2>/dev/null | grep -vc "Up")"

  if [[ "${running}" -gt 0 && "${unhealthy}" -eq 0 ]]; then
    report "Docker containers healthy" "pass"
  else
    report "Docker containers healthy" "fail" "no healthy wp-env containers found -- is the lab running?"
  fi
}

check_homepage() {
  local code
  code="$(curl -s -o /dev/null -w '%{http_code}' --max-time 5 "${BASE_URL}/" 2>/dev/null)"
  code="${code:-000}"

  if [[ "${code}" == 000 ]]; then
    report "${BASE_URL}/ responds" "fail" "connection failed -- is port 8889 bound and is the lab running?"
  elif [[ "${code}" =~ ^2 ]]; then
    report "${BASE_URL}/ responds" "pass"
  else
    report "${BASE_URL}/ responds" "fail" "HTTP ${code}"
  fi
}

check_rest_api() {
  local body
  body="$(curl -s --max-time 5 "${BASE_URL}/wp-json/" 2>/dev/null)"

  if [[ -z "${body}" ]]; then
    report "${BASE_URL}/wp-json/ returns valid JSON" "fail" "empty response"
    return
  fi

  if command -v node >/dev/null 2>&1 && echo "${body}" | node -e 'JSON.parse(require("fs").readFileSync(0, "utf8"))' >/dev/null 2>&1; then
    report "${BASE_URL}/wp-json/ returns valid JSON" "pass"
  else
    report "${BASE_URL}/wp-json/ returns valid JSON" "fail" "response was not valid JSON"
  fi
}

check_admin_login() {
  local cookie_jar code has_auth_cookie
  cookie_jar="$(mktemp)"

  code="$(curl -s -o /dev/null -w '%{http_code}' --max-time 5 -c "${cookie_jar}" \
    --data-urlencode "log=${ADMIN_USER}" \
    --data-urlencode "pwd=${ADMIN_PASS}" \
    --data-urlencode "wp-submit=Log In" \
    "${BASE_URL}/wp-login.php" 2>/dev/null)"
  code="${code:-000}"

  has_auth_cookie="no"
  if grep -q "wordpress_logged_in" "${cookie_jar}" 2>/dev/null; then
    has_auth_cookie="yes"
  fi
  rm -f "${cookie_jar}"

  if [[ "${code}" =~ ^3 && "${has_auth_cookie}" == "yes" ]]; then
    report "Administrator login works" "pass"
  else
    report "Administrator login works" "fail" "no auth cookie set by wp-login.php"
  fi
}

check_wp_cli_version() {
  if [[ ! -d "${LAB_DIR}" ]]; then
    report "npm run env:cli -- core version" "fail" "${LAB_DIR} not found"
    return
  fi

  local output
  output="$(cd "${LAB_DIR}" && npm run env:cli -- core version 2>/dev/null)"

  if echo "${output}" | grep -qE '[0-9]+\.[0-9]+'; then
    report "npm run env:cli -- core version" "pass"
  else
    report "npm run env:cli -- core version" "fail" "no version string in output"
  fi
}

check_php_test() {
  if [[ ! -d "${LAB_DIR}" ]]; then
    report "Representative PHP test executes" "fail" "${LAB_DIR} not found"
    return
  fi

  if (cd "${LAB_DIR}" && npm run test:php >/dev/null 2>&1); then
    report "Representative PHP test executes" "pass"
  else
    report "Representative PHP test executes" "fail" "test runner exited non-zero"
  fi
}

main() {
  check_containers
  check_homepage
  check_rest_api
  check_admin_login
  check_wp_cli_version
  check_php_test

  echo
  echo "Summary: ${PASS_COUNT} passed, ${FAIL_COUNT} failed"

  if [[ "${FAIL_COUNT}" -gt 0 ]]; then
    exit 1
  fi
}

main "$@"
