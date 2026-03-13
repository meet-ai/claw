# 文档索引

## 入门与配置

| 文档 | 说明 |
|------|------|
| [安装与 Discord 接入](getting-started/install-and-discord.md) | 安装、config 要点、子角色、Discord Bot 接入 |
| [定时任务并发送到 Discord](getting-started/cron-and-discord.md) | cron 添加、daemon 运行、用 Webhook 把结果发到 Discord |
| [使用说明](getting-started/usage.md) | Workspace / 主 agent / 子角色、配置位置、子角色列表 |
| [Skills 与 ZeroClaw/Cursor 共用](getting-started/skills-shared-zeroclaw-cursor.md) | 同一套 skills 同时给 ZeroClaw 和 Cursor 用 |
| [Skills 格式对比与合并](getting-started/skills-merge-compare.md) | Cursor 与 ZeroClaw skill 格式对比、兼容性与合并策略 |

## 使用指南

| 文档 | 说明 |
|------|------|
| [Agent 作为员工](guides/agent-as-employee.md) | 一个 agent = 一个员工，多工作区与绑定 |
| [控制 Cursor 写代码](guides/controls-cursor-agent.md) | ZeroClaw 编排、调用 Cursor CLI/ACP 做代码编写 |

## 设计与调研

| 文档 | 说明 |
|------|------|
| [工具运行与控制](design/runs-and-controls-tools.md) | 工具来源、调用方式、控制手段（调研） |
| [Agent 与代码编写](design/agent-code-writing.md) | Agent Loop、代码编写入口（调研） |
| [Programmer 角色设计](design/programmer-role-design.md) | Programmer 定义、两种落点、与 Cursor 规则配合 |
| [Tier1 使用场景设计](design/tier1-openclaw-usecases.md) | Second Brain / KB / Morning Brief / Meeting Notes / Multi-Channel 设计与依赖 |
| [Knowledge-Base Skill 源码分析与对接](design/knowledge-base-skill-analysis.md) | openclaw/skills 知识库类实现、复杂度、在 ZeroClaw 的对接方式 |
| [对话建档：Tier1、知识库与检索](design/conversation-archive-kb-and-search.md) | 本次对话要点归档与文档索引 |

## Tier1 使用场景（按价值落地）

| 文档 | 说明 |
|------|------|
| [Tier1 快速上手](tier1/quick-start.md) | **复制后具体如何使用**（一次性配置 + 日常用法） |
| [Tier1 总览](tier1/README.md) | 五场景索引与实施顺序 |
| [T-1 Tier1 实现任务](T-1-Tier1-Implementation.md) | 任务列表与交付物 |
| [OpenClaw 场景 Todolist](openclaw-usecases-todolist.md) | 全场景按价值排序的 todolist |

## 安全与审查

| 文档 | 说明 |
|------|------|
| [Skills 安全审查](security/skills-security-review.md) | `.cursor/skills/` 安全性检查报告 |

## 角色模板

| 资源 | 说明 |
|------|------|
| [zeroclaw-programmer/](../zeroclaw-programmer/) | Programmer 人格：SOUL.md、AGENTS.md，可复制到 `~/.zeroclaw/workspace/` |
