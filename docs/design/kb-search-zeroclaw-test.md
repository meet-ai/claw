# 测试 ZeroClaw 是否会调用 kbsearch

## 前置

1. **kbsearch 在 PATH**：执行 `which kbsearch` 有输出（如 `/usr/local/bin/kbsearch`），或先跑 `./scripts/install-kbsearch.sh`。
2. **config 放行**：ZeroClaw 实际使用的 `config.toml`（多为 `~/.zeroclaw/config.toml`）里 `autonomy.allowed_commands` 包含 `kbsearch`。本仓库根目录的 `config.toml` 已含，若你用自己的 config，需手动加入。
3. **SOUL/AGENTS 有规则**：ZeroClaw 加载的 workspace 里 SOUL.md、AGENTS.md 含有「知识库检索 (kb_search)」那一块。本仓库 `workspace/SOUL.md`、`workspace/AGENTS.md` 已含；若用 `~/.zeroclaw/workspace/`，需把该块复制过去。
4. **知识库有索引**：在 **workspace 根目录** 已执行过 `kbsearch index`，且 `workspace/kb/` 下有若干 `.md` 和生成的 `kb.fts5.db`。

## 方式一：用本仓库当 workspace（推荐先这样测）

```bash
cd /Users/meetai/claw
# 确保索引存在
kbsearch index

# 单轮提问，触发知识库检索
ZEROCLAW_WORKSPACE=/Users/meetai/claw zeroclaw agent -m "知识库里关于 LLM 记忆的有什么"
```

- 若 ZeroClaw 用的不是本仓库里的 config，需保证当前用的 config 里也有 `allowed_commands` 含 `kbsearch`（可临时把本仓库的 `config.toml` 复制到 `~/.zeroclaw/config.toml` 测，或只合并 `allowed_commands`）。

## 方式二：用默认 ~/.zeroclaw/workspace

```bash
# 把规则和脚本同步到默认 workspace
cp /Users/meetai/claw/workspace/SOUL.md /Users/meetai/claw/workspace/AGENTS.md ~/.zeroclaw/workspace/
mkdir -p ~/.zeroclaw/workspace/scripts
cp /Users/meetai/claw/workspace/scripts/kb_search.sh ~/.zeroclaw/workspace/scripts/
chmod +x ~/.zeroclaw/workspace/scripts/kb_search.sh

# 建索引（在 workspace 根目录执行）
cd ~/.zeroclaw/workspace
kbsearch index

# 单轮提问
zeroclaw agent -m "知识库里关于 LLM 记忆的有什么"
```

## 如何确认「调用了 kbsearch」

1. **看回复内容**：若返回了与 `workspace/kb/*.md` 一致的内容（例如 LLM 记忆、ZeroClaw 工具等），并带有 source/snippet 式说明，说明 agent 已用检索结果组答，即间接说明调用了 kbsearch。
2. **看审计日志**：若开启了 `[security.audit]`，在 `audit.log` 里搜 `kbsearch` 或 `shell`，看是否有执行 `kbsearch "..."` 的记录。
3. **看终端输出**：`zeroclaw agent` 若打印 tool call，应能看到一次 shell 调用，参数里包含 `kbsearch` 和你的问句。

## 若没调用

- 确认 SOUL/AGENTS 的「知识库检索」块在 ZeroClaw 实际加载的 SOUL.md、AGENTS.md 里（例如用默认 workspace 时改的是 `~/.zeroclaw/workspace/` 下的文件）。
- 确认 `allowed_commands` 里是 `kbsearch`（或脚本全路径），且 daemon 已重启（若改过 config）。
- 换更直白的问法再试，例如：「查一下知识库」「笔记里有没有讲 ZeroClaw 的」「用 kbsearch 搜一下 LLM 记忆」。
