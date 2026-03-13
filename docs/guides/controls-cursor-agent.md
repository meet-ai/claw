# ZeroClaw 控制 Cursor Agent 进行代码编写

## 目标

让 ZeroClaw 作为编排层，把「写代码 / 改代码」类任务下发给 **Cursor Agent** 执行：用户对 ZeroClaw 说「在项目 X 里修这个 bug」，ZeroClaw 调用一个「Cursor 工具」，由 Cursor CLI 在指定工作区内实际改文件、跑命令。

---

## 架构

```
用户 / 通道消息
       ↓
  ZeroClaw Agent Loop
       ↓
  LLM 决定调用工具 "cursor_code"（或类似名称）
       ↓
  ZeroClaw 执行 Tool：调用 Cursor CLI（或 ACP 客户端）
       ↓
  Cursor Agent 在指定 workspace 内执行（读文件、写文件、跑 shell）
       ↓
  工具将 Cursor 的输出/结果返回给 ZeroClaw
       ↓
  ZeroClaw 继续对话或结束
```

- **ZeroClaw**：会话、多轮、权限、通道；决定「何时让 Cursor 写代码」、传什么 prompt、workspace 路径。
- **Cursor Agent**：只负责在给定目录内做代码编辑与命令执行；通过 **Cursor CLI** 或 **ACP** 被 ZeroClaw 调用。

---

## 前置条件

| 项 | 说明 |
|------|------|
| Cursor CLI | 安装：`curl https://cursor.com/install -fsSL \| bash`，保证 `agent` 在 PATH |
| 认证 | `agent login` 或设置 `CURSOR_API_KEY` / `CURSOR_AUTH_TOKEN` |
| 工作区 | 代码所在目录；ZeroClaw 只允许在配置的 workspace（或 allowlist）下调用 Cursor |

---

## 实现方式一：Shell 子进程（推荐先做）

ZeroClaw 里新增一个 **Tool**，内部用子进程执行 Cursor CLI，把「自然语言任务 + 工作区路径」传进去。

### Cursor CLI 用法（非交互、可写文件）

```bash
# 非交互、输出到 stdout；默认即有写文件和 shell 权限（见官方 Parameters 文档）
agent -p --workspace /path/to/repo "在 auth 模块里修登录超时的 bug，只改必要代码"
```

- `-p` / `--print`：跑完再打印结果，适合脚本/自动化。
- `--workspace <dir>`：指定 Cursor 的工作区（必须与 ZeroClaw 允许的路径一致）。
- 输出可用 `--output-format json` 便于解析（如需要结构化结果）。

### Tool 行为约定

- **输入**：`prompt`（用户/LLM 描述的任务）、`workspace`（可选，默认用 ZeroClaw 当前 workspace）。
- **校验**：`workspace` 必须在 ZeroClaw SecurityPolicy / 配置的 allowlist 内，否则拒绝。
- **执行**：在 Rust 里 `std::process::Command` 调 `agent -p --workspace <workspace> "<prompt>"`，设置 `CURSOR_API_KEY` 等环境变量，捕获 stdout/stderr。
- **返回**：把 Cursor 的终端输出（或 JSON 中的 result）作为工具结果字符串返回给 ZeroClaw，供 LLM 总结或继续对话。

### 在 ZeroClaw 中的落点

- 新建 **`src/tools/cursor_agent.rs`**（或 `cursor_code.rs`），实现 `Tool` trait（与 `src/tools/traits.rs` 约定一致）。
- 在 **`src/tools/mod.rs`** 的 factory/注册处把该 tool 加入 registry，使 agent loop 能发现并调用。
- 配置：可从 `config.toml` 读 `cursor_cli_path`、`cursor_workspace_allowlist`、是否启用等。

---

## 实现方式二：ACP 客户端（进阶）

Cursor 提供 **ACP (Agent Client Protocol)**：`agent acp` 以 JSON-RPC over stdin/stdout 运行，可编程发 `session/new`、`session/prompt`、处理 `session/request_permission` 等。

- **优点**：流式输出、更细的权限与会话控制、可复用同一 session 做多轮。
- **缺点**：需在 ZeroClaw 里实现 JSON-RPC 客户端（或依赖现有 Rust ACP 库若有）、处理权限回调。

流程概要：

1. ZeroClaw 启动子进程 `agent acp`。
2. 按 [ACP 文档](https://cursor.com/docs/cli/acp) 顺序：`initialize` → `authenticate`（如 `cursor_login`）→ `session/new`（可带 `cwd` = workspace）→ `session/prompt`（传入用户任务）。
3. 处理 `session/request_permission`（返回 `allow-once` / `allow-always` / `reject-once`），并处理 `session/update` 拿到流式/最终结果。
4. 将最终结果或摘要作为 Tool 返回值回传给 ZeroClaw。

若先做「能跑通」，优先用方式一；需要更好体验时再在 ZeroClaw 里加 ACP 客户端或单独 ACP 服务进程供 Tool 调用。

---

## 安全与策略

- **路径限制**：只允许在 ZeroClaw 配置的 workspace 或显式 allowlist 下调用 Cursor；禁止传入任意绝对路径。
- **超时**：对 Cursor 子进程设最大执行时间，避免长时间卡住。
- **审计**：记录每次调用（workspace、prompt 摘要、退出码），便于排查与合规。
- **权限**：可把该 Tool 设为需人工确认（Supervised），或仅对部分 channel/用户开放。

---

## 任务清单（方式一：Shell Tool）

| 序号 | 项 | 说明 |
|------|------|------|
| 1 | 配置项 | 在 zeroclaw `config.toml` 或 env 中支持：`cursor_cli_path`、`cursor_workspace_allowlist`、`cursor_timeout_sec`、是否启用 |
| 2 | `cursor_agent.rs` | 实现 `Tool`：参数 `prompt`、可选 `workspace`；校验 workspace 在 allowlist；`Command::new(agent).args(["-p", "--workspace", ws, prompt])`；超时 + 捕获输出；返回字符串结果 |
| 3 | 注册 | 在 `src/tools/mod.rs` 将该 tool 加入 tool registry |
| 4 | 描述 | 在 tool 的 schema/description 中写清：供 LLM 选择「需要 Cursor 在指定目录写代码/改代码时」调用 |
| 5 | 文档/测试 | 在 ZeroClaw 仓库内补充该 tool 的用法说明；用单测或集成测覆盖「拒绝非法路径」「超时」「正常返回」 |

---

## 小结

- **让 ZeroClaw 控制 Cursor Agent 写代码** = 在 ZeroClaw 里加一个 **Tool**，该 Tool 要么调 **Cursor CLI**（`agent -p --workspace <path> "<task>"`），要么通过 **ACP** 与 `agent acp` 通信。
- 先实现 **Shell 子进程调用 CLI** 即可打通；**ACP** 用于后续要流式、多轮、细粒度权限时再上。
- 安全上：**仅允许指定 workspace、超时、可选人工确认**，与 ZeroClaw 现有 SecurityPolicy 对齐。
