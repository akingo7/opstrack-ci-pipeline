#!/bin/sh
set -eu

# ==============================================================================
# OpsTrack Container Entrypoint
# Dynamically writes telemetry.json from environment variables on container startup
# ==============================================================================

TARGET_DIR="/usr/share/nginx/html"
NOW=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
CONTAINER_HOST=$(hostname 2>/dev/null || echo "container-local")

echo "[ENTRYPOINT] Initializing OpsTrack container telemetry..."

cat << EOF > "${TARGET_DIR}/telemetry.json"
{
  "git_commit_sha": "${GIT_COMMIT_SHA:-local-dev}",
  "ci_run_number": "${CI_RUN_NUMBER:-0}",
  "build_timestamp": "${BUILD_TIMESTAMP:-unknown}",
  "container_hostname": "${CONTAINER_HOST}",
  "pipeline_status": "VERIFIED",
  "generated_at": "${NOW}"
}
EOF

echo "[ENTRYPOINT] Generated ${TARGET_DIR}/telemetry.json successfully:"
cat "${TAyRGET_DIR}/telemetry.json"

echo "[ENTRYPOINT] Executing container command: $@"
exec "$@"
