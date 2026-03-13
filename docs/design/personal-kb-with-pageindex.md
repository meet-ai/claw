# 用 PageIndex 实现 Personal Knowledge Base

## 结论

**能实现**。Personal Knowledge Base（URL 入库、按问句检索）可用 PageIndex 做检索层：不依赖向量库，用「文档树 + LLM 树搜索」代替 embedding 检索。

---

## 与现有方案的关系

| 方案 | 检索方式 | 在 ZeroClaw 的现状 |
|------|----------|--------------------|
| 降级方案 | memory 索引 + file_read | 已文档化：workspace/kb/*.md + SOUL 规则 |
| FTS5 | 全文 + BM25 | 见 fast-file-search-options.md，需自建索引脚本 |
| PageIndex | 树结构 + LLM 选节点 | 本文：在 kb 之上加一层「建树 + 树搜索」 |

---

## 流程（两阶段）

1. **入库**（与现有一致）  
   URL → web_fetch → 正文写入 `workspace/kb/YYYY-MM-DD-<slug>.md`，可选写 memory（标题、URL、路径）。

2. **建树（PageIndex 独有）**  
   - 对 **每个** `kb/*.md` 解析标题层级 → 得到一棵 PageIndex 树（node_id、标题、层级、对应正文区间）。  
   - 可「每篇一个树」存成 `kb/.pageindex/<slug>.json`，或「全 KB 一棵树」把各文档作为顶层节点再挂各自子树。  
   - 触发时机：入库后单文件建树，或定时/按需全量重建。

3. **检索**  
   - 用户问「知识库里关于 X 的……」→ 调用 PageIndex **树搜索**：把 query + 树（当前文档的树或多文档时的顶层+子树摘要）交给 LLM，得到 `node_list`。  
   - 根据 node_id 取对应段落/文件内容，拼成上下文给主 agent 回答。

---

## 实现形态

- **用官方/社区实现**：  
  - Python：[VectifyAI/PageIndex](https://github.com/VectifyAI/PageIndex)（建树 + 树搜索）。  
  - Go：[pageindex-go](https://github.com/matiasinsaurralde/pageindex-go)（侧重 PDF，可看是否支持 md）。  
- **与 ZeroClaw 对接**：  
  - 脚本/工具：`build_pageindex_kb.sh`（扫 `workspace/kb/*.md` → 输出树 JSON）；`query_pageindex_kb.py`（读树 + query → 调 LLM 树搜索 → 返回 node 内容）。  
  - SOUL 规则：在「知识库 topic/频道」或用户明确说「查知识库」时，先调 `query_pageindex_kb` 取片段，再基于结果回答。  
- **多文档时**：  
  - 方案 A：全 KB 一棵树，顶层 = 各文档，子节点 = 各文档内标题。一次树搜索可跨文档选节点。  
  - 方案 B：每文档一树，先按关键词/FTS5 筛出候选文档，再只对这些文档跑树搜索，减少单次 prompt 体积和 LLM 调用成本。

---

## 注意点

- **每次检索都调 LLM**（树搜索），延迟和成本高于 FTS5；适合「问句较复杂、希望按结构找章节」的场景。  
- **文档要有结构**：多级标题的 md 最合适；无标题的平铺长文可先按段落/固定长度切成「虚拟章节」再建树。  
- **建树与入库解耦**：入库仍用现有规则 + web_fetch + kb/*.md；PageIndex 作为可选增强，建树失败时回退到 memory_search + file_read 或 FTS5。

---

## 参考

- [github-pageindex-research.md](github-pageindex-research.md)  
- [conversation-archive-kb-and-search.md](conversation-archive-kb-and-search.md)  
- [tier1/02-knowledge-base.md](../tier1/02-knowledge-base.md)
