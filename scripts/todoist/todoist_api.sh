#!/usr/bin/env bash
# Usage: ./todoist_api.sh <endpoint> <method> [data_json]
# Example: ./todoist_api.sh "tasks" POST '{"content":"x","project_id":"123"}'
set -e
ENDPOINT="${1:?need endpoint}"
METHOD="${2:?need method}"
DATA="${3:-}"

if [ -z "${TODOIST_TOKEN:-}" ]; then
  echo "TODOIST_TOKEN not set" >&2
  exit 1
fi

BASE="https://api.todoist.com/rest/v2"
if [ -z "$DATA" ]; then
  curl -s -S -X "$METHOD" "$BASE/$ENDPOINT" \
    -H "Authorization: Bearer $TODOIST_TOKEN" \
    -H "X-Request-Id: $(uuidgen 2>/dev/null || echo "$$-$(date +%s)")"
else
  curl -s -S -X "$METHOD" "$BASE/$ENDPOINT" \
    -H "Authorization: Bearer $TODOIST_TOKEN" \
    -H "Content-Type: application/json" \
    -H "X-Request-Id: $(uuidgen 2>/dev/null || echo "$$-$(date +%s)")" \
    -d "$DATA"
fi
