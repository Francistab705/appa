#!/usr/bin/env bash
set -euo pipefail

ENV_FILE=".env"

# Initialize variables we care about (optional)
HOMARR=""
REDIS_DATA_DIR=""
LIBRECHAT=""
POSTGRES_DATA_DIR=""
ENTRYPOINT_DATA_DIR=""
NEXTCLOUD_DIR=""
FIREFLY_DATA_DIR=""

# Safely read only the path-related vars from .env
if [[ -f "$ENV_FILE" ]]; then
  while IFS= read -r line; do
    case "$line" in
      HOMARR=*|REDIS_DATA_DIR=*|LIBRECHAT=*|POSTGRES_DATA_DIR=*|ENTRYPOINT_DATA_DIR=*|NEXTCLOUD_DIR=*|FIREFLY_DATA_DIR=* )
        # eval is ok here because values are simple paths with no $ expansion
        eval "$line"
        ;;
      *)
        # ignore everything else (including TRAEFIK_DASHBOARD_USERS)
        :
        ;;
    esac
  done < "$ENV_FILE"
else
  echo "⚠️  .env not found; continuing with default paths where possible"
fi

# Build list of dirs to create
DIRS=(
  "/srv/traefik/dynamic"
  "/srv/traefik/acme"
)

[[ -n "${HOMARR:-}" ]] && DIRS+=(
  "${HOMARR}/configs"
  "${HOMARR}/icons"
  "${HOMARR}/data"
)

[[ -n "${REDIS_DATA_DIR:-}" ]] && DIRS+=("${REDIS_DATA_DIR}")

[[ -n "${LIBRECHAT:-}" ]] && DIRS+=(
  "${LIBRECHAT}/images"
  "${LIBRECHAT}/uploads"
  "${LIBRECHAT}/logs"
  "${LIBRECHAT}/meili_data_v1.12"
)

[[ -n "${POSTGRES_DATA_DIR:-}" ]] && DIRS+=("${POSTGRES_DATA_DIR}/pgdata2")

[[ -n "${ENTRYPOINT_DATA_DIR:-}" ]] && DIRS+=("${ENTRYPOINT_DATA_DIR}")

[[ -n "${NEXTCLOUD_DIR:-}" ]] && DIRS+=("${NEXTCLOUD_DIR}")

[[ -n "${FIREFLY_DATA_DIR:-}" ]] && DIRS+=("${FIREFLY_DATA_DIR}")

# Create directories
for d in "${DIRS[@]}"; do
  [[ -z "$d" ]] && continue
  sudo install -d -m 755 "$d"
done

# Traefik ACME file
sudo install -d -m 755 /srv/traefik/acme
sudo touch /srv/traefik/acme/acme.json
sudo chmod 600 /srv/traefik/acme/acme.json

echo "✅ bootstrap-paths: folders ready."
