# 让 Agent 作为 ZeroClaw 的「员工」来工作

## 概念对应

| 概念 | 含义 |
|------|------|
| **一个员工** | 一个独立的 Agent：独立工作区、人格/规则、会话与记忆、可绑定的通道 |
| **Gateway** | 总调度：一个进程内可承载多个 agent（OpenClaw 已支持；ZeroClaw 多工作区在演进中） |
| **绑定 (binding)** | 某通道、某账号/群组 → 固定由某 agent 处理，即「这个员工负责这个渠道」 |

目标：为 ZeroClaw 配置出「一个 agent = 一个员工」，并让该员工在指定渠道上工作。

---

## 方式一：当前 ZeroClaw（单工作区 per 进程）

当前 ZeroClaw 默认 **一个进程一个工作区**，所以「一个员工」= 一个 ZeroClaw 实例（一份配置 + 一个 workspace）。

### 1. 初始化与配置

```bash
# 安装并初始化（交互式）
git clone https://github.com/zeroclaw-labs/zeroclaw.git  # 或 theonlyhennygod/zeroclaw
cd zeroclaw && cargo build --release && cargo install --path . --force

zeroclaw onboard --interactive
```

会生成/更新 `~/.zeroclaw/config.toml`，并配置 provider、API key、通道等。

### 2. 定义「员工」人格与规则（工作区文件）

在 ZeroClaw 的 **workspace 目录**（由 `config.toml` 或 `ZEROCLAW_WORKSPACE` 指定）下放置与 OpenClaw 对齐的文档，相当于该员工的「岗位说明 + 人格」：

| 文件 | 作用 |
|------|------|
| **AGENTS.md** | 操作规则：优先级、边界、禁止项（如「不把代码发出本会话」） |
| **SOUL.md** | 人格与风格：语气、擅长、不做什么、回复长度等（建议 <500 词） |
| **IDENTITY** | 可选：名字、展示用 emoji（AIEOS 或 identity 配置） |

示例 SOUL.md（代码员工）：

```markdown
You are a senior software engineer. You write clean, readable code.
When reviewing code, focus on bugs and security first.
You don't write tests unless explicitly asked.
Tone: direct, technical. No small talk.
```

### 3. 身份（可选）：AIEOS

若希望该员工有稳定身份（名字、动机、语言风格等），可用 AIEOS 格式，在 `config.toml` 中指定：

```toml
[identity]
format = "aieos"
aieos_path = "identity.json"
```

这样该 ZeroClaw 实例就固定为「一个带身份的员工」。

### 4. 通道与路由

- **CLI**：`zeroclaw agent` / `zeroclaw agent -m "Hello"` 直接和当前唯一 agent 对话。
- **常驻**：`zeroclaw daemon` 跑起后，通过配置好的 **Channel**（如 Telegram、Discord）收消息；当前单工作区下，所有消息都由这「一个员工」处理。
- 通道配置在 `config.toml` 的 channel 相关段；敏感项可用环境变量（如 `${env:VAR_NAME}`）。

### 5. 多「员工」的当前做法

- **多进程**：为每个员工起一个 ZeroClaw 进程，各自不同的 `--config` / `--workspace`，再通过反向代理或路由把不同通道/群组指到不同端口或实例。
- **单进程多身份**：目前单工作区下只能有一个主 agent；若要「多个员工」同进程，需等 **WorkspaceRegistry / 多工作区** 落地后再用「多 workspace + 每 workspace 一个 agent + bindings」的方式。

---

## 方式二：对齐 OpenClaw 的「多员工」流程（将来 ZeroClaw 多工作区可用时）

当 ZeroClaw 支持 **多工作区 / agents.list / bindings** 后，可完全按 OpenClaw 的「添加员工」流程操作：

1. **为每个员工建工作区**  
   `mkdir ~/.zeroclaw/workspace-<role>`（如 `workspace-coding`）。

2. **写 SOUL.md + AGENTS.md**  
   在工作区内写人格与规则（同上）。

3. **注册 agent**  
   `zeroclaw agents add <id> --workspace ~/.zeroclaw/workspace-<role>`。

4. **写进配置**  
   在配置（如 `config.toml` 或兼容的 agents 列表）里加入该 agent 的 id、workspace、可选 default。

5. **绑定通道**  
   配置 bindings：当 `channel = telegram` 且 `accountId = dev-group` 时，路由到 `agentId = coding`。这样「代码员工」只处理开发群。

届时可参考：OpenClaw 文档 [multi-agent](https://docs.openclaw.ai/concepts/multi-agent)、[agent workspace](https://docs.openclaw.ai/concepts/agent-workspace)。

---

## 小结：你现在该怎么让 agent 作为「员工」工作

| 目标 | 做法 |
|------|------|
| **一个员工、CLI 用** | `zeroclaw onboard` → 写 workspace 下 AGENTS.md/SOUL.md → `zeroclaw agent` |
| **一个员工、挂通道 24/7** | 同上 + 在 config 里配好 channel → `zeroclaw daemon` |
| **一个员工、有固定身份** | 在 config 里设 `identity.format = "aieos"` 和 `aieos_path` |
| **多个员工** | 目前：多进程，每进程不同 config/workspace；未来：等多工作区 + agents.list + bindings 后按 OpenClaw 流程添加并绑定 |

核心三点：**工作区文件定义「是谁、做什么、不做什么」**；**config 定通道与身份**；**多员工要么多进程，要么等多工作区支持**。
