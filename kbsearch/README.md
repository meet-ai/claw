# kb_search

知识库检索：FTS5 全文检索，支持 GraalVM native image 单文件二进制。

## 构建

```bash
# JVM 运行
mill kbsearch.run -- <query> [--max N] [--kb PATH]
mill kbsearch.run -- index [--kb PATH] [--out DB]

# 生成 native 二进制（需 GraalVM，Mill 会自动下载）
mill show kbsearch.nativeImage
# 产物: out/kbsearch/nativeImage.dest/native-executable
# 复制为 kbsearch 并安装到 /usr/local/bin:
cp out/kbsearch/nativeImage.dest/native-executable out/kbsearch/nativeImage.dest/kbsearch
sudo cp out/kbsearch/nativeImage.dest/kbsearch /usr/local/bin/
```

## 用法

- **检索**: `kb_search <query> [--max N] [--kb PATH]`，默认 `workspace/kb`，最多 5 条。
- **建索引**: `kb_search index [--kb PATH] [--out DB]`，默认在 kb 目录下生成 `kb.fts5.db`。

## Native Image

- 使用 `build.mill` 中 `NativeImageModule`，`mill show kbsearch.nativeImage` 生成单文件可执行。
- sqlite-jdbc 需 `--initialize-at-build-time=org.sqlite.util.ProcessRunner,OSInfo`，已写在 `nativeImageOptions`。

## ZeroClaw 对接（方式 B：Shell）

- 将 `kbsearch` 安装到 PATH（如 `sudo cp out/kbsearch/nativeImage.dest/native-executable /usr/local/bin/kbsearch`）。
- 在 `config.toml` 的 `autonomy.allowed_commands` 中加入 `kbsearch`（本仓库示例 config 已包含）。
- 在 SOUL.md / AGENTS.md 中加入「知识库检索」规则：用户问知识库时先执行 `kbsearch "<问句>"`，再根据输出回答（本仓库 `workspace/SOUL.md`、`workspace/AGENTS.md` 已含示例块）。
- 可选：在 workspace 下放 `scripts/kb_search.sh` 转发到 `kbsearch`（本仓库 `workspace/scripts/kb_search.sh` 已提供）。
- 索引：在 workspace 根目录执行 `kbsearch index` 对 `workspace/kb` 建 FTS5 索引；入库后需定期或按需重跑以更新检索。
