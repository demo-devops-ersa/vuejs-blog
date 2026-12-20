#!/bin/sh
set -eu

API_BASE_URL="${API_BASE_URL:-http://localhost:8080}"
cat <<EOF > /usr/share/nginx/html/config.js
window.__ENV__ = {
  API_BASE_URL: "${API_BASE_URL}"
};
EOF
