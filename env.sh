#!/bin/sh
set -eu

RAW_ENV="${APP_ENV:-}"
LOWER_ENV="$(printf '%s' "$RAW_ENV" | tr '[:upper:]' '[:lower:]')"
case "$LOWER_ENV" in
  development|dev) PREFIX="dev" ;;
  testing|test) PREFIX="test" ;;
  production|prod) PREFIX="prod" ;;
  *) PREFIX="local" ;;
esac

if [ -n "${API_BASE_URL:-}" ]; then
  RESOLVED_API="$API_BASE_URL"
elif [ "$PREFIX" = "dev" ] || [ "$PREFIX" = "test" ]; then
  RESOLVED_API="https://${PREFIX}-api.exportweb.app"
else
  RESOLVED_API="http://localhost:8080"
fi

if [ -n "${CMS_URL:-}" ]; then
  RESOLVED_CMS="$CMS_URL"
elif [ "$PREFIX" = "dev" ] || [ "$PREFIX" = "test" ]; then
  RESOLVED_CMS="https://${PREFIX}-cms.exportweb.app"
else
  RESOLVED_CMS="http://localhost:3000"
fi

cat <<EOF > /usr/share/nginx/html/config.js
window.__ENV__ = {
  APP_ENV: "${PREFIX}",
  API_BASE_URL: "${RESOLVED_API}",
  CMS_URL: "${RESOLVED_CMS}"
};
EOF
