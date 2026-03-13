# LLM 记忆与知识库

LLM 记忆通常通过 RAG、向量检索或 memory_search 实现。知识库放在 workspace/kb 下，可用 FTS5 做全文检索。

## 常见方案

- memory_search：基于 agent 记忆找路径再 file_read
- FTS5：建索引后 BM25 排序、snippet 片段
- PageIndex：树搜索 + LLM 推理，无向量
