# ZeroClaw 与 Agent 交互及代码编写调研

## 1. 概述

ZeroClaw 是 **Rust 实现的自主 AI Agent 运行时**，与 OpenClaw 同源（“OpenClaw done right”），通过 **trait 驱动** 扩展模型、通道、记忆和工具，无强厂商绑定。

- **仓库**: zeroclaw-labs/zeroclaw（以及 theonlyhennygod/zeroclaw）
- **形态**: 单 Rust 二进制，低内存、快启动，适合长驻 Agent

## 2. Agent 与 ZeroClaw 的交互架构

### 2.1 Agent Loop 流程（与 OpenClaw 对齐）

一次完整 Agent 运行：**接入 → 上下文组装 → 模型推理 → 工具执行 → 流式回复 → 持久化**。

| 阶段 | 说明 |
|------|------|
| 接入 | CLI `agent`、Gateway RPC `agent` / `agent.wait` |
| 上下文 | 系统提示词、技能、bootstrap、会话历史 |
| 推理 | 22+ 模型提供商，OpenAI 兼容 API |
| 工具执行 | `run_tool_call_loop`，按 Tool trait 调度 |
| 流式 | assistant/tool/lifecycle 等流事件 |
| 持久化 | 会话序列化、每会话串行避免竞态 |

### 2.2 与“代码编写”直接相关的入口

- **CLI**: `zeroclaw agent`、`zeroclaw daemon`
- **工具面**: 文件 I/O（workspace 内）、Shell、Git、浏览器（域名白名单）  
代码编写主要依赖 **文件写/读 + Shell**，在 Agent 侧体现为 **Tool 调用**。

## 3. 代码编写在 ZeroClaw 中的实现方式

### 3.1 Tool 扩展（代码即“工具”）

- **接口**: `src/tools/traits.rs` 中的 **`Tool` trait**
- **扩展方式**: 实现 `Tool` → 在 factory 模块注册 → 加入传给 agent loop 的 **tool registry**
- **安全**: 工作区作用域、沙箱、路径/命令白名单（SecurityPolicy）

### 3.2 工具调用在 Loop 中的执行

- **执行函数**: `run_tool_call_loop`
  - 解析模型输出中的 **tool call**，执行对应 Tool
  - 用 `seen_tool_signatures` 做**同轮去重**
  - 安全策略、超时、子 Agent 时可过滤工具集（agentic delegate）
- **代码编写** 实际是：模型输出“写文件/执行命令”类 tool call → 被解析并派发到 file_write / shell 等 Tool 实现

### 3.3 Tool Call 的解析格式（关键）

解析在 **`src/agent/loop_.rs`**，当前 **正则只认** 以下代码块形式：

- `` ```tool_call ``、`` ```tool-call ``、`` ```toolcall ``、`` ```invoke ``

**不认** 例如 `` ```tool file_write `` 这类格式。正则大致为：

```text
(?s)```(?:tool[_-]?call|invoke)\s*\n(.*?)
```

若 LLM 用了未支持的格式，会 **静默失败**：不报错，但不会真正执行写文件/命令，Agent 可能“幻觉”出成功和虚假的 `ls` 等输出。

## 4. Agent 工程协议（AGENTS.md，zeroclaw-labs 约定）

- **干净工作区**: 处理仓库前先建新的干净 git worktree，避免在错误目录执行
- **Trait 扩展优先**: 代码编写相关能力尽量通过 **实现 trait + 在 factory 注册**，而不是大范围重写
- **安全优先**: 工作区限定、沙箱、显式白名单

## 5. 自治与安全模式（与代码编写的边界）

| 模式 | 用途 |
|------|------|
| Readonly | 只读与低风险任务 |
| Supervised | 敏感操作需人工确认 |
| Full | 已批准工作流下的更大自主执行 |

代码编写通常需 **Supervised 或 Full**，并依赖 **workspace 路径与 SecurityPolicy**。

## 6. 已知坑与注意点

### 6.1 Tool Call 解析失败（Issue #1420）

- **现象**: Agent 报告 file_write 成功、列出不存在的文件
- **原因**: LLM 输出 `` ```tool file_write `` 等格式，与当前 regex 不匹配 → 静默不执行
- **建议**: 若自接 LLM，保证输出使用 `` ```tool_call `` / `` ```invoke `` 等已支持格式；或给 ZeroClaw 提 PR 放宽正则并加解析失败日志

### 6.2 工作区路径被拦截（Issue #2880）

- **现象**: 即使 `workspace_only = true` 和路径白名单，仍报 “path blocked by security policy”
- **建议**: 检查 SecurityPolicy 与 workspace 根路径配置，确保写代码的目标路径在允许范围内

### 6.3 子 Agent 与工具集

- 子 Agent（agentic delegate）可跑独立 tool-call 循环，但工具集可为父级的**过滤子集**，代码编写需在子 Agent 可见的工具列表中包含 file/shell 等。

## 7. 小结：Agent 如何通过 ZeroClaw 做代码编写

1. **入口**: CLI/Gateway 的 agent 命令或 RPC，触发一次 agent loop。
2. **上下文**: 系统提示词 + 技能 + 会话中注入“在 workspace 内写代码/跑命令”的说明。
3. **模型输出**: 必须使用 ZeroClaw 支持的 **tool call 代码块**（如 `` ```tool_call ``），参数指向 file_write、shell 等。
4. **执行**: `loop_.rs` 解析 → `run_tool_call_loop` 派发到对应 **Tool 实现**（文件、Shell 等），在 **SecurityPolicy** 与 workspace 限定下执行。
5. **扩展**: 自定义“代码编写”能力（如 LSP、格式化）可 **实现 `Tool` trait 并注册**，不改核心 loop。

**文档与代码位置速查**  
- Agent 协议: zeroclaw-labs/zeroclaw `AGENTS.md`  
- 命令参考: zeroclaw-labs/zeroclaw `docs/commands-reference.md`  
- 工具 trait: `src/tools/traits.rs`  
- 解析与 loop: `src/agent/loop_.rs`  
- 官网与研究: https://zeroclaw.bot 、https://zeroclaw.bot/zh/research/
