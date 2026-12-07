#!/usr/bin/env bash
# Wait until <base-url>/version reports <commit>. Usage: scripts/wait-for-version.sh <base-url> <commit>
set -euo pipefail
deadline=$((SECONDS + ${TIMEOUT_SECONDS:-600}))
while [ "$SECONDS" -lt "$deadline" ]; do
  got="$(curl -fsS --max-time 10 "${1%/}/version" 2>/dev/null | jq -r .commit 2>/dev/null || true)"
  [ "$got" = "$2" ] && { echo "live: $2"; exit 0; }
  echo "waiting (currently: ${got:-unreachable})"
  sleep 10
done
echo "timed out waiting for $2" >&2
exit 1
