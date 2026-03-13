# 对话建档：Tier1、知识库与检索方案

本档对一次围绕 Tier1 落地、知识库实现与文件检索的对话做归档，便于后续查阅。结论与细节已写入各设计/指南文档，此处只做索引与要点摘要。

---

## 一、Tier1 使用场景

- **Tier 含义**：按价值分的档次；Tier1 = 第一档要做的 5 个场景（Second Brain、Knowledge Base、Morning Brief、Meeting Notes、Multi-Channel）。
- **整体思路**：选一批高价值场景 → 定依赖顺序（记忆/KB 为基础）→ 在 ZeroClaw 用规则 + cron 等落地。
- **实现方式**：主 agent + SOUL/AGENTS 里的规则，**不是**每场景一个子 agent。
- **规则**：写在 SOUL/AGENTS 里的「在什么情况下做什么」的约定（自然语言 + 列表/表格），不是代码。
- **除规则外还要做的**：环境（ZeroClaw + Discord + daemon）；Morning Brief 需 Webhook + cron 脚本 + 一条 cron；可选 Todoist 等 API。
- **避免 SOUL 越写越长**：Tier1 规则用**单块合并版**，只维护一块，不反复追加。见 [tier1-rules-consolidated.md](../tier1/tier1-rules-consolidated.md)、[quick-start.md](../tier1/quick-start.md)。

**已存在文档**：  
[tier1-openclaw-usecases.md](tier1-openclaw-usecases.md) | [tier1/README.md](../tier1/README.md) | [tier1/quick-start.md](../tier1/quick-start.md) | [T-1-Tier1-Implementation.md](../T-1-Tier1-Implementation.md)

---

## 二、知识库（Knowledge Base）

- **ClawHub 的 knowledge-base**：不是「一个已实现好的独立知识库软件」，也不是「装好就有一个服务」；而是**一类能力**，由不同 skill 实现（脚本 / 调接口 / MCP）。  
- **ZeroClaw**：不能直接装 ClawHub 那个 knowledge-base skill（运行时不兼容）；用「规则 + web_fetch + workspace/kb/ 文件 + memory 索引」的降级方案。
- **记录方式（ZeroClaw 降级）**：正文在 `workspace/kb/*.md`，索引在 agent 的 memory（标题、URL、路径、日期）；检索时 memory_search 找路径再 file_read 读内容。
- **自写服务做存储**：可以；实现一个 HTTP 服务提供「入库 + 检索」接口，ZeroClaw 用规则 + http/curl 调用即可。
- **纯 Markdown 管知识库的问题**：检索靠 grep/记忆，又慢又糙；要自己去重和索引；元数据无统一规范；更新/并发要自己管。适合量小、要求不高的场景。

**已存在文档**：  
[tier1/02-knowledge-base.md](../tier1/02-knowledge-base.md) | [knowledge-base-skill-analysis.md](knowledge-base-skill-analysis.md)

---

## 三、知识库类 Skill 源码与对接

- **openclaw/skills** 里多款「知识库」实现：  
  - **knowledge-base-collector**（reed1898）：文件 + index.jsonl + grep 检索，无向量，复杂度低。  
  - **oee-knowledge-base**（odinbot33）：SQLite + embedding，语义检索，复杂度中高。  
  - **LibRAG recall**：外挂服务，只调 HTTP。
- **ZeroClaw 对接**：当前文档方案（规则+文件+memory）；或拷贝 collector 脚本 + SOUL 约定调用；或自建 RAG/接 LibRAG；等 MCP 支持后可接 MCP 版 KB。

**已存在文档**：  
[knowledge-base-skill-analysis.md](knowledge-base-skill-analysis.md)

---

## 四、快速文件搜索方案

- **不建索引**：ripgrep（内容）、fd（文件名）；适合临时查、文件不多。  
- **建全文索引**：**SQLite FTS5**，单文件、BM25 排序、snippet；适合 Markdown 知识库做「快速+排序」检索。  
- **语义检索**：memsearch 或自建向量；按意思查。  
- **1 和 2 结合**：FTS5 当主检索，ripgrep 当兜底（索引未更新、要正则/行号时）。  
- **「精确找」**：整句/短语 FTS5 用引号即可；要正则或原始子串/行号时用 ripgrep。

**已存在文档**：  
[fast-file-search-options.md](fast-file-search-options.md)

---

## 五、FTS5、语义相似度、Page index 区别

- **FTS5**：词/短语匹配 + 倒排索引 + BM25 排序；字面匹配。  
- **语义相似度搜索**：向量距离；按意思匹配，同义换说法可命中。  
- **Page index**：关键词 → 文档/页码的简单映射，只答「哪些页有」，无排序、无相似度。  
- 三者在「匹配依据」「是否排序」「实现形态」上的对比见上文对话与 [fast-file-search-options.md](fast-file-search-options.md)。

---

## 六、GitHub PageIndex 项目（VectifyAI/PageIndex）

- **定位**：无向量的 RAG；用文档层级树 + LLM 推理做树搜索，不做 embedding/向量库。  
- **流程**：先建树（类似目录），再给 LLM 树+query，让它返回相关 node_id，再取内容。  
- **使用复杂度**：用**云/API** 简单（client + submit + chat）；**自建**建树一条命令即可，完整 RAG 要自己接树搜索与 LLM，中等复杂度。  
- **与 FTS5/语义**：适合长文档、强结构；检索每次要调 LLM，延迟与成本高于 FTS5。

**已存在文档**：  
[github-pageindex-research.md](github-pageindex-research.md)

---

## 七、文档索引汇总

| 主题 | 文档路径 |
|------|----------|
| Tier1 设计 | [design/tier1-openclaw-usecases.md](tier1-openclaw-usecases.md) |
| Tier1 规则合并版 | [tier1/tier1-rules-consolidated.md](../tier1/tier1-rules-consolidated.md) |
| Tier1 快速上手 | [tier1/quick-start.md](../tier1/quick-start.md) |
| 知识库指南 | [tier1/02-knowledge-base.md](../tier1/02-knowledge-base.md) |
| 知识库 Skill 源码与对接 | [design/knowledge-base-skill-analysis.md](knowledge-base-skill-analysis.md) |
| 快速文件搜索方案 | [design/fast-file-search-options.md](fast-file-search-options.md) |
| PageIndex 项目调研 | [design/github-pageindex-research.md](github-pageindex-research.md) |
| 本建档 | [design/conversation-archive-kb-and-search.md](conversation-archive-kb-and-search.md) |

---

*建档时间：基于 2025-03 前后对话整理。*
