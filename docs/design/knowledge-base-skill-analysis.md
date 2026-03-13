# Knowledge-Base 类 Skill 源码分析与 ZeroClaw 对接思路

基于对 [openclaw/skills](https://github.com/openclaw/skills) 仓库中多款「知识库」相关 skill 的查看，整理实现方式、复杂度和在 ZeroClaw 中的对接方式。

---

## 1. 分析的源码来源

| Skill | 路径 | 功能概要 |
|-------|------|----------|
| **knowledge-base-collector** | `skills/reed1898/knowledge-base-collector/` | URL/截图入库，index.jsonl + 按目录存 content.md/meta.json，**检索为 grep 级**（无向量） |
| **oee-knowledge-base** | `skills/odinbot33/oee-knowledge-base/` | URL 入库 + **SQLite 存 chunk + embedding**，语义检索（OpenAI text-embedding-3-small） |
| **librag-knowledge-recall** | `skills/7010g/librag-knowledge-recall/` | 调用**外部 LibRAG 服务** `/api/v1/librag/knowbase/recall` 做召回，自身无存储 |

ClawHub 上名为 “knowledge-base” 的 skill 可能对应其中某一款或类似实现；上面三款足以覆盖「纯文件 + 关键词」「自建 RAG」「外挂 RAG 服务」三种形态。

---

## 2. 各实现复杂度概览

### 2.1 reed1898/knowledge-base-collector（文件 + 关键词）

- **入库**：`ingest_url.py`（约 267 行）
  - 用 **r.jina.ai** 抓 URL 正文（无需 key）
  - 按 URL hash 去重，落盘为 `kb/20_Inbox/urls/<YYYY-MM>/<slug>/content.md` + `meta.json`
  - 追加一条记录到 `kb/20_Inbox/urls/index.jsonl`
  - 可选 `tagger.py`（约 111 行）做规则标签，无 LLM
- **检索**：`search_kb.py`（约 145 行）
  - 读 `index.jsonl`，按 `--q` 做**关键词/正则**匹配 title、url、content.md
  - 支持 `--tags`、`--source`、`--since` 过滤
  - **无向量、无语义**，纯 grep 级
- **依赖**：Python 3、`requests`；环境变量 `KB_ROOT`（默认 `/home/ubuntu/.openclaw/kb`）
- **复杂度**：**低～中**。逻辑清晰，无 embedding/外部 RAG 服务，适合直接复用到 ZeroClaw。

### 2.2 odinbot33/oee-knowledge-base（SQLite + 向量）

- **存储**：SQLite 表 `sources`（url、title、raw_content、content_hash 等）、`chunks`（content、embedding BLOB）
- **入库**：`ingest.py` 调 `kb.py`，分块（CHUNK_SIZE 800、OVERLAP 200），调 **OpenAI text-embedding-3-small** 得到 1536 维向量写入 DB
- **检索**：`query.py` → `kb.retrieve()` 做向量相似度，`kb.ask()` 用检索结果 + LLM 生成答案
- **依赖**：Python 3、OpenAI API key（或可替换为其他 embed 接口）、SQLite
- **复杂度**：**中～高**。分块、embedding、相似度计算、可选 LLM 回答；若要在 ZeroClaw 里跑，需要解决 API key 与 Python 环境。

### 2.3 7010g/librag-knowledge-recall（外挂 LibRAG）

- **无自建存储**：只调外部 HTTP 接口 `POST /api/v1/librag/knowbase/recall`，传 question、kb_id 等。
- **依赖**：LibRAG 服务已部署、config 里 base_url + api_key + kb_id
- **复杂度**：**低**（本 skill 侧）。但依赖一整套 LibRAG 环境，ZeroClaw 对接 = 能发 HTTP 即可（如 shell curl 或内置 http 工具）。

---

## 3. 在 ZeroClaw 里对接的几种方式

### 3.1 当前文档方案（无额外 skill）

- **方式**：SOUL 规则 + 内置 `web_fetch` + `workspace/kb/` 下 markdown 文件 + **memory 索引**（标题/URL/路径/日期）
- **检索**：memory_search 找「可能相关的路径」→ 再 file_read 读 content
- **优点**：零额外依赖、不跑脚本  
- **缺点**：无真正语义检索，效果依赖记忆检索质量

### 3.2 对接 knowledge-base-collector 式（脚本 + 文件 + grep）

- **做法**：把 `reed1898/knowledge-base-collector` 的 `scripts/ingest_url.py`、`search_kb.py`、`tagger.py` 放到 ZeroClaw workspace 下某目录（如 `~/.zeroclaw/workspace/skills/knowledge-base-collector/scripts/`），设置 `KB_ROOT=~/.zeroclaw/workspace/kb`。
- **规则**：在 SOUL/AGENTS 中约定——
  - 用户说「加入知识库：<URL>」→ 执行  
    `python3 <skill_dir>/scripts/ingest_url.py "<URL>"`（可选 `--tags`、`--note`）
  - 用户说「知识库里查 …」→ 执行  
    `python3 <skill_dir>/scripts/search_kb.py --q "…" --limit 10`
- **前提**：ZeroClaw 允许 shell、本机有 Python3 和 `requests`；不在 allowed_commands 里的话需把 `python3` 加入。
- **复杂度**：**低**。不碰向量和 API，只多维护几个脚本和一条 SOUL 规则；检索仍是关键词级，但比「仅 memory + 单文件」更稳（有统一 index.jsonl 和 content.md）。

### 3.3 对接 oee-knowledge-base 式（自建 RAG）

- **做法**：把 odinbot33 的 `kb.py`、`ingest.py`、`query.py` 放到 workspace 某目录，配置 `KB_EMBED_MODEL` 和 OpenAI API key（或改代码接本地 embed 如 Ollama），在 SOUL 中约定「入库时跑 ingest」「提问时跑 query」。
- **前提**：允许 shell、Python3、可访问 OpenAI（或替代）embed 接口；需保管 API key（环境变量或 ZeroClaw 支持的配置）。
- **复杂度**：**中高**。实现语义检索，但依赖外部 embed 或本地模型，调试与运维成本更高。

### 3.4 对接 LibRAG 式（外挂 RAG 服务）

- **做法**：已有 LibRAG 服务时，在 SOUL 中约定「知识库检索时调 LibRAG recall 接口」；通过 shell 调 `scripts/recall.py` 或直接用 ZeroClaw 的 http 工具（若有）发 POST。
- **前提**：LibRAG 已部署、网络可达、config 中有 base_url/api_key/kb_id。
- **复杂度**：**低**（skill 侧）；整体复杂度取决于你维护 LibRAG 的成本。

### 3.5 等 ZeroClaw 支持 MCP 后

- Issue [#2856](https://github.com/zeroclaw-labs/zeroclaw/issues/2856) 提议 ZeroClaw 支持 MCP Server 配置。若落地，且存在「knowledge-base 类」的 MCP 服务（暴露 ingest + search 工具），则可把知识库能力完全交给 MCP，ZeroClaw 只做调用。
- 当前 ZeroClaw 尚未官方支持 MCP，因此无法直接「安装 ClawHub 的 MCP 版 knowledge-base」；只能通过脚本或内置工具对接。

---

## 4. 实现复杂度与对接方式小结

| 方案 | 实现复杂度 | ZeroClaw 侧要做的事 | 检索质量 |
|------|------------|----------------------|----------|
| 当前文档（规则 + web_fetch + memory） | 低 | 只写 SOUL 规则 | 差（靠记忆 + 文件） |
| 对接 knowledge-base-collector 脚本 | 低 | 拷贝 3 个 Python 脚本、设 KB_ROOT、SOUL 里约定调用 | 中（关键词/grep） |
| 对接 oee-knowledge-base（SQLite+embed） | 中高 | 拷贝脚本、配 embed API、管 key、SOUL 约定 | 高（语义） |
| 对接 LibRAG | 低（skill 侧） | SOUL 约定调 recall；需自建/维护 LibRAG | 高（语义，取决于 LibRAG） |
| 未来 MCP knowledge-base | 取决于 MCP 服务 | 配置 MCP、在 SOUL 中说明何时用该 skill | 取决于服务 |

**建议**：若希望「尽量少依赖、先跑通」，优先用 **3.2（knowledge-base-collector 式）**：从 openclaw/skills 拉取 `reed1898/knowledge-base-collector` 的 scripts，放到 ZeroClaw workspace，用 SOUL 约定「入库/检索时调这两个脚本」即可；检索仍为关键词级，但比纯 memory 索引可靠。若后续要语义检索，再考虑 3.3（自建 embed）或 3.4（LibRAG）或 3.5（MCP）。

---

## 5. 参考仓库与文件

- 仓库：https://github.com/openclaw/skills  
- 建议直接看的路径：
  - `skills/reed1898/knowledge-base-collector/SKILL.md`
  - `skills/reed1898/knowledge-base-collector/scripts/ingest_url.py`
  - `skills/reed1898/knowledge-base-collector/scripts/search_kb.py`
  - `skills/odinbot33/oee-knowledge-base/kb.py`（embedding + SQLite 逻辑）
