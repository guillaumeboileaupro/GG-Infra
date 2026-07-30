#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENV_FILE="${ENV_FILE:-${ROOT_DIR}/.env.demo}"
EXPECTED_PROJECT="gg-project-demo"

fail() {
  echo "Validation du démonstrateur refusée: $*" >&2
  exit 1
}

read_env() {
  local key="$1"
  sed -n "s/^${key}=//p" "${ENV_FILE}" | tail -n 1 | tr -d '\r'
}

require_value() {
  local key="$1"
  local value
  value="$(read_env "${key}")"
  [[ -n "${value}" ]] || fail "${key} est vide ou absent."
  if printf '%s' "${value}" | grep -Eqi 'CHANGE_ME|REPLACE_ME|TODO|example\.com'; then
    fail "${key} contient encore une valeur d'exemple."
  fi
}

require_length() {
  local key="$1"
  local minimum="$2"
  local value
  value="$(read_env "${key}")"
  require_value "${key}"
  (( ${#value} >= minimum )) || fail "${key} doit contenir au moins ${minimum} caractères."
}

[[ -f "${ENV_FILE}" ]] || fail "fichier manquant: ${ENV_FILE}. Copiez .env.demo.example vers .env.demo."
command -v docker >/dev/null 2>&1 || fail "Docker n'est pas installé."
docker compose version >/dev/null 2>&1 || fail "le plugin Docker Compose n'est pas disponible."

PROJECT_NAME="$(read_env COMPOSE_PROJECT_NAME | tr -d '[:space:]')"
RESET_CONFIRM="$(read_env DEMO_RESET_CONFIRM | tr -d '[:space:]')"
DOMAIN_BASE="$(read_env DOMAIN_BASE | tr -d '[:space:]')"

[[ "${PROJECT_NAME}" == "${EXPECTED_PROJECT}" ]] || fail "COMPOSE_PROJECT_NAME doit valoir ${EXPECTED_PROJECT}."
[[ "${RESET_CONFIRM}" == "${EXPECTED_PROJECT}" ]] || fail "DEMO_RESET_CONFIRM doit valoir ${EXPECTED_PROJECT}."
[[ "${DOMAIN_BASE}" =~ ^[A-Za-z0-9.-]+$ ]] || fail "DOMAIN_BASE doit être un nom de domaine sans protocole ni chemin."

require_value ACME_EMAIL
[[ "$(read_env ACME_EMAIL)" =~ ^[^[:space:]@]+@[^[:space:]@]+\.[^[:space:]@]+$ ]] || fail "ACME_EMAIL n'est pas une adresse valide."

require_value MONGO_INITDB_ROOT_USERNAME
require_length MONGO_INITDB_ROOT_PASSWORD 20
require_value MONGO_DB
require_length REDIS_PASSWORD 20
require_length JWT_SECRET 32
require_length REFRESH_SECRET 32
require_length SESSION_SECRET 32

[[ "$(read_env FRONTEND_BASE_URL)" == "https://${DOMAIN_BASE}" ]] || fail "FRONTEND_BASE_URL doit valoir https://${DOMAIN_BASE}."
[[ "$(read_env API_BASE_URL)" == "https://api.${DOMAIN_BASE}" ]] || fail "API_BASE_URL doit valoir https://api.${DOMAIN_BASE}."
[[ "$(read_env APP_ORIGIN)" == "https://${DOMAIN_BASE}" ]] || fail "APP_ORIGIN doit valoir https://${DOMAIN_BASE}."
[[ "$(read_env CORS_ORIGIN)" == "https://${DOMAIN_BASE}" ]] || fail "CORS_ORIGIN doit valoir https://${DOMAIN_BASE}."

for key in FORCE_HTTPS STRICT_ORIGIN_CHECK ENABLE_SECURITY_HEADERS ENABLE_CSRF_PROTECTION; do
  [[ "$(read_env "${key}" | tr '[:upper:]' '[:lower:]' | tr -d '[:space:]')" == "true" ]] \
    || fail "${key} doit valoir true."
done

[[ "$(read_env TRAEFIK_HTTP_PORT | tr -d '[:space:]')" == "80" ]] || fail "TRAEFIK_HTTP_PORT doit valoir 80."
[[ "$(read_env TRAEFIK_HTTPS_PORT | tr -d '[:space:]')" == "443" ]] || fail "TRAEFIK_HTTPS_PORT doit valoir 443."

COMPOSE=(
  docker compose
  --env-file "${ENV_FILE}"
  -f "${ROOT_DIR}/docker-compose.yml"
  -f "${ROOT_DIR}/docker-compose.prod.yml"
  -f "${ROOT_DIR}/docker-compose.demo.yml"
)

TMP_CONFIG="$(mktemp /tmp/gg-project-demo-compose.XXXXXX.yml)"
trap 'rm -f "${TMP_CONFIG}"' EXIT

"${COMPOSE[@]}" config > "${TMP_CONFIG}"
[[ -s "${TMP_CONFIG}" ]] || fail "la configuration Compose rendue est vide."

grep -q "https://${DOMAIN_BASE}" "${TMP_CONFIG}" || fail "le domaine du front est absent de la configuration rendue."
grep -q "https://api.${DOMAIN_BASE}" "${TMP_CONFIG}" || fail "le domaine de l'API est absent de la configuration rendue."
grep -q 'REQUIRE_ADMIN_MFA: "true"' "${TMP_CONFIG}" || fail "la MFA administrateur n'est pas imposée."
grep -q 'VAULTWARDEN_SYNC_ENABLED: "false"' "${TMP_CONFIG}" || fail "la synchronisation Vaultwarden n'est pas désactivée."
grep -q 'STORAGE_REDUNDANCY_ENABLED: "false"' "${TMP_CONFIG}" || fail "la redondance de stockage personnelle n'est pas désactivée."

echo "Configuration du démonstrateur valide."
