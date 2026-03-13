#!/usr/bin/env bash
# Usage: ./add_comment.sh <task_id> <comment_text>
set -e
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
TASK_ID="${1:?need task_id}"
TEXT="${2:?need comment text}"

esc_json() {
  printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g' | sed ':a;N;$!ba;s/\n/\\n/g'
}
PAYLOAD="{\"task_id\": \"$TASK_ID\", \"content\": \"$(esc_json "$TEXT")\"}"
"$SCRIPT_DIR/todoist_api.sh" "comments" POST "$PAYLOAD"
