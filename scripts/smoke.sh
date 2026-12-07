#!/usr/bin/env bash
# Smoke tests against a running instance. Usage: scripts/smoke.sh <base-url> <expected-commit>
set -euo pipefail
base="${1%/}"
sha="$2"
tmp="$(mktemp)"
trap 'rm -f "$tmp"' EXIT

fail() { echo "FAIL: $*" >&2; exit 1; }

# check <path> <expected-status> <jq-assertion>
check() {
  local code
  code="$(curl -sS --max-time 30 -o "$tmp" -w '%{http_code}' "$base$1")" || fail "$1 unreachable"
  [ "$code" = "$2" ] || fail "$1 returned $code, expected $2"
  if grep -qE 'Traceback|Werkzeug Debugger' "$tmp"; then fail "$1 leaks debug output"; fi
  if [ -n "$3" ]; then jq -e "$3" "$tmp" >/dev/null || fail "$1 body: $(head -c 200 "$tmp")"; fi
  echo "ok: $1 -> $code"
}

check /health 200 '.status == "ok"'
check / 200 '.status == "ok"'
check /version 200 ".commit == \"$sha\""
check /menu 200 '.today_special == "Baked potatoes" and .price == 350'   # migrations and seed ran
check /no-such-page 404 ''
