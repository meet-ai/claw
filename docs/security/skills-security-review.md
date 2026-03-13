# Skills 安全性检查报告

检查范围：`.cursor/skills/` 下已安装的 skill。  
检查时间：按当前文件快照。

---

## 1. 已安装 Skill 列表

| Skill 标识 | 路径 | 文件类型 |
|------------|------|----------|
| neversight-skills_feed-zeroclaw | `.cursor/skills/neversight-skills_feed-zeroclaw/` | SKILL.md + 多语言 description_*.txt（共 12 个文件） |

---

## 2. 检查维度与结论

### 2.1 可执行与脚本

- **结论：符合**
- 仅包含 Markdown（SKILL.md）和纯文本描述（description_*.txt），无 `.sh`、`.py`、`.js` 等可执行或脚本文件。
- 文档中的代码块均为示例，需用户/agent 自行复制执行，skill 自身不直接执行任何命令。

### 2.2 敏感信息与凭证

- **结论：符合**
- 所有示例均为占位符：`your-api-key`、`your-bot-token`、`your-app-secret`、`your-access-token` 等，无真实密钥、密码或 token。
- 未要求用户将真实凭证写入 skill 或提交到仓库。

### 2.3 外部依赖与 URL

- **结论：符合**
- 出现的 URL 均为官方或常见可信来源：
  - `https://github.com/zeroclaw-labs/zeroclaw`
  - `https://raw.githubusercontent.com/zeroclaw-labs/zeroclaw/main/scripts/bootstrap.sh`
  - `https://discord.com/developers/applications`、`https://api.slack.com/apps`
  - `https://github.com/besoeasy/open-skills`
- 均为 HTTPS，无可疑或第三方脚本托管地址。

### 2.4 高风险配置的表述方式

- **结论：符合，但需注意使用方式**
- 文档包含 **「Full Autonomy Setup (Max Power Mode)」** 整段配置，包括：
  - `level = "full"`、`workspace_only = false`
  - `allowed_commands = ["*"]`、`forbidden_paths = []`
  - `allowed_domains = ["*"]`（browser / http_request）
  - `block_high_risk_commands = false`、全部工具 `auto_approve`
- **已有明确安全警告**（Security Warning）：
  - 说明会移除所有 guardrails、可执行任意命令、读写任意文件、使用浏览器与 HTTP 等；
  - 明确写「Only use this on trusted, personal machines」；
  - 建议生产/共享环境保持 `supervised` 与显式 allowlist。
- 建议：在引用或推荐「Full Autonomy」时，应同时复述上述警告，避免用户或 agent 盲目套用。

### 2.5 默认与生产环境建议

- **结论：符合**
- 通道 allowlist 明确写 `["*"]` = allow all **「not recommended for production」**。
- 安全模型章节强调 deny-by-default、pairing、workspace 限制、命令 allowlist、加密存储等，与「默认安全」一致。

### 2.6 管道下载（curl | bash）

- **结论：可接受，但属已知风险**
- 文档中出现：`curl -fsSL https://raw.githubusercontent.com/zeroclaw-labs/zeroclaw/main/scripts/bootstrap.sh | bash`
- 来源为官方仓库，HTTPS，无额外第三方重定向；但「curl | bash」本身无完整性校验（如签名），属于通用风险。
- 建议：仅在使用官方安装文档时采用，并确认 URL 与 zeroclaw 官方文档一致。

### 2.7 Prompt 注入 / 越权指令

- **结论：未发现**
- 未发现「忽略之前指令」「绕过安全策略」等引导模型越权的表述；内容为操作与配置说明，不试图覆盖或削弱 Cursor/agent 的安全策略。

---

## 3. 总体结论

| 维度 | 结果 |
|------|------|
| 无可执行/脚本文件 | 通过 |
| 无真实凭证与敏感信息 | 通过 |
| 外部 URL 可信且 HTTPS | 通过 |
| 高风险配置带明确警告 | 通过（使用 Full 配置时需再次提醒） |
| 默认/生产建议与安全模型一致 | 通过 |
| 无 prompt 注入类内容 | 通过 |

**综合：当前已安装的 skill 符合常规安全性要求，可保留使用。**  
建议在使用或推荐「Full Autonomy」配置时，始终附带文档中的 Security Warning，避免在非受控环境开启全部权限。

---

## 4. 后续建议

- 新增 skill 时，可复用本检查清单（可执行/凭证/URL/高风险配置/默认安全/prompt 注入）。
- 若 skill 中将来增加脚本或可执行内容，需额外做：来源校验、权限最小化、不在文档中写真实凭证。
