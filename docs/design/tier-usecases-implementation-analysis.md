# 各 Tier 使用场景实现分析

基于 `docs/tier1/`、`docs/usecases/` 与 `openclaw-usecases-todolist.md`，归纳各 Tier 的实现形态、依赖与易错点。

---

## Tier 含义与实现形态总览

| Tier | 场景数 | 文档位置 | 是否有「合并规则」 | 实现形态概览 |
|------|--------|----------|--------------------|--------------|
| Tier1 | 1–5 | docs/tier1/ | ✅ tier1-rules-consolidated.md | 主 agent + 单块 SOUL/AGENTS 规则；不建子 agent |
| Tier2 | 6–11 | docs/usecases/06–11 | ❌ | 多需 sessions_spawn、STATE.yaml、外部 API、cron |
| Tier3 | 12–18 | docs/usecases/12–18 | ❌ | MCP/脚本、研究/决策、记忆检索、状态/CRM/家庭 |
| Tier4 | 19–23 | docs/usecases/19–23 | ❌ | 信息流管线：YouTube/新闻/Reddit/Podcast + cron |
| Tier5 | 24–36 | docs/usecases/24–36 | ❌ | 垂直场景：迷你应用、游戏、仪表盘、习惯/健康/电话/客服等 |

Tier1 独有：设计文档（tier1-openclaw-usecases.md）、合并规则单块、quick-start、明确「主 agent 多种行为不拆子 agent」。Tier2–5 仅单篇同构文档，无 Tier 级合并规则。

---

## 各 Tier 实现特点

### Tier1（1–5）

- **实现方式**：主 agent 的多种行为；意图→动作写进 SOUL/AGENTS 一块，不按场景建子 agent。
- **依赖**：memory、cron、Discord；OpenClaw 另有 Telegram、knowledge-base、可建 Next.js。
- **关键点**：Second Brain 与 Knowledge Base 明确分离（「记住」走 memory，KB topic 发 URL 走 KB）；Morning Brief 的 cron 里 prompt 要写全（无昨日对话）；Meeting Notes 输出结构统一；Multi-Channel 做意图路由表。
- **易错**：记记忆与查知识库混在同一指令；cron 下 agent 无历史上下文；任务创建前未确认 Jira/Todoist project/section id。

### Tier2（6–11）

- **实现方式**：多为「主 session 协调 + 子 agent/外部系统」；规则在 AGENTS 里，但依赖能力多。
- **典型依赖**：sessions_spawn / sessions_send、STATE.yaml、Todoist/Gmail/n8n API、cron、Discord/Telegram。
- **场景与形态**：
  - 06 自治 PM：STATE.yaml 去中心化协调，主 session 只 spawn/send 与汇总，不替子 agent 写 STATE。
  - 07 多 Agent 团队：多角色共享记忆 + 单通道控制。
  - 08 内容工厂：研究→写作→缩略图流水线，Discord 分 channel。
  - 09 Todoist：长任务状态/计划同步 Todoist。
  - 10 收件箱减负：Gmail OAuth + cron 摘要 + 反馈写 memory。
  - 11 n8n：外部 API 走 n8n webhook，凭证与可观测在 n8n。
- **易错**：主 session 改 STATE.yaml 导致冲突；blocked_by/next_actions 未更新；ZeroClaw 无 sessions_spawn 时只能单 agent+STATE 或脚本模拟；cron 环境 PATH/Webhook 未配置。

### Tier3（12–18）

- **实现方式**：MCP/脚本 + 规则；研究、决策、检索、状态管理、家庭/CRM 等。
- **典型依赖**：idea-reality-mcp、web_search、memsearch/向量库、postgres、gog、日历/邮件、Discord。
- **场景与形态**：
  - 12 建前想法验证：idea_check → reality_signal → 按分数决定是否继续；ZeroClaw 无 MCP 需脚本封装。
  - 13 市场研究与产品工厂：Reddit/X 痛点 → 选机会 → MVP。
  - 14 语义记忆检索：记忆向量检索。
  - 15 项目状态管理：事件驱动状态 + Git 关联。
  - 16 自愈家庭服务器：健康检查 + 自愈 + 日历/邮件/知识库。
  - 17 个人 CRM：邮件/日历扫联系人 + 会议前 briefing。
  - 18 家庭日历与家务：多日历 + 短信识别预约 + 库存/采购。
- **易错**：误把「小修/单行改」当新项目触发 idea_check；ZeroClaw 下 MCP 逻辑需脚本+解析输出并写死规则触发条件。

### Tier4（19–23）

- **实现方式**：定时拉源（YouTube/RSS/Reddit/搜索）+ 摘要/去重 + 投递；多为 cron + skill/API。
- **典型依赖**：youtube-full、tech-news-digest、reddit-readonly、web_search、knowledge-base、Asana、cron、Telegram/Discord。
- **场景与形态**：
  - 19 每日 YouTube 摘要：频道/关键词 → 新视频 → transcript 摘要 → 定时发。
  - 20 多源科技新闻：RSS+Twitter+GitHub+搜索去重打分投递。
  - 21 每日 Reddit：subreddit 热门 + 偏好学习。
  - 22 YouTube 内容管线：热点扫 + 90 天目录去重 + Slack 链接触发 + Asana 卡片。
  - 23 播客管线：选题→大纲→show notes+描述+社媒包。
- **易错**：YouTube/API 配额与限速；ZeroClaw 无现成 skill 需自写脚本，agent 只读结果做摘要；去重未持久化导致重复推荐。

### Tier5（24–36）

- **实现方式**：高度垂直，依赖组合各异；多需 sessions、cron、专用 skill/API、甚至桌面/电话。
- **典型依赖**：sessions_spawn、Next.js/Kanban、AUTONOMOUS.md/tasks-log、postgres、Telegram/SMS、SuperCall/Twilio、ClawdTalk、各渠道 API、Bird、AionUi。
- **形态归纳**：
  - **目标/任务驱动**：24 过夜迷你应用（每日任务+MVP）、25 游戏管线、28 习惯打卡、29 健康症状、30 财报追踪。
  - **沟通/触达**：31 活动确认（外呼）、32 电话通知、33 电话助理、34 多渠道客服。
  - **数据/内容**：26 动态仪表盘、27 Polymarket、35 X 账号分析。
  - **桌面**：36 AionUi Cowork。
- **易错**：子 agent 同时写 AUTONOMOUS 与 tasks-log 产生竞态（必须约定只追加 log）；AUTONOMOUS 过大导致 token 膨胀；电话/外呼依赖外部服务与凭证。

---

## 为什么 Tier2–5 没有「合并规则块」

- Tier1 五个场景都是**主 agent 在同一入口的多种意图**，用一张意图表和统一记忆/KB/纪要/简报约定即可，故能做成**单块可替换**的 tier1-rules-consolidated.md。
- Tier2–5 各场景**入口与触发方式不同**（cron、Slack 链接触发、MCP 调用、sessions_spawn、电话…），且依赖的技能/API 各异，无法用「一块规则」覆盖；实现以**单篇文档 + 该场景所需规则/脚本/cron** 为主，不合并成 Tier 级规则块。

---

## 依赖与易错点速查

| 依赖/能力 | 主要出现在 | 易错点 |
|-----------|------------|--------|
| sessions_spawn / sessions_send | Tier2(06,07)、Tier5(24,25 等) | 主 session 写 STATE/共享文件；子 agent 写 AUTONOMOUS 竞态 |
| STATE.yaml / AUTONOMOUS.md | Tier2(06)、Tier5(24,25) | 多处写同一文件；blocked_by/next_actions 未更新 |
| cron + agent -m | Tier1(03)、Tier2(10)、Tier4(19–23)、Tier5(28,30 等) | 无历史上下文；PATH/环境变量/Webhook 在 cron 下不对 |
| MCP（如 idea-reality） | Tier3(12) | ZeroClaw 无 MCP 需脚本封装并约定触发条件 |
| Gmail/邮件 API | Tier2(10)、Tier3(17) | OAuth、配额、脚本拉取时的限速与错误处理 |
| 去重/历史持久化 | Tier4(20,22)、Tier3(13) | 未持久化导致重复选题/推荐 |
| 外部 API（Todoist/Jira/Asana/n8n） | Tier1(04)、Tier2(09,11)、Tier4(22) | project/section id 未配置即调用报错；n8n 凭证隔离 |

---

## 文档与索引

- Tier1 设计：`docs/design/tier1-openclaw-usecases.md`
- Tier1 合并规则：`docs/tier1/tier1-rules-consolidated.md`
- Tier1 快速上手：`docs/tier1/quick-start.md`
- Tier2–5 单篇：`docs/usecases/README.md` 索引，文件 06–36 与 todolist「文件」列一致
- 场景价值与顺序：`docs/openclaw-usecases-todolist.md`
