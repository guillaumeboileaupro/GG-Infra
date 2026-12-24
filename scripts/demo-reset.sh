#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENV_FILE="${ENV_FILE:-${ROOT_DIR}/.env.demo}"
EXPECTED_PROJECT="gg-project-demo"

if [[ ! -f "${ENV_FILE}" ]]; then
  echo "Fichier manquant: ${ENV_FILE}" >&2
  exit 1
fi

PROJECT_NAME="$(sed -n 's/^COMPOSE_PROJECT_NAME=//p' "${ENV_FILE}" | tail -n 1 | tr -d '\r[:space:]')"
RESET_CONFIRM="$(sed -n 's/^DEMO_RESET_CONFIRM=//p' "${ENV_FILE}" | tail -n 1 | tr -d '\r[:space:]')"

if [[ "${PROJECT_NAME}" != "${EXPECTED_PROJECT}" || "${RESET_CONFIRM}" != "${EXPECTED_PROJECT}" ]]; then
  echo "Refus de supprimer les données: les deux garde-fous doivent valoir ${EXPECTED_PROJECT}." >&2
  exit 1
fi

ENV_FILE="${ENV_FILE}" bash "${ROOT_DIR}/scripts/demo-validate.sh"

COMPOSE=(
  docker compose
  --env-file "${ENV_FILE}"
  -f "${ROOT_DIR}/docker-compose.yml"
  -f "${ROOT_DIR}/docker-compose.prod.yml"
  -f "${ROOT_DIR}/docker-compose.demo.yml"
)

"${COMPOSE[@]}" down --remove-orphans --volumes
# External volumes survive `down --volumes`: remove them explicitly.
bash "${ROOT_DIR}/scripts/demo-resources.sh" remove-volumes
bash "${ROOT_DIR}/scripts/demo-resources.sh" create
"${COMPOSE[@]}" up -d --build
"${COMPOSE[@]}" ps
