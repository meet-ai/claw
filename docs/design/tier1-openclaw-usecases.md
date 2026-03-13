# Tier1 使用场景设计与实现要点

Tier1 五个场景：Second Brain → Knowledge Base (RAG) → Custom Morning Brief → Meeting Notes & Action Items → Multi-Channel Personal Assistant。按此顺序落地可复用基础能力。

---

## 0. 实现方式：主 agent + 规则，不是每场景一个子 agent

**Tier1 是主 agent 的多种行为，不是为每个场景各起一个子 agent。**

- 实现方式：在 **SOUL.md / AGENTS.md** 里写「意图 → 动作」规则（记忆、知识库、会议纪要、统一入口等），**主 agent** 根据用户消息做对应动作（写 memory、查 KB、出摘要、路由到待办/日历等）。
- 子 agent（如 Dev、QA、Product）是给**写代码、测试、产品**等专门角色用的，在 `config.toml` 的 `[agents.xxx]` 里配置；Tier1 不需要也不建议为每个场景新建一个子 agent，否则配置和 token 都会膨胀，且多数场景只是「主 agent 调 memory / 读文件 / 调 API」即可。

---

## 1. 目标与适用范围

- **目标**：在 ZeroClaw（或 OpenClaw）上可落地的配置与提示词，实现「记忆入口 + 知识库 + 每日简报 + 会议闭环 + 统一入口」。
- **平台差异**：
  - **ZeroClaw**：具备 memory、cron、Discord、web_fetch/web_search；无 Telegram、无 ClawHub skill、无 agent 自建 Next.js。RAG 需自建或降级为「抓取+文件+关键词」。
  - **OpenClaw**：有 Telegram/Discord、knowledge-base skill、可让 agent 建 Next.js；按原 usecase 文档配置即可，本设计中的提示词可直接复用。

---

## 2. 依赖关系与顺序

```
[Second Brain]  ← 发消息即记忆，检索用 memory_search
      ↓
[Knowledge Base] ← URL 入库、语义检索（OpenClaw 用 skill；ZeroClaw 可降级）
      ↓
[Morning Brief] ← 每日 cron + 新闻/任务/建议（依赖 memory 中的任务或外部 Todoist）
      ↓
[Meeting Notes] ← 转录→摘要→行动项→任务创建（可与 Brief、Multi-Channel 共用 Discord）
      ↓
[Multi-Channel] ← 一个入口按意图路由到日历/邮件/任务（依赖前面能力）
```

建议实施顺序：1 → 2 → 3 → 4 → 5；2 若用 OpenClaw 则与 1 并行。

---

## 3. 各场景输入/输出与易错点

| 场景 | 输入 | 输出 | ZeroClaw 注意 | OpenClaw 注意 |
|------|------|------|----------------|----------------|
| **Second Brain** | 任意聊天消息（“记住…”/链接/想法） | 持久化记忆 + 按需检索回答 | 用 memory 工具存、memory_search 查；无 Next.js 则用「对话内检索」 | 记忆系统内置；可让 agent 建 Next.js 仪表盘 |
| **Knowledge Base** | URL（Telegram topic/频道内） | 入库确认 + 语义检索结果 | 无 RAG skill：用 web_fetch 抓正文存文件，检索用 grep/简单匹配 | 用 ClawHub knowledge-base skill |
| **Morning Brief** | cron 触发（如 8:00） | 一段结构化简报发 Discord | cron 命令里调 `zeroclaw agent -m "…"` + Webhook 发 Discord；环境变量/工作目录与交互终端可能不同 | 内置 schedule + channel 投递 |
| **Meeting Notes** | 转录文本或文件路径 | 摘要 + 行动项表 + 可选创建任务 | 任务创建需 shell+curl 调 Jira/Todoist API 或先输出表格由人工创建 | 有 skill 则直接创建任务 |
| **Multi-Channel** | 同一入口的多种意图（加待办/排程/查知识库…） | 执行对应动作或返回文案 | 单通道（Discord）用自然语言区分意图；无 gog 则日历/邮件输出草稿 | Telegram 多 topic 路由 + gog/Slack/Todoist |

---

## 4. 易错点汇总

- **Second Brain**：把「要记住」和「要查知识库」混在同一指令里，导致既写 memory 又查 RAG，逻辑冲突。应约定：明确说「记住」→ 只写 memory；在 KB topic 发 URL/问题 → 只走 KB。
- **Knowledge Base**：ZeroClaw 下若自建「URL→文件」，不做过期与去重，文件会膨胀；建议按 URL 或 title 做简单去重，并约定存储路径（如 `workspace/kb/`）。
- **Morning Brief**：cron 执行时 `zeroclaw agent -m` 的上下文只有 system + 当条消息，没有昨日对话；简报内容需在 prompt 里写全（兴趣、任务来源、格式），或从 memory 读取「用户偏好」。
- **Meeting Notes**：转录若带时间轴（VTT/SRT），保留时间轴有助于归属发言；任务创建前需确认 Jira/Linear/Todoist 的 project id、section id 等，否则 API 报错。
- **Multi-Channel**：若 Todoist/日历无 API，只能「输出待办/事件文案」让用户复制；在 SOUL/AGENTS 里写清「无 API 时只输出草稿」。

---

## 5. 交付物列表（见任务文档）

- 设计文档：本文档。
- 任务文档：`docs/T-1-Tier1-Implementation.md`。
- 实现：`docs/tier1/` 下每场景一指南 + 可复制的 SOUL/AGENTS/HEARTBEAT 片段与 cron 示例。
- **Tier1 规则合并版**：`docs/tier1/tier1-rules-consolidated.md`。建议将 Tier1 行为约定以**单块**形式放入 SOUL（或 TIER1.md），后续只改这一块，避免 SOUL 因反复追加而越写越长。
