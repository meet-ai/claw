#!/usr/bin/env bash
# 知识库检索：转发给 kbsearch。从 workspace 根目录执行时默认检索 workspace/kb。
# 用法: kb_search.sh "<query>" [--max N] [--kb PATH]
# 可选环境变量: KB_PATH 覆盖默认 kb 路径（传 --kb "$KB_PATH"）
set -e
QUERY="$1"
if [[ -z "$QUERY" ]]; then
  echo "用法: kb_search.sh \"<检索问句>\" [--max N] [--kb PATH]"
  exit 1
fi
shift || true
ARGS=("$QUERY" "$@")
if [[ -n "$KB_PATH" ]]; then
  ARGS+=("--kb" "$KB_PATH")
fi
exec kbsearch "${ARGS[@]}"
