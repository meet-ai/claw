#!/usr/bin/env bash
# 注册每日 8:00 Morning Brief cron，简报发到 Discord。
# 用法: DISCORD_WEBHOOK_URL="https://..." ./add-morning-brief-cron.sh
#   或: ./add-morning-brief-cron.sh "https://..."
set -e
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ZEROCLAW_SCRIPTS="${ZEROCLAW_SCRIPTS:-$HOME/.zeroclaw/scripts}"
WEBHOOK="${DISCORD_WEBHOOK_URL:-$1}"
if [[ -z "$WEBHOOK" ]]; then
  echo "Usage: DISCORD_WEBHOOK_URL=<url> $0   OR   $0 <webhook_url>" >&2
  exit 1
fi
if ! command -v jq &>/dev/null; then
  echo "Need jq. Run: brew install jq" >&2
  exit 1
fi
if ! command -v zeroclaw &>/dev/null; then
  echo "zeroclaw not in PATH." >&2
  exit 1
fi
PROMPT_FILE="$ZEROCLAW_SCRIPTS/morning-brief-prompt.txt"
if [[ ! -f "$PROMPT_FILE" ]]; then
  echo "Prompt file missing: $PROMPT_FILE" >&2
  exit 1
fi
CMD='OUT=$(zeroclaw agent -m "$(cat '"$ZEROCLAW_SCRIPTS"'/morning-brief-prompt.txt)" 2>&1); '"$ZEROCLAW_SCRIPTS"'/cron-to-discord.sh "'"$WEBHOOK"'" "$OUT"'
zeroclaw cron add --tz Asia/Shanghai "0 8 * * *" "$CMD"
echo "Morning brief cron added (8:00 Asia/Shanghai). Check: zeroclaw cron list"
