# Tier1-1：Second Brain（第二大脑）

发消息即记忆，检索时用 memory 回答。零摩擦捕获、对话内检索；OpenClaw 可额外让 agent 建 Next.js 仪表盘。

---

## 目标

- 用户对 bot 说「记住…」「保存这个链接…」「提醒我…」→ 持久化到 memory。
- 用户问「我之前存过关于 X 的吗？」→ 用 memory_search 查并回答。
- （OpenClaw）可选：建一个可搜索的 Next.js 仪表盘。

---

## 前置条件

- ZeroClaw：Discord 或 CLI 已通；workspace 具备 memory 工具（memory_search、memory_read，及写入记忆的能力）。
- OpenClaw：Telegram/Discord 已接好。

---

## ZeroClaw 实现

### 1. 在 SOUL.md 或 AGENTS.md 中追加行为约定

将以下块追加到 workspace 的 SOUL.md（或 AGENTS.md 的规则区）：

```markdown
## Second Brain（记忆捕获与检索）

- 当用户明确说「记住」「保存」「提醒我」「记一下」「存一下」或发来链接/想法要求留存时：将内容写入长期记忆，并简短确认「已记住」。
- 当用户问「我有没有记过…」「之前保存的…」「关于 X 我记了什么」时：先使用 memory_search 检索相关记忆，再基于结果回答；若无结果则如实说没有。
- 不主动把「要记住」和「要查知识库(URL 库)」混在一起：仅在用户明确要求「记住」或「查记忆」时走记忆；在专门的知识库 topic/频道发 URL 或问题时走知识库流程（见 02-knowledge-base）。
```

### 2. 使用方式（用户侧）

- 捕获：直接对 bot 发消息，例如：
  - 「记住：约翰推荐了第五街那家餐厅」
  - 「保存这个链接：https://example.com/article」
  - 「提醒我读《数据密集型应用系统设计》」
- 检索：直接问，例如：
  - 「我有没有记过关于缓存方案的内容？」
  - 「之前保存的餐厅推荐是什么？」

---

## OpenClaw 实现

1. 确保已接 Telegram 或 Discord。
2. 发消息即记忆：同上，用自然语言「记住…」「保存…」；OpenClaw 内置记忆会持久化。
3. 可选 — 可搜索仪表盘：对 OpenClaw 说：

```text
I want to build a second brain system where I can review all our notes,
conversations, and memories. Please build that out with Next.js.

Include:
- A searchable list of all memories and conversations
- Global search (Cmd+K) across everything
- Ability to filter by date and type
- Clean, minimal UI
```

Agent 会生成并部署 Next.js 应用，你通过其提供的 URL 访问。

---

## 如何验证 Second Brain 能力

按顺序做，两项都通过即表示能力正常。

| 步骤 | 操作 | 预期 |
|------|------|------|
| 1. 写入 | 对 bot 发：**「记住：测试 123」**（或「保存：约翰推荐了第五街餐厅」） | bot 回复含「已记住」或等价确认 |
| 2. 检索 | 再发：**「我记过测试吗？」**（或「之前保存的餐厅推荐是什么？」） | bot 能提到「123」或「第五街餐厅」等刚存的内容；若无结果应如实说「没有」 |

- **ZeroClaw**：在已配置好 SOUL/AGENTS 规则且具备 memory 工具的 workspace 下，用 `zeroclaw agent` 或 Discord 发上述两句。
- **OpenClaw**：在已接好的 Telegram/Discord 里对同一 bot 发上述两句。
- 若步骤 1 无确认或步骤 2 答不出刚存内容：检查 SOUL/AGENTS 是否包含 Second Brain 规则块、workspace 是否启用 memory 工具（memory_search、写入记忆）。

---

## 易错点

- **与知识库混淆**：若同时做了 Knowledge Base，约定「在 KB 专用 topic/频道里发 URL 或问问题」走 KB；在其它地方说「记住」走 memory。避免同一句既写 memory 又查 RAG。
- **ZeroClaw 无仪表盘**：检索仅能通过对话内「问—答」完成；需要可视化列表时可考虑后续接 Semantic Memory Search（memsearch）或改用 OpenClaw 建 Next.js。
