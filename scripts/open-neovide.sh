#!/usr/bin/env bash
# 直接打开 Neovide 并激活到前台，不经过 AI
# 用法: ./open-neovide.sh [路径]，不传则用当前目录
DIR="${1:-.}"
ABS_PATH=$(cd "$DIR" 2>/dev/null && pwd)
if [[ -z "$ABS_PATH" ]]; then
  echo "无效路径: $DIR" >&2
  exit 1
fi
open -a Neovide "$ABS_PATH" && osascript -e 'tell application "Neovide" to activate'
