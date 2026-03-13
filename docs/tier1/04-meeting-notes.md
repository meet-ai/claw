# Tier1-4：Meeting Notes & Action Items（会议纪要与会后任务）

将会议转录转为结构化摘要与行动项，并可选创建 Jira/Linear/Todoist 任务、把摘要发到 Discord/Slack。

---

## 目标

- 输入：会议转录（粘贴到对话或指向 .txt/.vtt 文件）。
- 输出：简短摘要（关键决策 + 议题）+ 行动项表（任务、负责人、截止日）+ 可选创建任务 + 摘要发群。

---

## 前置条件

- 转录来源：Otter/Meet/Zoom 导出，或直接粘贴。
- 任务创建：Jira/Linear/Todoist/Notion 需 API token；ZeroClaw 可用 shell + curl 调 API，OpenClaw 若有对应 skill 则直接调用。
- 摘要投递：Discord Webhook 或 Slack channel；见 [cron-and-discord](https://github.com/meetai/claw/blob/main/docs/getting-started/cron-and-discord.md)。

---

## 通用：摘要与行动项格式约定

在 SOUL 或 AGENTS 中约定，写会议纪要时统一用以下结构：

```markdown
- **Date & Attendees** — 日期与参会人
- **Key Decisions** — 编号列出已决定事项
- **Action Items** — 表格：Task | Owner | Deadline | Status
- **Open Questions** — 未决事项或待跟进
```

---

## 单次使用（粘贴转录）

用户发一条消息，包含转录或文件路径，例如：

```text
我刚开完会，这是转录：

[paste transcript]

请：
1. 写一份简短摘要（最多 5 条要点），包含关键决策与讨论主题。
2. 提取所有行动项，每项标明：做什么、谁负责（对应用户提供的名单）、截止日（若未提则标 TBD）。
3. 用上面约定的格式输出（Date & Attendees, Key Decisions, Action Items, Open Questions）。
4. （若已配置）为每个行动项创建 Jira/Linear/Todoist 任务，并把完整摘要发到 #meeting-notes。
```

---

## ZeroClaw：自动创建任务（可选）

若无现成 skill，可用 shell + curl。在 AGENTS 中约定：

- 创建 Todoist 任务：调用 Todoist REST API，需 `api_token`、`project_id`（及可选 `section_id`）。
- 创建后在同一轮回复中列出「已创建任务：标题 + 链接/ID」。

示例（仅说明格式，token 用环境变量）：

```bash
# 创建 Todoist 任务示例（实际 token 从环境变量读取）
curl -X POST "https://api.todoist.com/rest/v2/tasks" \
  -H "Authorization: Bearer $TODOIST_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"content":"<任务标题>","project_id":"<project_id>","due_string":"<截止日>"}'
```

在 SOUL 中约定：若用户未提供 Todoist/Jira 配置，则只输出行动项表格，不执行创建，并提示「要自动创建任务请配置 TODOIST_TOKEN 与 project_id」。

---

## 自动化：定时扫描转录文件夹（可选）

仅当有稳定转录来源（如固定导出到某目录）时使用：

```text
每 30 分钟检查 ~/meeting-transcripts/ 下是否有新的 .txt 或 .vtt 文件。若有：
1. 解析为结构化摘要与行动项（格式同上）。
2. 为每个行动项创建 Linear/Todoist 任务（若已配置）。
3. 将摘要发到 Discord #team-updates（或 Slack）。
4. 将已处理文件移到 ~/meeting-transcripts/processed/。
```

ZeroClaw 可用 cron 每 30 分钟执行一次 `zeroclaw agent -m "…"`，或在 agent 指令中描述「每次被调用时先 list_dir 该目录，发现新文件再处理」；具体实现依赖你如何拿到新文件（脚本拉取 vs 手动放入）。

---

## OpenClaw 实现

与原 usecase 一致：粘贴转录并给出上述 prompt；若有 Jira/Linear/Todoist skill，在 prompt 中写明「为每个行动项创建 Jira ticket 并分配到对应人」「把摘要发到 #meeting-notes」。

---

## 易错点

- **负责人映射**：转录里的人名需与 Jira/Linear/Todoist 中的 assignee 对应；可在 memory 或 USER 中维护「姓名 → 账号/ID」映射，供 agent 查。
- **VTT/SRT**：保留时间轴有利于归属发言；若 agent 支持多行输入，直接粘贴即可。
- **先验证再自动化**：先用手动粘贴验证摘要与行动项质量，再上文件夹监听与自动建任务。
