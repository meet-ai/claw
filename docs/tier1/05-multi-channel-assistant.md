# Tier1-5：Multi-Channel Personal Assistant（统一入口多意图路由）

一个入口（Discord 或 Telegram）根据用户意图路由到不同能力：待办、日历、邮件、知识库、简报等。

---

## 目标

- 用户在同一 channel/话题下说「加个待办」「排个会议」「查知识库里的 X」「今天有什么」→ agent 根据意图执行对应动作或返回草稿。
- 外部工具（Todoist、日历、Gmail、Drive）有 API 则调用；无则用 memory + 输出文案供用户复制。

---

## 前置条件

- **OpenClaw**：Telegram 多 topic 或 Slack；gog（Google）、Todoist、Asana 等 skill/API。
- **ZeroClaw**：当前主要为 Discord 单通道；无 gog，可做「意图识别 + memory/文件 + 输出草稿」。

---

## 意图路由表（可写入 AGENTS.md）

以下表格可放入 workspace 的 AGENTS.md，供 agent 路由用。

| 用户意图 / 关键词 | 动作 | 依赖 |
|------------------|------|------|
| 加待办 / 记一下要做 / add to todo | 创建 Todoist 任务，或无 API 时写入 memory 并回复「已记：…」 | Todoist API 或 memory |
| 排程 / 约会议 / schedule / 日历 | 创建日历事件，或无 API 时输出事件文案（时间、标题、参与人） | 日历 API 或 无 |
| 发邮件 / email … about … | 起草邮件（gog 或 无则输出正文） | Gmail/gog 或 无 |
| 存链接 / 加入知识库 | 走 Knowledge Base 流程（见 02-knowledge-base） | KB skill 或 web_fetch+文件 |
| 查知识库 / 我之前存过… | 检索知识库并返回结果 | KB |
| 记住 / 提醒我 | 走 Second Brain 记忆（见 01-second-brain） | memory |
| 今天有什么 / 待会有什么 / 简报 | 查日历 + 今日任务（若有），或触发 Morning Brief 逻辑 | 日历/任务/memory |
| 会议纪要 / 转录… | 走 Meeting Notes 流程（见 04-meeting-notes） | 无 |

---

## ZeroClaw 实现

### 1. SOUL/AGENTS 中追加路由规则

```markdown
## Multi-Channel Assistant（意图路由）

你是我在 Discord 上的统一助手。根据用户消息意图执行对应动作：

- 「加待办」「记一下要做」「add to todo」→ 若有 Todoist 配置则创建任务，否则写入 memory 并回复「已记：<内容>」。
- 「排程」「约会议」「schedule」→ 若有日历 API 则创建事件，否则输出一条日历事件草稿（时间、标题、参与人）让我复制到日历。
- 「发邮件」「email … about …」→ 若有邮箱接口则起草并可选发送，否则只输出邮件正文草稿。
- 「存链接」「加入知识库」+ URL → 按 Knowledge Base 流程入库（见 02-knowledge-base）。
- 「查知识库」「我之前存过…」→ 检索知识库（或 memory 中的 KB 索引）并回复。
- 「记住」「提醒我」→ 仅写入 memory（Second Brain），不查知识库。
- 「今天有什么」「待会有什么」「给我简报」→ 综合日历与任务（或 memory）给出一段今日安排与待办。
- 用户粘贴会议转录或说「会议纪要」→ 按 Meeting Notes 流程出摘要与行动项（见 04-meeting-notes）。

若无法完成（如缺 API），明确说明并给出可替代的草稿或步骤。
```

### 2. 可选：定时提醒

与 Morning Brief 类似，用 cron 发固定提醒到 Discord，例如：

```bash
# 周一 18:00 提醒明天收垃圾
zeroclaw cron add --tz Asia/Shanghai "0 18 * * 1" \
  '~/.zeroclaw/scripts/cron-to-discord.sh "WEBHOOK_URL" "🗑️ 明天收垃圾"'
```

---

## OpenClaw 实现

1. 建 Telegram topics（或 Slack channel）：如 `config`、`updates`、`video-ideas`、`personal-crm`、`earnings`、`knowledge-base`。
2. 连接 gog、Slack、Todoist、Asana（按需）。
3. 对 OpenClaw 说：

```text
You are my multi-channel assistant. Route requests based on context:

Telegram topics:
- "config" → system settings, debugging
- "updates" → daily summaries, reminders, calendar
- "video-ideas" → content pipeline and research
- "personal-crm" → contact queries and meeting prep
- "earnings" → financial tracking
- "knowledge-base" → save and search content

When I ask you to:
- "Add [task] to my todo" → use Todoist
- "Create a card for [topic]" → use Asana Video Pipeline project
- "Schedule [event]" → use gog calendar
- "Email [person] about [topic]" → draft email via gog gmail
- "Upload [file] to Drive" → use gog drive

Set up automated reminders:
- Monday 6 PM: "🗑️ Trash day tomorrow"
- Friday 3 PM: "✍️ Time to write the weekly company update"
```

---

## 易错点

- **无 API 时**：在路由规则里写清「无 Todoist/日历/邮箱时只输出草稿」，避免 agent 假装已创建任务。
- **Second Brain vs KB**：「记住」只写 memory；「存链接」或「在 knowledge-base topic 发 URL」只走 KB，避免混用。
- **ZeroClaw 单通道**：无 Telegram topic，只能靠自然语言区分意图，提示用户尽量说清（如「加个待办：……」）。
