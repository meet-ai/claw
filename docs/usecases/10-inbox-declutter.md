# 10：Inbox De-clutter（收件箱减负）

每日定时（如 20:00）读取过去 24 小时的 newsletter 类邮件，生成摘要与「延伸阅读」链接，并可根据用户反馈更新记忆以优化后续摘要偏好。

---

## 目标

- 定时扫指定邮箱（或标签）下近期 newsletter，提取要点与链接。
- 将摘要发给用户（Discord/Telegram 或 Webhook）；可选「问我摘得是否满意」并据此更新记忆。
- 减少自己逐封打开 newsletter 的时间。

---

## 前置条件

- **OpenClaw**：Gmail OAuth skill（如 [gmail-oauth](https://clawhub.ai/kai-jar/gmail-oauth)）；cron 或 schedule；可选单独建一个邮箱专收 newsletter。
- **ZeroClaw**：需能读邮件（Gmail API 或 IMAP）；cron；发结果到 Discord 的 Webhook 或脚本。

---

## ZeroClaw 实现

### 1. 邮件读取

若 ZeroClaw 无内置 Gmail skill，需通过脚本或外部服务拉取邮件（如 Python + Gmail API，或 IMAP），将过去 24 小时的邮件正文（或链接）写入临时文件或 stdin，再交给 agent 做摘要。

### 2. Cron + 摘要 prompt

例如每天 20:00：

```bash
# 伪代码：拉取邮件 → 喂给 agent 做摘要 → 发 Discord
zeroclaw cron add --tz Asia/Shanghai "0 20 * * *" \
  'MAIL=$(python3 ~/.zeroclaw/scripts/fetch_newsletters.py 2>/dev/null); \
   OUT=$(zeroclaw agent -m "以下为过去 24 小时 newsletter 内容，请生成摘要与重要链接列表，并询问我本次摘要是否满意以便优化：\n\n$MAIL" 2>&1); \
   ~/.zeroclaw/scripts/cron-to-discord.sh "WEBHOOK_URL" "$OUT"'
```

### 3. 反馈与记忆

在 SOUL 中约定：若用户回复「摘要满意/不满意」或具体偏好，写入 memory，下次做 newsletter 摘要时读取该记忆并调整风格。

---

## OpenClaw 实现

1. 安装 Gmail OAuth skill 并完成授权。
2. 可选：新建一个 Gmail 专门收 newsletter，主邮箱取消订阅后改订到该邮箱。
3. 对 OpenClaw 说（写入 AGENTS 或一次性指令）：

```text
每天 20:00 读取过去 24 小时的 newsletter 邮件，给出要点摘要与延伸阅读链接；然后问我摘得是否满意，并根据反馈更新记忆，以便以后摘得更好。
```

---

## 易错点

- **权限与配额**：Gmail API 需 OAuth 与足够配额；脚本拉取时注意限速与错误处理。
- **Cron 环境**：确保 fetch 脚本和 zeroclaw 在 cron 的 PATH 中，且 Webhook URL 等不写死在公开脚本里。
