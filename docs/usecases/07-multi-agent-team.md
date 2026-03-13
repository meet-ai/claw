# 07：Multi-Agent Team（多 Agent 分工团队）

多个专职 agent（策略、增长、营销、开发等）共享记忆与目标，通过单一入口（如 Telegram 群）按 @ 唤起，各自执行定时任务与按需任务。

---

## 目标

- 策略 / 业务 / 营销 / 开发等角色拆成不同 agent，各用适合的模型与职责。
- 共享 GOALS.md、DECISIONS.md、PROJECT_STATUS 等；各 agent 有私有目录存领域笔记。
- 一个 Telegram 群（或 Discord）：@milo @josh @marketing @dev 分别唤起对应 agent；无 @ 时由主 agent（如 Milo）处理。

---

## 前置条件

- **OpenClaw**：Telegram（或 Discord）；sessions_spawn / sessions_send；共享目录（如 team/）与各 agent 私有目录。
- **ZeroClaw**：当前多为单 channel（如 Discord），可先用「单入口 + 规则里按关键词/意图路由到不同逻辑」模拟多角色；若支持多 session/label，再按下方规则派发。

---

## ZeroClaw 实现（单通道时做意图路由）

若无「多 session 按 @ 路由」，可在 SOUL/AGENTS 中约定「多角色人格」：同一主 agent 根据用户 @ 或明确角色名切换行为与记忆上下文。

```markdown
## 多角色团队（单入口模拟）

用户可说「问 Josh：本季转化率」或「让 marketing 给三个选题」。

- 当提到 Josh / 业务 / 数据 → 用「业务分析」人格：查数据、竞品、单位经济，回复简洁数字驱动。
- 当提到 marketing / 选题 / 内容 → 用「营销」人格：查趋势、给选题或初稿。
- 当提到 dev / 代码 / 技术 → 用「开发」人格：代码、架构、CI。
- 当无指定或提到 Milo / 策略 → 用「策略」人格：综合各角色信息给优先级与决策建议。

共享上下文：每次回复前可读 workspace 下 GOALS.md、PROJECT_STATUS.md（若存在）。
```

真正多 agent 时：每个角色一个 session/label，主 agent 根据 @ 或指令 sessions_send 到对应 label。

---

## OpenClaw 实现

1. 在 Telegram 建群，为每个角色配置对应 session（或 bot 内路由）。
2. 共享目录结构示例：

```text
team/
├── GOALS.md
├── DECISIONS.md
├── PROJECT_STATUS.md
├── agents/
│   ├── milo/
│   ├── josh/
│   ├── marketing/
│   └── dev/
```

3. 各 agent 的 SOUL 与每日任务（HEARTBEAT）见原 usecase [multi-agent-team](awesome-openclaw-usecases/usecases/multi-agent-team.md)。

---

## 易错点

- **共享文件写入冲突**：约定谁可写 GOALS/PROJECT_STATUS，避免多 agent 同时写同一文件。
- **单通道下**：用「人格切换」只能模拟，无法真正并行执行；需要并行时需运行时支持多 session。
