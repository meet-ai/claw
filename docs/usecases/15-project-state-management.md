# 15：Project State Management（项目状态管理）

用事件驱动的方式记录项目进展（进度、阻塞、决策、转向），存库可查；替代「手动拖 Kanban」，支持自然语言问「项目 X 到哪了」「为什么当时做了 Y 决策」，并可做每日站会摘要与 Git 关联。

---

## 目标

- 用户说「刚做完 X」「被 Y 卡住了」「我们决定 Z」→ 记成事件并更新项目状态。
- 用户问「项目 A 的进度」「为什么当时 pivot 了」→ 从事件与上下文中回答。
- 每日定时生成站会摘要（昨日完成、今日计划、阻塞项）；可选把近期 commit 关联到项目。

---

## 前置条件

- **存储**：Postgres 或 SQLite，表含 projects、events（含 event_type、description、context）、blockers。
- **ZeroClaw**：能写 DB（脚本或 agent 用 sqlite3/psql）；Discord 或 Telegram 发摘要；cron；可选 gh CLI 扫 commit。
- **OpenClaw**：同上；原 usecase 用 Discord #project-state。

---

## ZeroClaw 实现

### 1. 建表（SQLite 示例）

```sql
CREATE TABLE projects (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT UNIQUE,
  status TEXT,
  current_phase TEXT,
  last_update TEXT
);
CREATE TABLE events (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  project_id INTEGER REFERENCES projects(id),
  event_type TEXT,
  description TEXT,
  context TEXT,
  timestamp TEXT
);
CREATE TABLE blockers (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  project_id INTEGER REFERENCES projects(id),
  blocker_text TEXT,
  status TEXT DEFAULT 'open',
  created_at TEXT,
  resolved_at TEXT
);
```

### 2. SOUL/AGENTS 约定

```markdown
## 项目状态管理（事件驱动）

当用户说「做完了 X」「被 Y 卡住」「我们决定 Z」「开始做 W」时：
- 识别项目（若未指定则用当前默认项目），将对应事件写入 events 表（event_type：progress/blocker/decision/pivot），并更新 projects 的 status/current_phase。
- 若为 blocker，同时在 blockers 表插入一条 open 记录。

当用户问「项目 X 进度」「为什么当时做了 Y」时：
- 查询 projects + events（及可选 blockers），按时间与类型组织后回答。

每日 9 点（cron）：扫描过去 24h 的 events 与 blockers，生成站会摘要（昨日完成、今日计划、阻塞），发到 Discord/Telegram。若有 gh CLI，可扫近期 commit 并关联到项目。
```

### 3. 查询与摘要

Agent 需能执行 SQL（通过脚本或内置工具）读写上述表；摘要可由 agent 根据查询结果生成后经 Webhook 发出。

---

## OpenClaw 实现

见原 usecase [project-state-management](awesome-openclaw-usecases/usecases/project-state-management.md)：建表、配置 Discord #project-state、在 AGENTS 中加入上述事件与查询逻辑、配置每日站会 cron。

---

## 易错点

- **项目名解析**：用户说「做完了登录」时需能映射到具体 project_id；可在 memory 或配置中维护「当前项目」或「项目别名」。
- **事件去重**：同一件事不要重复插多条；可约定「同一 project + 同一 description 短时内只记一次」或由 agent 判断。
