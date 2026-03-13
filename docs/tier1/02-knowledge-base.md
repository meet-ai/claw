# Tier1-2：Knowledge Base (RAG)

URL 自动入库，语义检索；为后续内容管线、会议 prep 等提供「已存内容」来源。

---

## 目标

- 用户在指定 topic/频道发 URL → 抓取正文并入库，回复确认与 chunk 信息。
- 用户在同一 topic/频道提问 → 语义检索并返回带来源的摘要。
- 其它工作流（如会议 prep、视频选题）可主动查询 KB。

---

## 前置条件

- **OpenClaw**：安装 ClawHub 的 [knowledge-base](https://clawhub.ai) skill；`web_fetch` 内置；建一个 Telegram topic 或 Slack channel 专做「knowledge-base」。
- **ZeroClaw**：无现成 RAG skill；可用 `web_fetch` + 文件存储做降级（仅关键词/路径检索，无向量）。

---

## OpenClaw 实现（推荐）

1. 安装 knowledge-base skill（如 `clawhub install knowledge-base` 或按 ClawHub 说明）。
2. 建 Telegram topic 或 Slack channel，命名为「knowledge-base」。
3. 对 OpenClaw 配置以下行为（写入 AGENTS.md 或通过对话设定）：

```text
When I drop a URL in the "knowledge-base" topic:
1. Fetch the content (article, tweet, YouTube transcript, PDF)
2. Ingest it into the knowledge base with metadata (title, URL, date, type)
3. Reply with confirmation: what was ingested and chunk count

When I ask a question in this topic:
1. Search the knowledge base semantically
2. Return top results with sources and relevant excerpts
3. If no good matches, tell me

Also: when other workflows need research (e.g., video ideas, meeting prep), automatically query the knowledge base for relevant saved content.
```

4. 测试：在 knowledge-base topic 发几条 URL，再问「What do I have about LLM memory?」。

---

## ZeroClaw 降级实现（无 RAG skill）

用「URL → web_fetch → 存文件 + 记忆索引」实现简易版，检索为关键词/路径级别，非语义。

### 1. 约定存储与路由

- 存储目录：`workspace/kb/`（或 `~/.zeroclaw/workspace/kb/`），每篇一个文件，如 `YYYY-MM-DD-<slug>.md`。
- 触发方式：在 Discord 某频道或固定关键词（如「存链接」）后跟 URL，或用户说「把这条链接加入知识库：<URL>」。

### 2. SOUL/AGENTS 追加

```markdown
## Knowledge Base（URL 入库与检索）

- 当用户在指定频道或明确说「加入知识库」「存链接到知识库」并给出 URL 时：
  1. 使用 web_fetch 抓取该 URL 正文（若失败则回复失败原因）。
  2. 将标题、URL、日期、正文写入 workspace/kb/ 下的一个 markdown 文件，文件名含日期与简短 slug。
  3. 在记忆中记一条索引：标题、URL、文件路径、日期，便于后续检索。
  4. 回复确认：已入库，文件名与标题。
- 当用户在同一上下文问「知识库里关于 X 有什么」「查一下知识库里的 Y」时：
  1. 先查记忆中的 KB 索引，定位可能相关的文件路径。
  2. 读取对应文件内容，提取与问题相关的片段并回复，注明来源 URL 与文件。
- 若其它工作流（如会议 prep）需要「从知识库找相关内容」，在完成该工作流时主动执行上述检索并纳入上下文。
```

### 3. 去重建议

- 入库前根据 URL 或标题在 `workspace/kb/` 或记忆索引中检查是否已存在，若已存在则回复「该链接已存在」并可选更新文件。

---

## 易错点

- **与 Second Brain 区分**：KB 只处理「URL 入库 + 按问题查已存内容」；「记住一句话/想法」走 Second Brain 的 memory，避免混用。
- **ZeroClaw 无向量**：检索效果依赖文件名与记忆索引中的关键词，复杂语义问句可能漏检；有需要可后续接 OpenClaw + knowledge-base 或自建 memsearch。
- **进一步**：若要在 ZeroClaw 里接「脚本式」或「RAG 式」知识库，可参考 [Knowledge-Base Skill 源码分析与对接](../design/knowledge-base-skill-analysis.md)。
