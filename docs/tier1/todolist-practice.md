# Tier Todolist 实践（每日聚焦、优先级、提醒）

这里的 todolist 指 Tier 场景里**给人用的每日待办**：用来聚焦当天要做的事、发现与添加更高优先级事务、以及提醒。不指开发任务清单（T-xxx 任务清单）。

**原则**：由 **agent 驱动和发现**更高优先级事务并**主动添加到 todolist**（Todoist 或 memory），而不只等人说「加待办」才记。

---

## 1. 每天得到「今日待办」——聚焦

**入口**：Morning Brief（03-morning-brief）每天定时发一条简报，其中包含 **Today’s tasks**。

- **有 Todoist/日历**：在 Morning Brief 的 prompt 里写明「从我的任务列表/日历拉取今日任务」；任务来源即 Todoist/日历，简报只是聚合展示。
- **无 Todoist**：prompt 里写「从 memory 与近期对话归纳今日该做的事」；平时用「加待办」把事记在 memory，简报时由 agent 归纳成今日列表。

**实践**：每天早晨看简报里的「今日任务」那一段，当作当天默认的 todo 表单，只做列表里的事即可聚焦。

---

## 2. Agent 驱动发现高优并写入 todolist

**谁来做**：agent 主动做，而不是等用户说「加待办」才记。

**发现来源**（agent 应扫描并推理）：
- **memory**：未标为「已完成」的待办、提醒、承诺、目标。
- **日历**：今日/明日事件，以及「会前要准备」等衍生任务。
- **近期对话**：用户提过要做但未落地的内容、会议行动项、邮件里说的 deadline。
- **时间信号**：已过期、即将到期（如 24–48 小时内）、重复出现的主题。

**发现后的动作**：
- **建议并添加**：推断出应算「今日高优」或「遗漏待办」后，直接调用「加待办」能力（创建 Todoist 任务或写 memory），并在简报或回复中列出「已加入今日待办：…」。
- **可选策略**：若希望先确认再加，可先输出「建议加入今日待办：A, B, C」，再执行「为以上项创建任务/写 memory」；默认推荐**直接添加**，减少摩擦，用户可在 Todoist/列表中删除或改期。

**何时执行**：
- **Morning Brief**：生成简报时先拉取日历 + 任务 + memory，发现高优/遗漏/到期项 → 写入 todolist → 再生成「今日任务」段落（含刚加入的项）。
- **用户问「今天有什么」「待会有什么」「给我简报」**：同样先做一轮发现与添加，再返回当前今日安排。

**实践**：早晨看简报时，今日任务里已包含 agent 自动发现并加入的高优项；白天问「今天有什么」时，agent 也会先扫一遍并补加遗漏，再回答。

### 约定写入 SOUL/AGENTS（agent 发现并加待办）

可放入 tier1-rules-consolidated 或 SOUL 的 Multi-Channel 区块：

```markdown
## Todolist：agent 驱动发现并写入

- 在生成 Morning Brief 或回答「今天有什么」「待会有什么」「简报」时，**先执行发现**：扫描 memory、日历（若有）、近期对话，找出（1）未完成的待办/提醒（2）已过期或 24–48 小时内到期的事项（3）从日历事件推断的衍生任务（如「会前准备」）（4）对话中提过但未落地的承诺。将上述项中应算今日高优或遗漏的，**主动加入 todolist**：有 Todoist 则创建任务，否则写入 memory 并标为待办。再生成「今日任务」列表或回复，列表中须包含本次新加入的项，并可在简报中注明「已加入待办：…」。
- 默认直接添加，无需逐条询问；若用户明确说过「建议先问我再加」则改为先列出建议，用户确认后再加。
```

### Morning Brief prompt 补充（发现 → 加 → 再列）

在 03-morning-brief 的简报 prompt 前增加一步（或写在同一 prompt 开头）：

```text
Before writing the brief: (1) Read memory and calendar (if available) for unfinished todos, reminders, overdue or due-soon items, and commitments from recent context. (2) For each item that should be today’s priority or was missed, add it to the user’s todolist (create Todoist task or write to memory as todo). (3) Then generate the brief; in "Today’s tasks" include these newly added items and all other today tasks.
```

---

## 3. 提醒

**方式 A：定时提醒（ZeroClaw cron）**

- 用 `zeroclaw cron add` 在固定时间发一条到 Discord/Telegram，例如：
  - 「明天收垃圾」「下午 3 点开会」「今天要交 X」。
- 脚本见 05-multi-channel-assistant 里「可选：定时提醒」；内容可写死或从 memory 读。

**方式 B：Todoist 自带提醒**

- 用「加待办」创建任务时，若走 Todoist，在任务上设 due/reminder；由 Todoist 推提醒。

**方式 C：记忆 + 简报**

- 对 agent 说「**提醒我下周三前交报告**」→ 写 memory；在 Morning Brief prompt 里加一句「检查 memory 里是否有按日期的提醒，若日期为今天或即将到期则列入简报」；你通过每日简报被提醒。

---

## 4. 最小可行闭环（无 Todoist）

1. **记**：有事就说「记一下要做 X」「提醒我 Y」→ 进 memory。  
2. **发现与加**：Morning Brief /「今天有什么」时，agent 先扫 memory+日历+对话，发现高优或遗漏 → **主动写入 memory 作为待办**，再输出今日任务。  
3. **看**：简报里的「今日任务」= 既有项 + agent 刚加入的项，当作当日 todo。  
4. **提醒**：重要时间点用 cron 发 Discord，或 memory 里「提醒我 …」+ 简报 prompt 约定「即将到期的提醒列入简报」。

---

## 5. 有 Todoist 时

- 「加待办」直接创建 Todoist 任务；**Morning Brief /「今天有什么」** 时，agent 先发现高优/遗漏/到期项 → **主动调用 Todoist API 创建任务**（或写 memory 若无法调 API），再拉取今日任务生成列表。
- 优先级可在 Todoist 里微调；agent 负责「发现 + 创建任务」和「在简报里列出今日任务」。
- 提醒以 Todoist due/reminder 为主；大块时间点用 cron 补一条到 Discord。

---

## 6. 和 Tier 文档的对应

| 目的           | 用的能力              | 文档 |
|----------------|-----------------------|------|
| 每天一份今日 todo | Morning Brief 的 Today’s tasks（含 agent 发现并加入的项） | 03-morning-brief |
| 发现并加高优   | Agent 主动扫描并写入 todolist；用户问「今天有什么」时同样先发现再回答 | 05、tier1-rules-consolidated |
| 提醒           | cron / Todoist / memory+简报 | 05、09、03 |
