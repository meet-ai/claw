# 14：Semantic Memory Search（语义记忆检索）

在现有 Markdown 记忆文件之上加一层向量索引，支持按「意思」检索记忆，而不是仅关键词；memsearch 支持混合检索（向量 + BM25）与本地 embedding。

---

## 目标

- 将 workspace 下的 memory 目录（或指定 .md 目录）索引到向量库（如 Milvus），支持按语义查询。
- 用户问「当时我们选的缓存方案是啥」时，即使原文没写「缓存」二字也能命中相关记忆。
- 可选：文件变更时自动 reindex（memsearch watch），或定时重建索引。

---

## 前置条件

- **memsearch**：Python 3.10+，`pip install memsearch`；可选 `memsearch[local]` 做本地 embedding；若用 Milvus 需可访问。
- **ZeroClaw**：不强制；memsearch 为独立 CLI/库，agent 可通过 shell 调用 `memsearch search "…"`，或由用户/脚本在外部查，再把结果交给 agent。

---

## ZeroClaw 实现

### 1. 本机安装与建索引

```bash
pip install memsearch
memsearch config init
memsearch index ~/.zeroclaw/workspace/memory/
```

可选：`memsearch watch ~/.zeroclaw/workspace/memory/` 做实时同步。

### 2. 检索方式

- **方式 A**：用户在本机执行 `memsearch search "查询"`，把输出贴给 agent 或发到 Discord，由 agent 基于结果回答。
- **方式 B**：在 SOUL 中约定「当用户问记忆/历史决策类问题且需要按意思查时，调用 `memsearch search "…"`（若允许 shell）并基于返回内容回答」。

### 3. SOUL 约定（若 agent 可调 memsearch）

```markdown
## 语义记忆检索

当用户问「当时我们怎么定的 X」「以前讨论过 Y 吗」等需要从历史记忆中按意思查找时：
1. 使用 memsearch search 查询（例如执行 scripts/memsearch_query.sh "<用户问题>"），获取 top-k 结果。
2. 基于返回的片段与来源文件回答用户，并注明出处。
若 memsearch 未安装或不可用，则回退到 memory_search 或文件 grep。
```

---

## OpenClaw 实现

memsearch 与 OpenClaw 解耦，用法相同：在记忆目录上 `memsearch index`，需要时 `memsearch search`；OpenClaw agent 若可执行 shell，也可在规则中约定上述调用。详见 [semantic-memory-search](awesome-openclaw-usecases/usecases/semantic-memory-search.md)。

---

## 易错点

- **索引与源文件**：memsearch 以 .md 为源，索引可重建；不要依赖索引为唯一存储。
- **ZeroClaw 权限**：若 agent 不允许执行外部命令，则只能由用户或 cron 跑 memsearch，再把结果提供给 agent。
