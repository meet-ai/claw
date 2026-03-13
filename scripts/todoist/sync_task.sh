#!/usr/bin/env bash
# Usage:
#   Create: ./sync_task.sh "任务标题" "In Progress" "" "计划描述（可选）"
#   Update: ./sync_task.sh "任务标题" "Done" "<task_id>" ""
# Status: In Progress | Waiting | Done
set -e
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
CONTENT="${1:?need content}"
STATUS="${2:?need status}"
TASK_ID="${3:-}"
DESCRIPTION="${4:-}"

PROJECT_ID="${TODOIST_PROJECT_ID:?set TODOIST_PROJECT_ID}"
SECTION_PROGRESS="${SECTION_ID_PROGRESS:-}"
SECTION_WAITING="${SECTION_ID_WAITING:-}"
SECTION_DONE="${SECTION_ID_DONE:-}"

case "$STATUS" in
  "In Progress"|"in progress") SECTION_ID="$SECTION_PROGRESS" ;;
  "Waiting"|"waiting")        SECTION_ID="$SECTION_WAITING" ;;
  "Done"|"done")              SECTION_ID="$SECTION_DONE" ;;
  *)                          SECTION_ID="" ;;
esac

# JSON escape: backslash, double-quote, newline -> \n
esc_json() {
  printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g' | sed ':a;N;$!ba;s/\n/\\n/g'
}

PAYLOAD="{\"content\": \"$(esc_json "$CONTENT")\""
[ -n "$SECTION_ID" ] && PAYLOAD="$PAYLOAD, \"section_id\": \"$SECTION_ID\""
if [ -z "$TASK_ID" ]; then
  [ -n "$PROJECT_ID" ] && PAYLOAD="$PAYLOAD, \"project_id\": \"$PROJECT_ID\""
fi
if [ -n "$DESCRIPTION" ]; then
  PAYLOAD="$PAYLOAD, \"description\": \"$(esc_json "$DESCRIPTION")\""
fi
PAYLOAD="$PAYLOAD}"

if [ -n "$TASK_ID" ]; then
  "$SCRIPT_DIR/todoist_api.sh" "tasks/$TASK_ID" POST "$PAYLOAD"
else
  "$SCRIPT_DIR/todoist_api.sh" "tasks" POST "$PAYLOAD"
fi
