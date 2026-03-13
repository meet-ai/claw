# 06：Autonomous Project Management（自治项目管理）

用共享 STATE.yaml 做去中心化协调，多 subagent 并行执行任务，主 session 只做「派活与汇总」，不充当总指挥。

---

## 目标

- 主 agent 收到任务后 spawn 子 agent（PM），子 agent 读写项目下的 `STATE.yaml` 推进任务。
- 多子 agent 并行、通过 STATE.yaml 发现依赖与未阻塞任务，自主认领。
- 主 session 仅做 spawn/send 与定期看状态汇总，不参与具体执行。

---

## 前置条件

- **ZeroClaw**：需支持 subagent（sessions_spawn / sessions_send 或等价能力）；文件系统可写；可选 Git 做 state 版本管理。
- **OpenClaw**：sessions_spawn / sessions_send；文件系统；Git 可选。

---

## ZeroClaw 实现

### 1. 约定 STATE.yaml 位置与格式

每个项目在根目录或约定目录下维护一个 `STATE.yaml`，例如：

```yaml
project: my-project-name
updated: 2026-03-12T00:00:00Z

tasks:
  - id: task-1
    status: in_progress
    owner: pm-frontend
    started: 2026-03-12T10:00:00Z
    notes: "进行中说明"
  - id: task-2
    status: blocked
    owner: pm-backend
    blocked_by: task-1
next_actions:
  - "pm-backend: task-1 完成后继续"
```

### 2. AGENTS.md 中追加 PM 委托规则

```markdown
## PM 委托模式（自治项目管理）

主 session 仅做协调，不执行具体任务。

流程：
1. 新任务到达 → 查 PROJECT_REGISTRY 或 memory 是否已有该项目的 PM
2. 有则 sessions_send(label="pm-xxx", message="[任务]")；无则 sessions_spawn(label="pm-xxx", task="[任务]")
3. PM 子 agent 在项目目录创建/更新 STATE.yaml，分解任务、更新 status、填写 next_actions
4. 主 agent 定期读 STATE.yaml 向用户汇总；或等子 agent 汇报完成

规则：
- 主 session 尽量只做 spawn/send，不替子 agent 改 STATE.yaml
- 每个 PM 拥有其项目下的 STATE.yaml；子 agent 可再 spawn 子子 agent 做并行子任务
- 建议对 STATE.yaml 的变更做 git commit 以便追溯
```

### 3. Label 约定

- 使用 `pm-{项目名}-{范围}` 便于区分，如 `pm-auth-refactor`、`pm-website-frontend`。

---

## OpenClaw 实现

与原 usecase 一致：在 AGENTS.md 中加入上述「PM Delegation Pattern」；用 `sessions_spawn` / `sessions_send` 派发任务，子 agent 读写 STATE.yaml。详见 [autonomous-project-management](https://github.com/openclaw/skills 或 awesome-openclaw-usecases/usecases/autonomous-project-management.md)。

---

## 易错点

- **主 session 不要替子 agent 写 STATE.yaml**：避免同一文件被多处写导致冲突或覆盖。
- **blocked_by 与 next_actions**：子 agent 要按依赖更新 status 和 next_actions，否则其他 agent 不知道何时可接手。
- **ZeroClaw 若无 sessions_spawn**：需用现有「多 agent/多会话」能力模拟（如不同 workspace 或脚本轮询），或仅用单 agent + STATE.yaml 做状态记录，不做真正并行。
