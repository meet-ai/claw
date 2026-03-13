#!/usr/bin/env bash
# 用法: cron-to-discord.sh "<Webhook URL>" "<要发的内容>"
WEBHOOK_URL="$1"
CONTENT="$2"
if [[ -z "$WEBHOOK_URL" || -z "$CONTENT" ]]; then
  echo "Usage: $0 <WEBHOOK_URL> <CONTENT>" >&2
  exit 1
fi
PAYLOAD=$(printf '%s' "$CONTENT" | head -c 1900 | jq -Rs '{ content: . }')
curl -s -X POST "$WEBHOOK_URL" -H "Content-Type: application/json" -d "$PAYLOAD"
