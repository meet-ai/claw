# ZeroClaw 如何运行和控制其他工具 — 调研方案

纯调研文档，不涉及具体实现代码；重点说明 ZeroClaw 的「工具」从哪来、如何被调用、有哪些控制手段，以及「控制 Cursor 等外部工具」在其中的位置。

---

## 1. 总体模型：谁在运行、谁被控制

- **运行者**：ZeroClaw 的 **Agent Loop**（单次会话内：收消息 → 组上下文 → 模型推理 → 解析 tool call → 执行工具 → 把结果塞回上下文 → 继续推理或结束）。
- **被控制者**：「工具」—— 一次离散的、有名字和参数的调用，由 ZeroClaw 在 loop 内**同步或异步执行**，结果返回给模型。
- **控制** 体现在：**是否允许执行、在什么范围执行、超时与审批、子 agent 能用哪些工具**，均由 ZeroClaw 的策略与配置决定，而不是由模型或外部系统直接决定。

因此，「ZeroClaw 控制 Cursor」在架构上 = 把 Cursor 变成 ZeroClaw 眼中的**一种工具**，由 ZeroClaw 决定何时调、传什么参数、是否要审批、在哪个工作区生效。

---

## 2. 工具从哪来：四类来源

| 来源 | 说明 | ZeroClaw 如何「运行」它 |
|------|------|------------------------|
| **内置工具** | 编译进二进制，实现 `Tool` trait，在 factory/registry 中注册。 | 进程内直接调用对应 Rust 实现；无独立进程（除非实现内部起子进程）。 |
| **自定义 Tool** | 自写 Rust 代码实现同一 `Tool` trait，在同一 registry 中注册。 | 同上；若在实现里调 `shell` 或 `Command`，则通过子进程运行外部程序。 |
| **MCP 工具** | 外部 MCP Server 暴露的工具，通过配置挂到 ZeroClaw。 | ZeroClaw 作为 MCP 客户端，通过协议向 MCP Server 发「调用某工具 + 参数」；**实际执行在 MCP Server 进程**（可能是本机子进程或远程服务）。 |
| **Delegate（子 agent）** | 一个名为 delegate 的**工具**，参数里带「交给哪个子 agent、任务是什么」。 | ZeroClaw 调 delegate 工具的实现；内部会起/复用子 agent 的推理与 **run_tool_call_loop**；子 agent 只能使用父 agent 允许的**工具子集**。 |

要点：

- **运行** = 在 loop 里根据 LLM 输出的 tool call，从 registry 找到同名工具并执行其实现。
- **控制** = 通过 registry（谁能被看到）、SecurityPolicy（谁能被执行、在什么路径/命令下）、审批（Supervised 下是否要人等）来约束。

---

## 3. 工具如何被调用：从模型输出到执行

- **解析**：Agent loop 从模型回复里用正则匹配 `` ```tool_call `` / `` ```invoke `` 等代码块，取出工具名和参数；不匹配则当普通文本，**不会执行**。
- **Registry**：只注册过的工具会出现在「可用工具」里（系统提示词 / tool list）；LLM 只能「请求」这些名字；子 agent 的 registry 可以是父级的**过滤子集**（如 delegate 的 `allowed_tools`）。
- **执行**：`run_tool_call_loop` 在单轮内可能执行多次工具；同轮可做去重（如 `seen_tool_signatures`）；有超时与权限检查；若开启 Supervised，高风险的会在执行前走 **request_permission**（CLI 或 Telegram 等通道上可点批准/拒绝）。
- **结果**：工具返回值作为一条消息或附件塞回会话上下文，模型据此继续推理或结束。

所以：**任何「其他工具」若要以 ZeroClaw 统一方式被运行和控制，必须变成上述链路中的一环**——要么是内置/自定义 Tool（ZeroClaw 进程内执行或在此处起子进程），要么是 MCP 工具（由 ZeroClaw 通过 MCP 协议调用），要么是 delegate 调用的子 agent（子 agent 再用自己的工具集）。

---

## 4. 控制维度：ZeroClaw 能对工具做什么

| 维度 | 说明 |
|------|------|
| **可见性** | 只有进 registry 的工具才会被模型看到和请求；可针对 agent/子 agent 配置不同工具集。 |
| **自治级别** | Readonly / Supervised / Full：影响是否允许写文件、执行 shell、是否先审批。 |
| **安全策略** | 路径限制（workspace、allowlist、禁止 `..` 与任意绝对路径）、命令 allowlist、sandbox；与工具实现配合（如 shell 工具会校验命令）。 |
| **审批（HITL）** | Supervised 下部分工具或参数可触发「请求权限」；执行前挂起，等人批准/拒绝；不同通道（CLI、Telegram 等）可有不同审批方式。 |
| **超时** | 单次工具执行可设上限；agentic delegate 有独立超时（如 300s）。 |
| **工作区/环境** | 文件类工具和 shell 类工具通常限定在配置的 workspace；可配置 PATH、env 等。 |

这些都会作用在「工具」这一层；若 Cursor 被封装成一个 Tool，就会受到同样的策略和审批约束。

---

## 5. 外部/第三方「工具」的几种形态

- **通过 Shell 工具间接运行**  
  LLM 调用 ZeroClaw 内置的 **shell** 工具，传入诸如 `agent -p --workspace /path "任务"`。  
  - 运行：ZeroClaw 的 shell 工具实现里起子进程执行该命令。  
  - 控制：受 shell 的 allowlist/安全策略、工作区、超时、以及（若开启）审批约束。  
  - 优点：无需改 ZeroClaw 代码。缺点：依赖 LLM 自己拼命令；参数与结果非结构化；易受 shell 解析与安全策略限制（如重定向、引号等）。

- **作为自定义 Tool 封装**  
  在 ZeroClaw 里新增一个实现 `Tool` trait 的模块，内部用子进程调 Cursor CLI（或 ACP 客户端）。  
  - 运行：由 ZeroClaw 在 run_tool_call_loop 里调用该 Tool；Tool 内部再起 `agent -p ...` 或与 `agent acp` 通信。  
  - 控制：与其他 Tool 一致（registry、SecurityPolicy、审批、超时、workspace 校验）。  
  - 优点：参数与结果可结构化、可做路径校验和审计。缺点：需要改 ZeroClaw 代码并随其发布/部署。

- **通过 MCP 暴露 Cursor 能力**  
  若存在一个 MCP Server，对外提供「在某某目录执行 Cursor 任务」的工具，ZeroClaw 配置该 MCP 后即可在 registry 里出现对应工具。  
  - 运行：ZeroClaw 按 MCP 协议向该 Server 发调用；Server 内部调 Cursor CLI/ACP。  
  - 控制：ZeroClaw 侧仍可做可见性、审批、调用频率等控制；执行细节在 MCP Server 内。  
  - 优点：不改 ZeroClaw 核心，扩展在进程外。缺点：需维护 MCP Server 与 Cursor 的集成。

- **通过 Delegate 把 Cursor 当「子 agent 的专用工具」**  
  父 agent 有一个「调用 Cursor」的 Tool（如上两种之一）；子 agent 通过 delegate 被派任务，且 `allowed_tools` 里包含该 Cursor 工具。  
  - 运行：父 agent 决定何时 delegate；子 agent 在 loop 里可多次调用 Cursor 工具。  
  - 控制：子 agent 只能用父配置允许的工具；父可限制子仅能「用 Cursor 写代码」而不能直接 shell 等。

---

## 6. 对「ZeroClaw 控制 Cursor 做代码编写」的启示

- **运行**：Cursor 实际执行发生在 ZeroClaw 进程外（子进程或 MCP Server 进程）；ZeroClaw 只负责「何时发、发什么、结果怎么回传」。
- **控制**：  
  - 若用 **shell 工具**：控制靠现有 shell 策略 + 提示词约束 LLM 如何拼命令；能力有限。  
  - 若用 **自定义 Tool 或 MCP**：可对「工作区路径、超时、是否需审批」做明确策略，与 ZeroClaw 安全模型一致。
- **方案选择**：  
  - 只做验证/演示：可用「提示词 + shell 工具」让 ZeroClaw 间接调 Cursor。  
  - 要稳定、可运维、可审计：适合 **自定义 Tool** 或 **MCP Server 封装 Cursor**，由 ZeroClaw 通过统一的工具调用与策略层来「运行和控制」Cursor。

---

## 7. 小结

| 问题 | 结论 |
|------|------|
| ZeroClaw 如何**运行**工具？ | 在 Agent Loop 的 `run_tool_call_loop` 中，根据模型输出的 tool call，从 registry 查工具并执行其实现；内置/自定义 Tool 在进程内执行（或内部起子进程），MCP 工具通过协议调外部 Server，delegate 工具内部再跑子 agent 的 loop。 |
| ZeroClaw 如何**控制**工具？ | 通过 registry（可见性、工具子集）、SecurityPolicy（路径、命令、allowlist、sandbox）、自治级别、审批（request_permission）、超时、工作区与 env 配置等；所有工具统一受这些约束。 |
| 如何让 ZeroClaw 控制 Cursor？ | 把 Cursor 变成上述链路中的一种工具：要么让 LLM 通过 shell 工具拼 Cursor 命令（控制较弱），要么在 ZeroClaw 里加「调用 Cursor」的 Tool 或接一个提供该能力的 MCP Server，由 ZeroClaw 以统一方式运行并施加策略与审批。 |

本稿只做方案调研，不写具体代码；实现时可结合 `zeroclaw-controls-cursor-agent.md` 中的架构与任务清单落地。
