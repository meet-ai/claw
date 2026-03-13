# Programmer 角色设计：调用 Cursor CLI 做代码编写与工具实现

## 1. 角色定义

| 项 | 说明 |
|----|------|
| **名称** | Programmer |
| **职责** | 在指定工作区内进行代码编写、工具实现、修 bug、小重构；不负责产品决策或非代码类任务。 |
| **执行方式** | 通过 **Cursor CLI**（`agent -p --workspace <path> "<task>"`）在 workspace 内实际改代码、跑命令；必要时辅以本地 shell（读日志、跑测试）。 |
| **边界** | 仅操作配置允许的 workspace（如 `~/source/claw`）；不修改系统或工作区外路径；高风险操作需审批（若在 ZeroClaw 侧开启 Supervised）。 |

## 2. 使用场景

- 用户/上游说：「实现 X 功能」「修 Y 的 bug」「在 Z 项目里加一个工具」→ Programmer 将任务转成 Cursor 的 prompt，调用 Cursor CLI，汇总结果。
- 在 Cursor 内直接写代码时，Programmer 规则约束：优先在 workspace 内编辑、必要时用非交互 CLI 做批量/头less 任务。

## 3. 两种落点（可并存）

### 3.1 ZeroClaw 侧：Programmer 作为 Agent 人格

- **位置**：ZeroClaw 的 workspace 使用「Programmer」人格（SOUL.md + AGENTS.md）。
- **行为**：该 agent 收到代码/工具类需求时，用 **shell 工具** 执行 Cursor CLI，例如：
  ```bash
  agent -p --workspace /Users/meetai/source/claw "用户给出的具体任务描述"
  ```
- **配置**：`autonomy.allowed_roots` 已包含 `~/source/claw`；确保 `allowed_commands` 包含执行 `agent` 所需（或为该 agent 单独放开）。
- **模板**：本仓库 `zeroclaw-programmer/` 下 SOUL.md、AGENTS.md 可复制到 `~/.zeroclaw/workspace/`，或与 `ZEROCLAW_WORKSPACE=~/source/claw` 配合使用（若 ZeroClaw 从该目录加载 workspace 文件）。

### 3.2 Cursor 侧：Programmer 规则

- **位置**：`.cursor/rules/programmer.mdc`。
- **行为**：在 Cursor 内对话时，Agent 以「Programmer」身份：只做代码与工具实现；涉及批量/头less 时优先使用 `agent -p --workspace <当前项目> "<task>"`；遵守项目规范与安全边界。
- **作用**：与 ZeroClaw 的 Programmer 人格一致，便于「人在 Cursor 里直接让 Agent 写代码」时行为统一。

## 4. 调用 Cursor CLI 的约定

- **命令形态**：`agent -p --workspace <绝对路径> "<任务描述>"`；路径必须在 ZeroClaw 的 allowlist 内（如 `~/source/claw`）。
- **环境**：执行时需能解析 `agent`（PATH）及认证（`CURSOR_API_KEY` 或已 `agent login`）。
- **结果**：以 Cursor 的 stdout（或 `--output-format json` 的 result）作为当次「代码执行结果」，由 Programmer 归纳后回复用户。

## 5. 安全与合规

- 仅允许在配置的 **allowed_roots** 下调用 Cursor；不在 prompt 中注入任意路径。
- 若 ZeroClaw 为 Supervised，对 shell / 写文件类工具可保留审批；Programmer 人格不绕过审批。
- 不在 SOUL/AGENTS 或 rule 中写真实密钥；仅引用环境变量或本地配置。

## 6. 文件清单

| 文件 | 用途 |
|------|------|
| 本文件 `programmer-role-design.md` | 本设计说明 |
| [zeroclaw-programmer/SOUL.md](../../zeroclaw-programmer/SOUL.md) | ZeroClaw Programmer 人格（语气、边界、何时调 Cursor） |
| [zeroclaw-programmer/AGENTS.md](../../zeroclaw-programmer/AGENTS.md) | ZeroClaw Programmer 操作协议（如何调 Cursor CLI、workspace 限制） |
| `.cursor/rules/programmer.mdc` | Cursor 侧 Programmer 规则（代码与工具实现、必要时用 Cursor CLI） |

## 7. 如何启用

### ZeroClaw 侧（Programmer 人格）

1. 将 `zeroclaw-programmer/` 下的 SOUL.md、AGENTS.md 复制到 ZeroClaw 的 workspace 目录（覆盖或替换原有）：
   - 默认：`cp zeroclaw-programmer/*.md ~/.zeroclaw/workspace/`
   - 若使用 `ZEROCLAW_WORKSPACE=~/source/claw` 且 ZeroClaw 从该目录读 workspace 文件：复制到 `~/source/claw/` 下相应位置（若支持）。
2. 确保 `~/.zeroclaw/config.toml` 中 `autonomy.allowed_roots` 包含你的代码库路径（如 `~/source/claw`）。
3. 若通过 shell 工具调 Cursor CLI，需在 `autonomy.allowed_commands` 中加入 `agent`（或使用将来实现的 cursor_agent tool）。
4. 启动：`cd ~/source/claw && zeroclaw agent`（或先 `export ZEROCLAW_WORKSPACE=~/source/claw` 再 `zeroclaw agent`）。

### Cursor 侧（Programmer 规则）

- 规则已放在 `.cursor/rules/programmer.mdc`，`alwaysApply: false`；在对话中通过 **@rule** 或选择「Programmer」相关规则时生效。
- 若希望默认启用：将 `alwaysApply` 改为 `true`（或按 Cursor 规则配置方式设为默认引用）。
