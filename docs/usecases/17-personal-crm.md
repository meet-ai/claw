# 17：Personal CRM（个人 CRM）

从邮件与日历自动抽取联系人与互动记录，存库可查；支持自然语言问「我认识谁」「和 X 上次聊了什么」「谁需要跟进」，并支持每日会议前对参会人做 briefing（上次联系、讨论要点、待办）。

---

## 目标

- 每日定时扫邮件与日历，更新联系人表与互动记录（会议、邮件往来）。
- 用户问「关于 X 我知道什么」「谁需要跟进」「上次和 Y 联系是什么时候」→ 查库并回答。
- 每日早晨（如 7 点）根据当日日历，对「外部参会人」查 CRM + 邮件历史，生成会议 briefing 并发送。

---

## 前置条件

- **OpenClaw**：gog（Gmail + Calendar）或等价；SQLite/Postgres 或 CRM skill；Telegram topic 用于查询与接收 briefing。
- **ZeroClaw**：需能读邮件与日历（脚本调 Gmail API/IMAP 与日历 API）；能写 SQLite/Postgres；cron；发 Discord/Telegram。

---

## ZeroClaw 实现

### 1. 建表

```sql
CREATE TABLE contacts (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT,
  email TEXT,
  first_seen TEXT,
  last_contact TEXT,
  interaction_count INTEGER,
  notes TEXT
);
-- 可选：interactions 表存单次会议/邮件
```

### 2. Cron 与规则

- 每天 6 点：跑脚本或 agent 拉取过去 24h 邮件与日历，解析出联系人与互动，更新 contacts（及可选 interactions）。
- 每天 7 点：查当日会议的外部参会人，对每人查 CRM + 邮件摘要，生成 briefing 文本，发到 Discord/Telegram。

### 3. SOUL/AGENTS 约定

```markdown
## Personal CRM

当用户在 CRM 相关 channel 或明确说「查联系人」时：
- 根据问题查 contacts（及 interactions）：谁需要跟进、和 X 上次联系、关于 X 已知信息等，整理后回复。

数据来源：由每日 6 点 cron 从邮件与日历更新；agent 只读库与生成 briefing，不直接拉邮件（可由独立脚本拉取并写库）。
```

---

## OpenClaw 实现

见原 usecase [personal-crm](awesome-openclaw-usecases/usecases/personal-crm.md)：gog、建表、Telegram topic、每日 6 点/7 点 prompt。

---

## 易错点

- **去重**：同一人多个邮箱需合并策略（如按 name 或归一化 email）。
- **隐私**：联系人与邮件内容仅限本地或可信存储，不要写入公开或第三方服务。
