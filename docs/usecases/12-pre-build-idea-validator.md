# 12：Pre-Build Idea Validator（建前想法验证）

在新项目/新功能动手写代码前，先扫 GitHub、HN、npm、PyPI、Product Hunt 等，得到「竞争热度」分数（reality_signal）与竞品列表，再决定是否继续、差异化还是放弃。

---

## 目标

- 用户提出「做一个 XXX」时，agent 先跑 idea_check（或等价），再写代码。
- 得到 reality_signal（0–100）、top 竞品与 pivot 建议；按分数执行：>70 先停并讨论，30–70 展示结果与差异化建议，<30 可继续建。
- 避免花大量时间做一个已有大量现成方案的方向。

---

## 前置条件

- **OpenClaw**：idea-reality-mcp 作为 MCP server 配置进 OpenClaw；agent 能调用 idea_check。
- **ZeroClaw**：当前无 MCP；可改用「规则 + 脚本」：本机装 idea-reality-mcp 或自写脚本调其逻辑，agent 在「要建新项目时」先执行该脚本并解析输出，再按规则决定是否继续。

---

## ZeroClaw 实现

### 1. 若本机可跑 idea-reality-mcp

通过 shell 调用（例如 `uvx idea-reality-mcp` 或封装成脚本），将「想法描述」传入，解析 stdout 中的 reality_signal 与竞品列表；若无法直接调用 MCP，可写一脚本用 HTTP 或子进程与 idea-reality 交互，agent 只执行脚本并读结果。

### 2. SOUL/AGENTS 约定

```markdown
## 建前想法验证

在开始任何新项目、新功能或新工具前，必须先做想法验证。

1. 调用 idea_check（或运行 scripts/idea_check.sh "<想法描述>"），获取 reality_signal（0–100）与 top 竞品列表。
2. 若 reality_signal > 70：停止写代码，向用户报告 top 3 竞品与 star 数，询问是继续、差异化还是放弃。
3. 若 30–70：展示结果与 pivot_hints，建议一个现有项目未覆盖的细分角度后再决定是否继续。
4. 若 < 30：可继续建，并告知用户该方向较开放。
5. 在未展示 reality_signal 与竞品前，不开始写代码。
```

---

## OpenClaw 实现

1. 安装并配置 idea-reality-mcp（如 `uvx idea-reality-mcp`），在 OpenClaw 的 MCP 配置中加入该 server。
2. 在 agent 说明中加入上述「Before starting any new project… always run idea_check first」及分数规则。详见原 usecase [pre-build-idea-validator](awesome-openclaw-usecases/usecases/pre-build-idea-validator.md)。

---

## 易错点

- **ZeroClaw 无 MCP**：需用脚本封装 idea-reality 的调用与输出解析，并确保 agent 在「新项目」分支一定会执行该脚本。
- **误判为新项目**：小修小 bug 或明确「只改某行」时不必跑 idea_check；可在规则中限定「新 repo、新功能、新工具」才触发。
