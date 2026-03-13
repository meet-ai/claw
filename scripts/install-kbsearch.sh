#!/usr/bin/env bash
# 构建后执行：将 kbsearch 安装到 /usr/local/bin
set -e
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
BIN="$ROOT/out/kbsearch/nativeImage.dest/native-executable"
if [[ ! -f "$BIN" ]]; then
  echo "请先执行: mill show kbsearch.nativeImage"
  exit 1
fi
cp "$BIN" "$ROOT/out/kbsearch/nativeImage.dest/kbsearch"
echo "安装到 /usr/local/bin/kbsearch (需 sudo)"
sudo cp "$ROOT/out/kbsearch/nativeImage.dest/kbsearch" /usr/local/bin/kbsearch
echo "完成: $(which kbsearch)"
