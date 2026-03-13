# 快速文件搜索方案调研

面向「知识库用 Markdown 管理，想查得快一点」的几种做法，按是否需要建索引、是否支持语义检索简单对比。

---

## 1. 不建索引、每次扫文件（适合临时查、文件不多）

| 工具 | 搜什么 | 特点 | 典型用法 |
|------|--------|------|----------|
| **ripgrep (rg)** | 文件**内容**，正则 | Rust，比 grep 快很多，自动忽略 .gitignore、二进制；可限定类型如 `-t md` | `rg "关键词" ~/.zeroclaw/workspace/kb/` |
| **grep** | 文件内容 | 系统自带，大目录下慢 | `grep -r "关键词" kb/` |
| **fd** | **文件名/路径** | 比 find 快，语法简单 | `fd "pattern" kb/` |
| **fzf** | 交互式模糊选 | 常和 rg/fd 管道用，做「先搜再选」 | `rg ... \| fzf` |

**结论**：不建索引时，**ripgrep** 是内容搜索里最快的；文件量上来（几百上千）每次全盘扫还是会慢，且只有关键词匹配、无排序权重。

---

## 2. 建全文索引、单文件/零服务（推荐做 KB 检索）

| 方案 | 形态 | 特点 | 适用 |
|------|------|------|------|
| **SQLite FTS5** | 一个 .db 文件 | 内建倒排索引，支持 BM25 排序、短语/布尔查询、snippet；建一次库，之后查询很快（文档里有人 438KB 正文 <6ms） | 把各 .md 的路径+正文（或标题+正文）INSERT 进 FTS5 虚表，用 SQL 查 |

- **建库**：扫一遍所有 .md，把 `(path, title, content)` 插进 FTS5 表。  
- **查**：`SELECT ... FROM fts_table WHERE fts_table MATCH '...' ORDER BY rank`。  
- **维护**：新增/改 .md 后对 FTS5 做 INSERT/UPDATE/DELETE 即可，无需单独服务。

**结论**：Markdown 知识库想「快速、可排名、可摘 snippet」的全文检索，**SQLite FTS5** 是最轻、最容易对接的方案，单文件、无额外进程。

---

## 3. 语义/向量检索（按“意思”查）

| 方案 | 形态 | 特点 | 适用 |
|------|------|------|------|
| **memsearch** | Python 库 + Milvus（或兼容后端） | 对 .md 做向量索引，支持本地 embedding（sentence-transformers/Ollama），混合 BM25+向量+RRF；markdown 为源，向量可重建 | 「和这句话意思最接近的笔记」 |
| **自建向量服务** | 任意（Ollama+chroma 等） | 自己写入库+查询 API | 已有向量栈时复用 |

**结论**：要的是「按意思查」而不是「按词查」，用 **memsearch** 或自建向量服务；复杂度比 FTS5 高，适合检索质量优先的场景。

---

## 4. 和「用 Markdown 管知识库」的搭配建议

| 需求 | 建议 |
|------|------|
| 文件不多、偶尔关键词查 | 直接用 **ripgrep**，agent 或脚本里 `rg "q" kb/` |
| 文件较多、要快+排序+snippet | 用 **SQLite FTS5**：写一个小脚本「扫 kb/*.md → 更新 FTS5 表」，查询时 `sqlite3 kb.fts5 "SELECT ..."` 或用脚本封装 |
| 要「按意思查」 | 用 **memsearch** 或自建向量；Markdown 仍当源，向量当派生索引 |

**实现成本**：FTS5 只需 SQLite（普遍已有）+ 一次性的「遍历 .md 建表」脚本；ripgrep 零成本；memsearch 需 Python 和 Milvus（或兼容后端）及 embedding。

---

## 5. 参考

- [ripgrep](https://ripgrep.dev/)
- [SQLite FTS5](https://www.sqlite.org/fts5.html)、[FTS5 实践示例](https://blog.sqlite.ai/real-time-full-text-site-search-with-sqlite-fts5-extension)
- [memsearch](https://github.com/zilliztech/memsearch)（Markdown + 向量/混合检索）
