# GitHub PageIndex 项目调研

**仓库**：[VectifyAI/PageIndex](https://github.com/VectifyAI/PageIndex)（约 21K+ stars）

---

## 1. 是什么

PageIndex 是一个**不用向量的 RAG 检索框架**：不依赖向量库、不依赖 embedding、不做传统 chunk，而是用**文档的层级结构（树形目录）** + **LLM 推理**在树上做检索，模拟人「翻目录找章节」的方式。

---

## 2. 和常见方案的区别

| 维度 | 向量 RAG | FTS5 全文 | PageIndex |
|------|----------|-----------|-----------|
| **匹配方式** | 向量相似度 | 词/短语匹配 | **结构 + LLM 推理**：给 LLM 看整棵目录树和 query，让它选出相关 node |
| **是否需要向量库** | 需要 | 不需要 | **不需要** |
| **文档组织** | 按 chunk 切、再 embed | 按词建倒排 | **按文档原有结构建树**（标题/章节层级） |
| **检索过程** | 查向量最近邻 | 查倒排 + BM25 | **树搜索**：LLM 或 MCTS 在树上选节点，再取对应内容 |

核心观点（项目方）：**“相似度 ≠ 相关性”**；用结构 + 推理比纯向量匹配更贴近「按文档结构找答案」的场景。

---

## 3. 工作流程（两阶段）

1. **建索引**：把文档解析成**层级树**（类似智能目录），每个节点对应文档里的一节/一段，带 node_id、标题、层级等。
2. **检索**：给定 query，用 **LLM**（或 LLM + 基于价值的 MCTS）在树上做推理，输出「可能包含答案的 node_id 列表」，再取这些节点的正文作为检索结果。

树搜索的典型 prompt 形态（来自官方文档）：

- 输入：query + 文档的树结构（PageIndex_Tree）。
- 要求 LLM 输出 JSON：`thinking`（推理过程）+ `node_list`（相关节点 id）。
- 可选：在 prompt 里注入「专家偏好/用户偏好」（例如：问 EBITDA 时优先看 10-K 的 Item 7、Item 8），无需微调 embedding。

---

## 4. 特点小结

- **无向量**：不建 embedding、不用向量库，部署简单。
- **结构优先**：适合**长文档、多层级**（财报、法律、技术规格等），利用标题/章节结构。
- **可解释**：检索路径是「选了哪几个节点」，可追溯到具体章节/页码。
- **可掺入先验**：通过改树搜索 prompt 加入领域知识或用户偏好，不必动模型。
- **Benchmark**：在 FinanceBench 上报 98.7% 准确率，优于其对比的向量 RAG。

---

## 5. 实现与生态

- **主仓库**：Python，[VectifyAI/PageIndex](https://github.com/VectifyAI/PageIndex)。
- **文档/产品**：  
  - 文档：[docs.pageindex.ai](https://docs.pageindex.ai/)  
  - 产品/API：chat.pageindex.ai、API、MCP 集成。
- **社区实现**：  
  - [pageindex-go](https://github.com/matiasinsaurralde/pageindex-go)（Go，侧重 PDF）  
  - [page-index-java](https://github.com/vishalmysore/page-index-java)（Java）。

---

## 6. 和 FTS5 / 语义搜索的定位对比

| 需求 | 更适合的方案 |
|------|--------------|
| 按**词/短语**快速查、要 BM25 排序 | FTS5 |
| 按**意思**查、同义换说法 | 向量/语义检索 |
| **长文档、强结构**（多级标题/章节）、要「像人翻目录」 | PageIndex |
| 不想维护向量库、又要比纯关键词聪明一点 | PageIndex（用 LLM 做树上的“路由”） |

PageIndex 的检索**每次都要调 LLM**（树搜索），因此延迟和成本高于 FTS5；和向量 RAG 比，优势主要在「结构感知」和「无向量依赖」，适合文档本身层级清晰的场景。

---

## 7. 参考链接

- [VectifyAI/PageIndex](https://github.com/VectifyAI/PageIndex)
- [PageIndex 文档](https://docs.pageindex.ai/)
- [LLM Tree Search 教程](https://docs.pageindex.ai/tutorials/tree-search/llm)
- [Vectify 产品文档](https://docs.vectify.ai/)
