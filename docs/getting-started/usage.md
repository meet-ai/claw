# ZeroClaw 使用说明

一个 workspace = 一家软件公司；主 agent 负责协调，子角色（Product / Dev / QA / DevOps 等）通过 delegate 执行具体任务，需要写代码时可调用 Cursor CLI。

---

## 1. 概念

| 概念 | 说明 |
|------|------|
| **Workspace** | 一家「公司」的共享空间：人格、规则、记忆、会话。默认目录 `~/.zeroclaw/workspace/`，或由 `ZEROCLAW_WORKSPACE` 指定。 |
| **主 agent** | 当前进程唯一的主脑，人格与规则由 workspace 根目录的 SOUL.md、AGENTS.md 等定义。 |
| **子角色 (delegate)** | 主 agent 可调用的专家，在 config.toml 的 `[agents.名字]` 中配置；共享同一 workspace，无独立目录。 |

---

## 2. 配置在哪里

| 改什么 | 改哪里 |
|--------|--------|
| 主 agent 人设、规则、记忆 | **Workspace**：`~/.zeroclaw/workspace/` 下的 SOUL.md、AGENTS.md、IDENTITY.md、USER.md 等。 |
| 有哪些子角色、各自职责与工具 | **config.toml**：`~/.zeroclaw/config.toml` 中的 `[agents.xxx]`。 |
| 允许执行的命令、允许的代码路径 | **config.toml**：`[autonomy]` 下的 `allowed_commands`、`allowed_roots`。 |

---

## 3. 当前子角色列表

| 名字 | 职责 | 是否可调 Cursor CLI |
|------|------|---------------------|
| **DevTeam** | 开发团队：代码编写与工具实现 | 是（通过 shell 执行 `agent -p --workspace ...`） |
| **Dev** | 开发：写代码、实现功能 | 是 |
| **QA** | 测试：跑用例、写/改测试、报 bug | 是 |
| **DevOps** | 构建、部署、CI/CD、脚本与配置 | 是 |
| **Product** | 产品：需求、优先级、验收、文档；需要时可看代码/生成文档 | 是 |
| **researcher** | 查资料、总结、看代码、生成示例；使用 Cursor CLI 进行 | 是 |

子角色调用 Cursor CLI 时，会使用 `allowed_roots` 中的路径作为 `--workspace`（当前示例为 `~/source/claw`）。

---

## 4. 怎么用

### 4.1 启动

```bash
# 进入允许的代码目录（或设置 ZEROCLAW_WORKSPACE）
cd ~/source/claw
zeroclaw agent
```

进入交互后，对**主 agent** 说话即可。

### 4.2 把任务交给子角色

用自然语言说明「交给谁、做什么」，主 agent 会调用 delegate 工具，例如：

- 「把「在 auth 模块加登录日志」交给 Dev 做」
- 「让 QA 为这个接口补一条单元测试」
- 「请 DevOps 检查一下当前项目的 CI 配置并给建议」
- 「让 Product 根据 README 整理一版需求要点」

主 agent 会选对应子角色（Dev / QA / DevOps / Product 等）并传入任务；若子角色需要写代码，会通过 shell 执行 Cursor CLI。

### 4.3 子角色调用 Cursor CLI 的方式

具备 shell 的子角色在需要写/改代码或看代码时，会执行：

```bash
agent -p --trust --workspace <workspace 绝对路径> "<任务描述>"
```

- **`--trust`**：headless（`-p`）下 Cursor 会问是否信任 workspace，不加会卡住；加 `--trust` 才能无人值守跑通。
- `<workspace 绝对路径>` 需在 config 的 **allowed_roots** 内（如 `~/source/claw`、`~/source/shawkeye`）；若用新项目，需把路径加入 `allowed_roots`。
- 需已安装 Cursor CLI（`agent` 在 PATH），并完成 `agent login` 或配置 `CURSOR_API_KEY`。

---

## 5. 常用命令

| 命令 | 说明 |
|------|------|
| `zeroclaw agent` | 启动交互对话（主 agent + 子角色） |
| `zeroclaw agent -m "一句话任务"` | 单轮对话 |
| `zeroclaw status` | 查看运行状态与配置摘要 |
| `zeroclaw doctor` | 自检配置与环境 |
| `zeroclaw daemon` | 后台常驻（配合 channel 时用） |

---

## 6. 注意事项

- **allowed_roots**：当前为 `["~/source/claw"]`，只有该路径下的目录可作为 Cursor CLI 的 `--workspace`；子角色拿到的 workspace 路径应在此范围内。
- **allowed_commands**：已包含 `agent`，子角色才可通过 shell 调 Cursor CLI；若删掉 `agent`，则无法调用。
- **Supervised 模式**：当前为 `autonomy.level = "supervised"`，部分高风险操作会要求审批；子角色执行 shell（含 Cursor CLI）时可能需你确认。
- **Cursor 认证**：本机需已 `agent login` 或设置 `CURSOR_API_KEY`，否则 Cursor CLI 会报错。

---

## 7. 相关文档

- 角色与 Cursor 控制：[Programmer 角色设计](../design/programmer-role-design.md)、[控制 Cursor 写代码](../guides/controls-cursor-agent.md)
- 子角色配置示例：`~/.zeroclaw/config.toml` 中 `[agents]` 段。
