# 09：Todoist Task Visibility（Todoist 任务可见性）

把 agent 执行的长任务状态、计划与进度日志同步到 Todoist（如分栏：进行中 / 等待 / 完成），便于用户在 Todoist 里看到 agent 在做什么、卡在哪。

---

## 目标

- Agent 接到复杂任务时，在 Todoist 创建对应任务，把「计划」写在描述里，状态映射到 Todoist 的 section（如进行中/等待/完成）。
- 执行过程中把子步骤完成情况以 comment 形式追加到该任务。
- 可选：心跳脚本发现长时间未更新的任务并提醒用户。

---

## 前置条件

- **ZeroClaw**：Todoist REST API 可用（需 API token）；agent 允许发 HTTP（或 shell 调 curl）；若用脚本，需允许执行该脚本。
- **OpenClaw**：同上；或使用现成 Todoist skill。

---

## ZeroClaw 实现

### 1. Todoist 侧准备

1. 登录 [Todoist 集成设置](https://app.todoist.com/app/settings/integrations) 获取 **API Token**。
2. 在 Todoist 新建项目（如「Agent Workspace」），获取 **project_id**：  
   `curl -s -H "Authorization: Bearer YOUR_TOKEN" https://api.todoist.com/rest/v2/projects` 查看返回的 `id`。
3. 在该项目下新建三个 section：`进行中`、`等待`、`完成`。获取 **section_id**：  
   `curl -s -H "Authorization: Bearer YOUR_TOKEN" "https://api.todoist.com/rest/v2/sections?project_id=PROJECT_ID"` 查看各 section 的 `id`。

### 2. 脚本部署

本仓库提供脚本：`scripts/todoist/todoist_api.sh`、`sync_task.sh`、`add_comment.sh`。复制到 workspace 供 agent 调用：

```bash
mkdir -p ~/.zeroclaw/workspace/scripts/todoist
cp scripts/todoist/*.sh ~/.zeroclaw/workspace/scripts/todoist/
chmod +x ~/.zeroclaw/workspace/scripts/todoist/*.sh
```

配置环境变量（写入 `~/.zeroclaw/workspace/.env` 或 daemon 启动前 export，勿提交到仓库）：

```bash
export TODOIST_TOKEN="your_api_token"
export TODOIST_PROJECT_ID="project_id"
export SECTION_ID_PROGRESS="section_id_进行中"
export SECTION_ID_WAITING="section_id_等待"
export SECTION_ID_DONE="section_id_完成"
```

Agent 运行时需能读到上述环境变量（例如 daemon 从 workspace 的 `.env` 加载，或你在 cron/启动脚本里 export）。

### 3. 脚本用法

| 脚本 | 用法 | 说明 |
|------|------|------|
| `sync_task.sh` | `sync_task.sh "标题" "In Progress" "" "计划描述"` | 创建任务，放入「进行中」 |
| `sync_task.sh` | `sync_task.sh "标题" "Done" "TASK_ID" ""` | 将已有任务移到「完成」 |
| `add_comment.sh` | `add_comment.sh "TASK_ID" "完成内容说明"` | 给任务追加一条 comment |

创建任务时 API 返回 JSON，其中 `id` 即后续 `sync_task.sh` 移栏和 `add_comment.sh` 所需的 `TASK_ID`。Agent 需解析该返回值并保存 TASK_ID，在子步骤完成时传 TASK_ID 调用 `add_comment.sh`，全部完成后用 TASK_ID 调用 `sync_task.sh` 移入「完成」。

### 4. SOUL/AGENTS 约定

```markdown
## Todoist 任务可见性

当用户给的任务较复杂（多步骤、耗时长）时：

1. 在开始前，执行 scripts/todoist/sync_task.sh：标题=任务摘要，状态=In Progress，描述=本次执行的「计划」（步骤列表）。从脚本返回的 JSON 中取出 task 的 id，记为 TASK_ID。
2. 每完成一个子步骤，执行 scripts/todoist/add_comment.sh TASK_ID "完成内容简述"。
3. 全部完成后，执行 scripts/todoist/sync_task.sh "原标题" "Done" TASK_ID ""，将该任务移到「完成」section。

脚本依赖环境变量：TODOIST_TOKEN、TODOIST_PROJECT_ID、SECTION_ID_PROGRESS、SECTION_ID_WAITING、SECTION_ID_DONE（由 workspace 或 daemon 配置，不写进 SOUL）。
```

### 5. 可选：心跳与卡住提醒

可增加定时任务：列出「进行中」section 中最近 N 分钟无新 comment 的任务，通过 Discord/Telegram 提醒用户「某任务可能卡住」。实现方式：用 Todoist API 拉取该 section 的 tasks，再拉每 task 的 comments，若最后一条 comment 早于阈值则发提醒。脚本可放在 `workspace/scripts/todoist/`，由 cron 定期执行。

---

## OpenClaw 实现

配置好上述三个脚本与环境变量后，在 AGENTS 中约定：复杂任务创建 Todoist 任务、子步骤写 comment、完成移栏。若使用现成 Todoist skill，则按该 skill 的接口替代脚本调用。

---

## 易错点

- **Token 与 ID**：仅用环境变量或本地配置文件，不要写进 SOUL 或提交到仓库。
- **描述与 comment 长度**：Todoist 对 description、comment 有长度限制，计划或日志过长时需截断或摘要。
- **脚本路径**：agent 从 workspace 根执行时，用 `workspace/scripts/todoist/sync_task.sh`；脚本内已用 `SCRIPT_DIR` 调用 `todoist_api.sh`，无需改 PATH。
