#!/usr/bin/env bash
# Creates five local WP-CLI test accounts, one per trust boundary, each with a
# freshly generated, unique local-only password. Passwords are never
# hardcoded and are written only to a gitignored credentials file.
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
LAB_SCRIPT="${REPO_ROOT}/scripts/lab.sh"
CREDS_FILE="${REPO_ROOT}/.security-research/local-credentials.md"

ROLES=(subscriber contributor author editor administrator)

generate_password() {
  if command -v openssl >/dev/null 2>&1; then
    openssl rand -base64 24 | tr -dc 'A-Za-z0-9' | head -c 32
  else
    LC_ALL=C tr -dc 'A-Za-z0-9' < /dev/urandom | head -c 32
  fi
}

mkdir -p "$(dirname "${CREDS_FILE}")"

{
  echo "# Local Test Credentials"
  echo
  echo "Generated: $(date -u +%Y-%m-%dT%H:%M:%SZ)"
  echo
  echo "Local-only test accounts for role-based security research. Never reuse"
  echo "these passwords elsewhere. This file is gitignored — never commit it."
  echo
} > "${CREDS_FILE}"

for role in "${ROLES[@]}"; do
  username="researcher-${role}"
  email="${role}@lab.local.test"
  password="$(generate_password)"

  echo "Creating ${role} account (${username}) ..."
  "${LAB_SCRIPT}" cli -- user create "${username}" "${email}" \
    --role="${role}" --user_pass="${password}"

  {
    echo "## ${role}"
    echo
    echo "- Username: \`${username}\`"
    echo "- Email: \`${email}\`"
    echo "- Password: \`${password}\`"
    echo
  } >> "${CREDS_FILE}"
done

echo "All five test accounts created."
echo "Credentials written to ${CREDS_FILE} (gitignored, local-only)."
