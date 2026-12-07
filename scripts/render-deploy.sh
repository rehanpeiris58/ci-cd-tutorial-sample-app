#!/usr/bin/env bash
# Ask Render to run an exact image. Usage: RENDER_DEPLOY_HOOK=... scripts/render-deploy.sh <image@digest>
# Never enable `set -x` here: the hook URL is a credential.
set -euo pipefail
: "${RENDER_DEPLOY_HOOK:?not set: add it as a secret of the staging environment}"
img="$(jq -rn --arg v "$1" '$v|@uri')"
curl -fsS --max-time 30 --retry 3 -o /dev/null -X POST "${RENDER_DEPLOY_HOOK}&imgURL=${img}"
echo "deploy requested: $1"
