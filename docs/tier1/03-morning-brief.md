# Tier1-3：Custom Morning Brief（每日早安简报）

每天固定时间（如 8:00）发送一条结构化简报：新闻、今日任务、内容灵感、AI 可代劳建议。

---

## 目标

- 每日定时（cron）触发 agent 生成简报。
- 简报内容：新闻（可限定兴趣）、今日待办、可创作内容思路、agent 可自主完成的任务建议。
- 将简报发到 Discord（或 Telegram）。

---

## 前置条件

- ZeroClaw：`zeroclaw daemon` 在跑；已配置 Discord；已有 [cron-and-discord](https://github.com/meetai/claw/blob/main/docs/getting-started/cron-and-discord.md) 中的 `cron-to-discord.sh`（或等价 Webhook 脚本）。
- OpenClaw：有 schedule/channel 能力，可直接在 channel 投递。
- 任务来源：若有 Todoist/Asana，需对应 API 或 skill；否则 agent 从 memory 或「昨日对话」中归纳任务。

---

## ZeroClaw 实现

### 1. 简报 prompt（写入 memory 或固定脚本）

以下 prompt 供 cron 调用时作为单次用户消息传入；可根据兴趣与任务来源修改。

```text
You are sending the daily morning brief. Generate a single message containing these sections (use clear headings):

1. **News** — 2–3 overnight headlines or stories relevant to: AI, startups, tech (or adjust to my interests stored in your memory).
2. **Today’s tasks** — List tasks I should do today. If you have access to my task list (Todoist/Asana/memory), use it; otherwise list what you inferred from recent conversations.
3. **Content ideas** — 1–2 concrete ideas I could work on today (e.g. script outline or thread topic), not just titles.
4. **What I can do for you** — 2–3 specific tasks you (the AI) can complete autonomously today to help me; be concrete.

Keep the whole brief under 800 words. Output in the same language I usually use (e.g. Chinese or English).
```

### 2. 添加 cron 并用 Webhook 发到 Discord

时区与时间按需改；Webhook URL 勿提交到公开仓库。

```bash
# 每天 8:00（上海时区）生成简报并发到 Discord
zeroclaw cron add --tz Asia/Shanghai "0 8 * * *" \
  'OUT=$(zeroclaw agent -m "You are sending the daily morning brief. Generate a single message containing: 1) News — 2-3 overnight headlines relevant to AI, startups, tech. 2) Today tasks — from memory or recent context. 3) Content ideas — 1-2 concrete outlines. 4) What I can do for you — 2-3 specific autonomous tasks. Under 800 words, same language as user." 2>&1); ~/.zeroclaw/scripts/cron-to-discord.sh "YOUR_DISCORD_WEBHOOK_URL" "$OUT"'
```

若 prompt 较长，可把 prompt 放到文件，cron 命令改为读文件，例如：

```bash
zeroclaw cron add --tz Asia/Shanghai "0 8 * * *" \
  'OUT=$(zeroclaw agent -m "$(cat ~/.zeroclaw/scripts/morning-brief-prompt.txt)" 2>&1); ~/.zeroclaw/scripts/cron-to-discord.sh "YOUR_DISCORD_WEBHOOK_URL" "$OUT"'
```

### 3. 可选：从 memory 读用户兴趣

在 SOUL 或 AGENTS 中约定：当生成 morning brief 时，先查 memory 中「用户兴趣/关注领域」再生成，这样无需在 cron 命令里写死兴趣。

---

## OpenClaw 实现

1. 连接 Telegram/Discord 与任务工具（若有）。
2. 对 OpenClaw 说：

```text
I want to set up a regular morning brief. Every morning at 8:00 AM,
send me a report through Telegram.

I want this report to include:
1. News stories relevant to my interests (AI, startups, tech)
2. Ideas for content I can create today
3. Tasks I need to complete today (pull from my to-do list)
4. Recommendations for tasks you can complete for me today

For the content ideas, write full draft scripts/outlines — not just titles.
```

3. 后续用自然语言微调，例如：「Add weather to my morning brief」「Only AI news.」

---

## 易错点

- **cron 环境**：cron 执行时工作目录与交互终端不同，`zeroclaw` 需在 PATH 中，Webhook 脚本用绝对路径；若用 `cat` 读 prompt 文件，文件路径也要绝对。
- **单轮无上下文**：`zeroclaw agent -m "…"` 只有 system + 本条消息，没有昨日对话；用户偏好与任务来源尽量写在 prompt 或 memory 中。
- **Discord 长度**：单条消息有长度上限，`cron-to-discord.sh` 已做截断时无需再改；若自己写脚本，注意 2000 字符限制。
