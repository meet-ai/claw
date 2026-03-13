# 11：n8n Workflow Orchestration（n8n 工作流编排）

所有对外部 API 的调用（发 Slack、写表格、发邮件等）都通过 n8n 的 webhook 执行；API 密钥只存在 n8n 里，agent 只持有 webhook URL，实现凭证隔离与可观测。

---

## 目标

- Agent 不直接持有多余 API key；需要调外部服务时，调用 n8n 的 webhook，由 n8n 再调真实 API。
- 工作流在 n8n 里可视化、可锁定，便于审计与排错。
- 确定性操作（发消息、更新表格）由 n8n 执行，减少 agent 的 token 消耗。

---

## 前置条件

- **n8n**：已安装（Docker 或 `npm install n8n -g`），可访问其 API 与 webhook 地址。
- **ZeroClaw**：能发 HTTP（curl 或内置 http 工具）；allowed_commands 若用 curl 需放行。
- **OpenClaw**：同上；原 usecase 含 Docker 一键栈 [openclaw-n8n-stack](https://github.com/caprihan/openclaw-n8n-stack)。

---

## ZeroClaw 实现

### 1. 规则：外部 API 一律经 n8n

在 AGENTS.md 中约定：

```markdown
## n8n 集成

需要调用外部 API（Slack、邮件、表格等）时：

1. 不在环境或 skill 中存储 API key。
2. 先检查是否已有对应 n8n workflow（如 openclaw-slack-send）。
3. 没有则通过 n8n API 创建 workflow，包含 webhook 触发器；创建后通知用户去 n8n 里填凭证并锁定 workflow。
4. 之后一律用 POST webhook 调用，例如：
   curl -X POST http://n8n:5678/webhook/openclaw-slack-send \
     -H "Content-Type: application/json" \
     -d '{"channel":"#general","message":"..."}'
```

### 2. 建 workflow 与锁

- 由 agent 或你本人在 n8n 里创建 workflow，加入 Webhook 节点和对应服务节点（Slack、Gmail 等），在 n8n 里保存 API 凭证。
- 测试通过后锁定 workflow，避免 agent 再改。

### 3. 网络

若 ZeroClaw 与 n8n 同机或同网，`http://n8n:5678` 或 `http://localhost:5678` 需在 agent 可访问范围内。

---

## OpenClaw 实现

见原 usecase [n8n-workflow-orchestration](awesome-openclaw-usecases/usecases/n8n-workflow-orchestration.md)：Docker 栈或手动安装 n8n，AGENTS 中加入上述「n8n Integration Pattern」，建 workflow → 填凭证 → 锁 → 之后只调 webhook。

---

## 易错点

- **锁 workflow**：不锁则 agent 可能改掉你的节点或凭证配置。
- **URL 与网络**：agent 所在环境必须能访问 n8n 的 webhook URL；Docker 下注意网络与端口映射。
