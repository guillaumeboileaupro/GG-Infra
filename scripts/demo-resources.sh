#!/usr/bin/env bash
# Create or remove the external Docker networks and volumes of the demo stack.
# docker-compose.yml declares them external, so `docker compose up` never
# creates them and `docker compose down --volumes` never deletes them.
# Usage: demo-resources.sh create|remove-volumes|remove-networks
set -euo pipefail

PROJECT="gg-project-demo"
NETWORKS=(internal traefik vault)
VOLUMES=(mongo_data storage_data storage_disk1 storage_disk2)

case "${1:-}" in
  create)
    for network in "${NETWORKS[@]}"; do
      docker network inspect "${PROJECT}_${network}" >/dev/null 2>&1 \
        || docker network create "${PROJECT}_${network}" >/dev/null
    done
    for volume in "${VOLUMES[@]}"; do
      docker volume inspect "${PROJECT}_${volume}" >/dev/null 2>&1 \
        || docker volume create "${PROJECT}_${volume}" >/dev/null
    done
    ;;
  remove-volumes)
    for volume in "${VOLUMES[@]}"; do
      if docker volume inspect "${PROJECT}_${volume}" >/dev/null 2>&1; then
        docker volume rm "${PROJECT}_${volume}" >/dev/null
      fi
    done
    ;;
  remove-networks)
    for network in "${NETWORKS[@]}"; do
      if docker network inspect "${PROJECT}_${network}" >/dev/null 2>&1; then
        docker network rm "${PROJECT}_${network}" >/dev/null
      fi
    done
    ;;
  *)
    echo "Usage: $0 create|remove-volumes|remove-networks" >&2
    exit 2
    ;;
esac
