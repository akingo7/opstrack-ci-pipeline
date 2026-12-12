#!/bin/sh
set -eu

# ==============================================================================
# OpsTrack Automated Pre-Flight Quality Gate (CI Verification Script)
# Executed by GitHub Actions on every pull request and commit push
# ==============================================================================

echo "=================================================="
echo " Starting OpsTrack Pre-Flight Verification Gate   "
echo "=================================================="

EXIT_CODE=0

# 1. Verify existence of required core application files
REQUIRED_FILES="index.html Dockerfile entrypoint.sh"
for file in $REQUIRED_FILES; do
  if [ -f "$file" ]; then
    echo "[PASS] Found required file: $file"
  else
    echo "[FAIL] Missing required file: $file" >&2
    EXIT_CODE=1
  fi
done

# 2. Check for required telemetry DOM IDs in index.html
REQUIRED_IDS="telemetry-sha telemetry-run telemetry-time telemetry-container telemetry-status"
for id in $REQUIRED_IDS; do
  if grep -q "id=\"$id\"" index.html 2>/dev/null; then
    echo "[PASS] Verified telemetry element: id=\"$id\""
  else
    echo "[FAIL] Missing telemetry element in index.html: id=\"$id\"" >&2
    EXIT_CODE=1
  fi
done

# 3. Verify Dockerfile defines expected build arguments
REQUIRED_ARGS="GIT_COMMIT_SHA CI_RUN_NUMBER BUILD_TIMESTAMP"
for arg in $REQUIRED_ARGS; do
  if grep -q "ARG $arg" Dockerfile 2>/dev/null; then
    echo "[PASS] Dockerfile defines build argument: ARG $arg"
  else
    echo "[FAIL] Dockerfile missing required ARG: $arg" >&2
    EXIT_CODE=1
  fi
done

# 4. Verify entrypoint.sh generates telemetry.json
if grep -q "telemetry.json" entrypoint.sh 2>/dev/null; then
  echo "[PASS] entrypoint.sh contains telemetry.json generator hook"
else
  echo "[FAIL] entrypoint.sh does not configure telemetry.json" >&2
  EXIT_CODE=1
fi

echo "=================================================="
if [ $EXIT_CODE -eq 0 ]; then
  echo " [SUCCESS] All OpsTrack CI pre-flight checks passed! "
  echo "=================================================="
  exit 0
else
  echo " [FAILURE] OpsTrack CI pre-flight checks failed!     "
  echo "=================================================="
  exit 1
fi
