# 知识库检索工具：设计与 ZeroClaw 对接

本文档描述「知识库检索」工具的职责、接口设计、实现方式，以及如何与 ZeroClaw 对接。

---

## 1. 工具定位与职责

| 项 | 说明 |
|----|------|
| **工具名** | `kb_search`（或 `pageindex_search`，若仅做 PageIndex 一种实现） |
| **职责** | 根据用户/agent 的**自然语言 query**，在 `workspace/kb/` 下的文档中找出**相关上下文**，返回片段供主 agent 回答。 |
| **不负责** | 入库（仍由现有规则 + web_fetch + 写文件）；建树/索引的触发可由独立脚本或 cron 完成，工具只做「查询」 |

---

## 2. 接口设计（工具契约）

### 2.1 输入

| 参数名 | 类型 | 必填 | 说明 |
|--------|------|------|------|
| `query` | string | 是 | 用户或 agent 的检索问句，如「知识库里关于 LLM 记忆的有什么」 |
| `max_results` | integer | 否 | 最多返回几段上下文，默认 5 |
| `kb_path` | string | 否 | 知识库根目录，默认 `workspace/kb`（相对 workspace 或绝对路径） |

### 2.2 输出

- **成功**：返回一段**结构化文本**（便于塞回 agent 上下文），例如：
  - 每段包含：`source`（文件路径或 doc_id）、`snippet`（正文片段）、可选 `score`/`node_id`
  - 格式建议：Markdown 或固定分隔的纯文本，便于 LLM 直接引用
- **失败**：返回错误信息（如「索引未就绪」「query 为空」），agent 可据此回退到 memory_search + file_read

### 2.3 行为约定

- **只读**：不修改 kb 内容，不写 memory；可读 workspace 内 kb 与索引文件。
- **超时**：建议单次调用上限 30–60s（若内部调 LLM 树搜索，需留足时间）。
- **幂等**：相同 query 多次调用，结果可不同（如 LLM 非确定性），但不应有副作用。

---

## 3. 实现方式（三选一）

### 3.1 方式 A：自定义 Rust Tool（内置工具）

- **做法**：在 ZeroClaw 仓库内实现 `Tool` trait，在 factory/registry 中注册为 `kb_search`；实现内完成「读索引 → 执行检索（FTS5 或 PageIndex 树搜索）→ 拼结果」。
- **检索实现**：  
  - 若用 **FTS5**：在 Rust 内链接 SQLite，扫 `kb/*.md` 建 FTS5 表（或读已有 db），执行 `SELECT snippet(...)` 返回片段。  
  - 若用 **PageIndex**：在 Rust 内调 Python 子进程（如 `pageindex query ...`）或调用 PageIndex 官方 API；或使用社区 Go 实现 [pageindex-go](https://github.com/matiasinsaurralde/pageindex-go) 若接口满足需求。
- **与 ZeroClaw 对接**：  
  - 工具自动出现在 registry，在 `config.toml` 的 `allowed_tools` 中加入 `kb_search` 即可被 agent 使用。  
  - 路径限制：仅允许读 `workspace` 下配置的 kb 路径，遵守 `autonomy.workspace_only` 等策略。
- **优点**：与 memory_search、file_read 等一致，可做权限与审计；参数/结果结构化。  
- **缺点**：需改 ZeroClaw 源码并随其发布；若用 PageIndex 需在进程内起子进程或调 API。

### 3.2 方式 B：Shell 调用脚本（无改 ZeroClaw 核心）

- **做法**：不新增 Tool，在 workspace 提供脚本，例如 `workspace/scripts/kb_search.sh`（或 `query_pageindex_kb.py`）；脚本入参为 query（及可选 max_results、kb_path），stdout 输出检索结果文本。
- **与 ZeroClaw 对接**：  
  - Agent 通过**已有 shell 工具**调用该脚本，例如：`shell("scripts/kb_search.sh '用户问句'")`。  
  - 在 SOUL/AGENTS 中约定：当用户问知识库相关问题时，先调用该脚本，再基于脚本输出回答。  
  - 需在 `autonomy.allowed_commands` 中允许执行该脚本（或通过 `python3` 调用 .py）。
- **优点**：无需改 ZeroClaw 代码；脚本可用 Python + PageIndex 或 FTS5 任意实现，迭代快。  
- **缺点**：依赖 LLM 正确拼命令；参数与结果非结构化；受 shell 安全策略限制。

### 3.3 方式 C：MCP Server 暴露 kb_search

- **做法**：单独起一个 MCP Server，提供名为 `kb_search` 的工具，参数同上；Server 内部实现 FTS5 或 PageIndex 检索逻辑。
- **与 ZeroClaw 对接**：  
  - 在 ZeroClaw 中配置该 MCP Server（若已支持 MCP）；agent 的 registry 中会出现 MCP 暴露的工具，在 `allowed_tools` 中加入即可。  
  - 执行在 MCP Server 进程，ZeroClaw 只发「调用 + 参数」并收结果。
- **优点**：不改 ZeroClaw 核心；检索逻辑与运行环境隔离，易扩展。  
- **缺点**：需维护 MCP Server 与索引/建树流程；当前 ZeroClaw 若尚未官方支持 MCP，需等或自研对接。

---

## 4. 与 ZeroClaw 的对接要点（汇总）

| 对接项 | 方式 A（Rust Tool） | 方式 B（Shell 脚本） | 方式 C（MCP） |
|--------|---------------------|----------------------|---------------|
| **工具可见性** | 在 registry 注册，config 中 `allowed_tools` 加入 `kb_search` | 无新工具；SOUL 约定调用 shell + 脚本 | 配置 MCP 后，MCP 工具出现在 registry，`allowed_tools` 加入 |
| **配置** | 可选在 config 中增加 `[kb_search]`：kb_path、timeout、backend(fts5/pageindex) | 无；脚本路径与参数靠 SOUL/脚本约定 | MCP Server 的 URL/配置 |
| **权限与安全** | 受 SecurityPolicy、workspace 限制、超时统一管理 | 受 shell 的 allowed_commands、workspace 限制 | ZeroClaw 侧可控制是否允许调用；执行细节在 Server |
| **SOUL 规则** | 约定「查知识库时使用 kb_search(query=…)」 | 约定「查知识库时执行 scripts/kb_search.sh …」 | 同方式 A |

---

## 5. 实现顺序建议

1. **先落地检索逻辑**：用脚本（Python + FTS5 或 PageIndex）实现「query → 返回片段」，在本地验证效果。  
2. **用方式 B 接 ZeroClaw**：把脚本放到 workspace，SOUL 约定调用方式，`allowed_tools` 保留 shell，验证端到端。  
3. **若需一等公民体验**：再考虑方式 A（Rust Tool）或方式 C（MCP），把「kb_search」变成与 memory_search 同级的工具名。

---

## 6. 相关文档

- [runs-and-controls-tools.md](runs-and-controls-tools.md) — ZeroClaw 工具来源、调用与控制  
- [personal-kb-with-pageindex.md](personal-kb-with-pageindex.md) — 用 PageIndex 做 KB 检索的流程与注意点  
- [tier1/02-knowledge-base.md](../tier1/02-knowledge-base.md) — 知识库场景与存储约定  
- [fast-file-search-options.md](fast-file-search-options.md) — FTS5/ripgrep 等可选方案
