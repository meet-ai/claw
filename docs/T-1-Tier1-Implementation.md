# T-1 Tier1 实现任务

按 [Tier1 设计](design/tier1-openclaw-usecases.md) 落地五个场景。交付物为文档与可复制配置，不包含 ZeroClaw/OpenClaw 本体代码。

---

## 任务列表

| # | 任务 | 交付物 | 状态 |
|---|------|--------|------|
| 1 | 设计文档 | `docs/design/tier1-openclaw-usecases.md` | 已完成 |
| 2 | Second Brain 指南与配置 | `docs/tier1/01-second-brain.md` + SOUL/AGENTS 片段 | 已完成 |
| 3 | Knowledge Base 指南与配置 | `docs/tier1/02-knowledge-base.md` + 路由与存储约定 | 已完成 |
| 4 | Custom Morning Brief 指南与配置 | `docs/tier1/03-morning-brief.md` + cron 与 prompt 示例 | 已完成 |
| 5 | Meeting Notes 指南与配置 | `docs/tier1/04-meeting-notes.md` + 摘要格式与任务创建示例 | 已完成 |
| 6 | Multi-Channel Assistant 指南与配置 | `docs/tier1/05-multi-channel-assistant.md` + 意图路由表与 SOUL 片段 | 已完成 |
| 7 | Tier1 总览与入口 | `docs/tier1/README.md` 串联五篇并指向设计/任务文档 | 已完成 |

---

## 实现要点（供照写）

- 每篇指南包含：目标、前置条件、ZeroClaw 步骤、OpenClaw 差异（若有）、可直接复制的提示词与配置块、易错点。
- SOUL/AGENTS 片段以「可追加到现有 workspace」的形式给出，不假定替换整个 SOUL.md。
- cron 示例使用 `zeroclaw cron add --tz Asia/Shanghai` 与 `cron-to-discord.sh`（与 [cron-and-discord.md](getting-started/cron-and-discord.md) 一致）。
