#!/usr/bin/env bash
set -euo pipefail

USER_ARG="${1:-${TRAEFIK_DASHBOARD_USER:-}}"
PASS_ARG="${2:-${TRAEFIK_DASHBOARD_PASS:-}}"

if [[ -z "${USER_ARG}" || -z "${PASS_ARG}" ]]; then
  echo "Usage: $0 <user> <password>" >&2
  echo "Or set TRAEFIK_DASHBOARD_USER and TRAEFIK_DASHBOARD_PASS in your environment." >&2
  exit 1
fi

mkdir -p "$(dirname "${BASH_SOURCE[0]}")/../traefik/dynamic"
OUTPUT_FILE="$(dirname "${BASH_SOURCE[0]}")/../traefik/dynamic/traefik-users.htpasswd"

HASH=$(openssl passwd -apr1 "${PASS_ARG}")
printf "%s:%s\n" "${USER_ARG}" "${HASH}" > "${OUTPUT_FILE}"

echo "Basic auth file generated at ${OUTPUT_FILE}"
