# OpenClaw 使用场景 Todolist（按价值排序）

基于 `awesome-openclaw-usecases/usecases/` 分析，按**价值从高到低**排序，优先落地高价值、可复用、日常高频场景。

---

## 价值判断维度

- **ROI**：节省时间/金钱、减少重复劳动
- **频率**：每日 vs 偶尔
- **基础性**：是否为其他场景提供能力（记忆、知识库、入口）
- **门槛**：上手成本 vs 收益
- **不可替代性**：只有 agent 能较好完成的场景

---

## Tier 1 — 最高价值（先做）

| # | 场景 | 文件 | 价值要点 | 依赖 |
|---|------|------|----------|------|
| 1 | **Second Brain** | second-brain.md | 零摩擦捕获+可搜索；记忆即入口，是多数场景的基础 | Telegram/Discord + 内存 |
| 2 | **Personal Knowledge Base (RAG)** | knowledge-base-rag.md | URL 自动入库、语义检索；支撑研究/内容/会议 prep | knowledge-base skill + Telegram topic |
| 3 | **Custom Morning Brief** | custom-morning-brief.md | 每日定时简报：新闻+任务+建议；把“开机整理”交给 agent | 消息通道 + Todoist/日历 |
| 4 | **Meeting Notes & Action Items** | meeting-notes-action-items.md | 转录→摘要→任务创建→同步 Jira/Linear/Todoist；会议后 20+ 分钟自动化 | 转录源 + Jira/Linear + Slack |
| 5 | **Multi-Channel Personal Assistant** | multi-channel-assistant.md | 一个入口（Telegram topic）管日历/邮件/任务/Drive；减少 app 切换 | gog + Slack + Todoist + Asana |

---

## Tier 2 — 高价值（效率与协作）

| # | 场景 | 文件 | 价值要点 | 依赖 |
|---|------|------|----------|------|
| 6 | **Autonomous Project Management** | autonomous-project-management.md | STATE.yaml 去中心化协调、多 subagent 并行；复杂项目不依赖单一 orchestrator | sessions_spawn + 文件系统 |
| 7 | **Multi-Agent Team** | multi-agent-team.md | 策略/增长/营销/开发分工，共享记忆+单 Telegram 控制；单人“团队”24/7 | telegram + sessions + 共享目录 |
| 8 | **Content Factory** | content-factory.md | 研究→写作→缩略图流水线，Discord 分 channel；内容创作者日更/周更刚需 | Discord + x-research + 图像生成 |
| 9 | **Todoist Task Visibility** | todoist-task-manager.md | 长任务状态/计划/日志同步到 Todoist；与会议 action items 配合 | Todoist API + 自建脚本 |
| 10 | **Inbox De-clutter** | inbox-declutter.md | 每日 newsletter 摘要+链接；减负收件箱 | Gmail OAuth skill |
| 11 | **n8n Workflow Orchestration** | n8n-workflow-orchestration.md | 外部 API 走 n8n webhook；凭证隔离、可视化、可锁定，安全+可观测 | n8n + Docker 或自建 |

---

## Tier 3 — 中高价值（决策与专业场景）

| # | 场景 | 文件 | 价值要点 | 依赖 |
|---|------|------|----------|------|
| 12 | **Pre-Build Idea Validator** | pre-build-idea-validator.md | 新项目前扫 GitHub/HN/npm/PyPI/PH，reality_signal 避免重复造轮子 | idea-reality-mcp |
| 13 | **Market Research & Product Factory** | market-research-product-factory.md | Reddit/X 痛点挖掘 → 选机会 → 让 agent 做 MVP；从想法到产品闭环 | Last 30 Days skill |
| 14 | **Semantic Memory Search** | semantic-memory-search.md | 记忆文件向量检索，按“意思”找记忆；记忆多了之后刚需 | memsearch + 本地或 Milvus |
| 15 | **Project State Management** | project-state-management.md | 事件驱动状态+决策上下文+Git 关联；替代陈旧 Kanban，可追溯“为什么” | postgres + gh + Discord |
| 16 | **Self-Healing Home Server** | self-healing-home-server.md | 健康检查+自愈+日历/邮件/知识库；家庭服务器/自托管运维自动化 | SSH + kubectl + 1password + cron |
| 17 | **Personal CRM** | personal-crm.md | 邮件/日历扫联系人+互动；会议前 briefing“上次聊了什么” | gog + SQLite/CRM skill |
| 18 | **Family Calendar & Household** | family-calendar-household-assistant.md | 多日历聚合+短信识别预约+库存/采购；家庭协调刚需 | 日历 API + iMessage + Telegram |

---

## Tier 4 — 中价值（信息与内容流）

| # | 场景 | 文件 | 价值要点 | 依赖 |
|---|------|------|----------|------|
| 19 | **Daily YouTube Digest** | daily-youtube-digest.md | 指定频道/关键词新视频+摘要；替代失效的订阅提醒 | youtube-full skill |
| 20 | **Multi-Source Tech News Digest** | multi-source-tech-news-digest.md | RSS+Twitter+GitHub+搜索，去重打分，定时投递 | tech-news-digest + 可选 X/GitHub token |
| 21 | **Daily Reddit Digest** | daily-reddit-digest.md | 指定 subreddit 热门+偏好学习；只读 | reddit-readonly |
| 22 | **YouTube Content Pipeline** | youtube-content-pipeline.md | 选题+90 天目录+语义去重+Slack 链接→Asana 卡片；日更创作者 | x-research + knowledge-base + Asana |
| 23 | **Podcast Production Pipeline** | podcast-production-pipeline.md | 选题研究→大纲→录制后 show notes+描述+社媒包；播客制作 70% 自动化 | web search + 文件系统 + 消息 |

---

## Tier 5 — 特定场景（按需选用）

| # | 场景 | 文件 | 价值要点 | 依赖 |
|---|------|------|----------|------|
| 24 | **Overnight Mini-App Builder** | overnight-mini-app-builder.md | 目标驱动，每日自主任务+可选“每晚一个小 MVP” | sessions + Telegram + Next.js |
| 25 | **Autonomous Game Dev Pipeline** | autonomous-game-dev-pipeline.md | 队列驱动、Bugs First、自动注册+部署；教育游戏等批量生产 | Git + 设计规则文件 |
| 26 | **Dynamic Dashboard** | dynamic-dashboard.md | 多数据源 subagent 并行拉数→聚合→Discord/HTML；可加告警与历史 | postgres + github + bird + cron |
| 27 | **Polymarket Autopilot** | polymarket-autopilot.md | 纸面交易+策略回测+日报；预测市场实验 | web_fetch + postgres + Discord |
| 28 | **Habit Tracker & Accountability** | habit-tracker-accountability-coach.md | 每日打卡+ streak+ 周报+ 语气适配；行为改变 | Telegram/SMS + cron + 存储 |
| 29 | **Health Symptom Tracker** | health-symptom-tracker.md | 饮食/症状日志+提醒+周度模式分析；过敏/敏感排查 | Telegram topic + 文件 |
| 30 | **Earnings Tracker** | earnings-tracker.md | 周日预览+按财报日 one-shot 摘要；关注科技股财报 | web_search + cron + Telegram |
| 31 | **Event Guest Confirmation** | event-guest-confirmation.md | 按名单外呼确认到场+备注；活动/婚礼等 | SuperCall + Twilio |
| 32 | **Phone Call Notifications** | phone-call-notifications.md | 重要告警改为“agent 主动来电”；价格/邮件/日程等 | clawr.ing |
| 33 | **Phone-Based Personal Assistant** | phone-based-personal-assistant.md | 来电即入口：日历/Jira/搜索；免 app | ClawdTalk + 日历/Jira |
| 34 | **Multi-Channel Customer Service** | multi-channel-customer-service.md | WhatsApp/Instagram/邮件/评论统一收件箱+AI 回复+人工升级 | 各渠道 API + AGENTS 路由 |
| 35 | **X Account Analysis** | x-account-analysis.md | 账号内容质量分析（非仅指标）；改进发帖策略 | Bird skill + X 登录 |
| 36 | **AionUi Cowork Desktop** | aionui-cowork-desktop.md | 桌面 Cowork UI + 远程救援（openclaw doctor）+ 多 agent 统一入口 | AionUi + OpenClaw |

---

## 建议实施顺序（前 10）

1. **Second Brain** — 先有“记住一切”的入口
2. **Knowledge Base (RAG)** — 再能“查得到”
3. **Custom Morning Brief** — 每日一次高 ROI
4. **Meeting Notes & Action Items** — 会议闭环
5. **Multi-Channel Personal Assistant** — 统一入口
6. **Inbox De-clutter** — 低门槛减负
7. **Todoist Task Visibility** — 与 4 配合
8. **Autonomous Project Management** 或 **Multi-Agent Team** — 视是否多项目/多角色
9. **Pre-Build Idea Validator** — 有新想法时必跑
10. **n8n Workflow Orchestration** — 接外部 API 时统一走 n8n，安全可观测

---

## 依赖关系简图

```
Second Brain + Knowledge Base (RAG)
         ↓
Custom Morning Brief, Meeting Notes, Content Factory, YouTube Pipeline, Personal CRM…
         ↓
Multi-Channel Assistant（统一入口）
         ↓
Multi-Agent Team / Autonomous PM（多角色/多任务）
         ↓
n8n（外部 API 与凭证）
```

文件索引：所有场景源文件位于 `awesome-openclaw-usecases/usecases/*.md`，文件名与上表「文件」列一致。
