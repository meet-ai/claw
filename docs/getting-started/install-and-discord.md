# ZeroClaw：安装、配置、角色与 Discord 接入

本文档覆盖：安装、配置文件要点、子角色（agents）设置、以及将 Bot 接入 Discord 群组的完整步骤，并标出容易混淆和出错的地方。

---

## 一、安装

### 方式 A：克隆仓库后本地构建

```bash
git clone https://github.com/zeroclaw-labs/zeroclaw.git
cd zeroclaw && ./bootstrap.sh
```

### 方式 B：一键脚本（不克隆到当前目录）

```bash
curl -fsSL https://raw.githubusercontent.com/zeroclaw-labs/zeroclaw/main/scripts/bootstrap.sh | bash
```

### 新机器（缺 Rust 或系统依赖时）

```bash
./bootstrap.sh --install-system-deps --install-rust
```

### 安装后快速接入 API（可选）

```bash
zeroclaw onboard --api-key "your-api-key" --provider openrouter
```

### 验证

```bash
zeroclaw --version
# 若提示命令不存在，把 cargo bin 加入 PATH：
export PATH="$HOME/.cargo/bin:$PATH"
```

**注意：** 没有内置 `zeroclaw update`。更新可重新执行 `bootstrap.sh`，或从新克隆的仓库运行 `bash scripts/bootstrap.sh --prefer-prebuilt`。

---

## 二、配置

### 配置文件位置

- **主配置：** `~/.zeroclaw/config.toml`（TOML 格式）
- **工作区：** `~/.zeroclaw/workspace/`（SOUL.md、AGENTS.md、IDENTITY.md、USER.md 等）

### 核心配置项（常用）

| 配置项 | 说明 | 示例 |
|--------|------|------|
| `default_provider` | 默认模型提供商 | `openrouter`、`custom:https://api.deepseek.com` |
| `default_model` | 默认模型 | `deepseek-chat`、`anthropic/claude-sonnet-4.5` |
| `default_temperature` | 温度 0–2 | `0.7` |
| `api_key` | 主 API 密钥（部分 provider 会加密存储） | 见各提供商文档 |

### 自定义 API 端点（如 DeepSeek）

```toml
default_provider = "custom:https://api.deepseek.com"
default_model = "deepseek-chat"
api_key = "your-api-key"
```

### 安全相关

- 建议：`chmod 600 ~/.zeroclaw/config.toml`，避免配置（含 token）被其他用户读取。
- 修改配置后建议执行 `zeroclaw doctor` 再重启 daemon。

---

## 三、设置子角色（agents）

子角色用于「主 agent 把任务委托给专门角色」：在对话中通过 delegate 指定角色名和任务内容，由对应配置的 agent 执行。

### 配置结构

在 `~/.zeroclaw/config.toml` 中增加 `[agents]`，每个子角色一块 `[agents.角色名]`：

```toml
[agents]

[agents.DevTeam]
provider = "custom:https://api.deepseek.com"
model = "deepseek-chat"
system_prompt = """你是 DevTeam，负责代码编写与工具实现。只在当前 workspace 内改代码、跑命令。..."""
agentic = true
allowed_tools = ["shell", "file_read", "file_write", "list_dir", "memory_search", "memory_read"]
max_iterations = 10

[agents.Product]
provider = "custom:https://api.deepseek.com"
model = "deepseek-chat"
system_prompt = """你是产品角色，负责需求、优先级、验收标准与文档。..."""
agentic = true
allowed_tools = ["shell", "file_read", "list_dir", "memory_search", "memory_read", "web_fetch", "web_search"]
max_iterations = 8
```

### 常用字段

| 字段 | 说明 |
|------|------|
| `provider` / `model` | 该角色使用的模型 |
| `system_prompt` | 角色人设与职责 |
| `agentic` | 是否允许自主调用工具 |
| `allowed_tools` | 该角色可用的工具列表 |
| `max_iterations` | 单次任务最大工具调用轮数 |

主 agent 在对话里通过 delegate 工具指定「角色名 + 任务」即可派活，例如：`delegate(agent="DevTeam", task="实现 xxx 功能")`。

---

## 四、添加 Discord 群组（完整步骤）

### 4.1 在 Discord 创建应用与 Bot

1. 打开 **https://discord.com/developers/applications**
2. 点击 **New Application**，起名后创建
3. 左侧进入 **Bot** → **Add Bot**
4. 在 Bot 页面：
   - 复制 **Token**（见下方「易错点」）
   - 在 **Privileged Gateway Intents** 中开启 **MESSAGE CONTENT INTENT**（否则收不到消息正文）

**中文界面如何找到 MESSAGE CONTENT INTENT：**  
左侧菜单可能是「基本信息、安装、OAuth2、**机器人**、表情符号、Webhook…」→ 点 **「机器人」** → 进入后**向下滚动**，找到 **「Privileged Gateway Intents」**（或「特权网关意图」）→ 打开其中的 **「MESSAGE CONTENT INTENT」**（消息内容意图）开关 → 如有「保存更改」则点保存。

**易错点：**

- **Application ID ≠ Bot Token**  
  - Application ID：在 **General Information** 里，是一串数字（如 `1481608254302715926`），不能当 Token 用。  
  - Bot Token：在 **Bot** 页的 **TOKEN**，形如 `MTQ4MTYw...xxx.xxxx...`（多段、含字母和点）。配置里必须填 **Bot Token**。
- **Token 泄露**：Token 一旦发到聊天、截图、仓库，必须到 Bot 页面 **Reset Token**，然后用新 Token 更新配置。旧 Token 会立即失效。

### 4.2 重定向 URI（若被要求必填）

若在 **OAuth2 → General → Redirects** 被提示「至少指定一个 URI」：

- 仅邀请 Bot 进服务器时不会真的用到重定向，但表单可能强制要求。
- 可添加：`http://localhost` 或 `https://localhost`，保存即可。

### 4.3 在 zeroclaw 中配置 Discord

编辑 `~/.zeroclaw/config.toml`，在 `[channels_config]` 下增加：

```toml
[channels_config]
cli = true
message_timeout_secs = 300

[channels_config.discord]
bot_token = "你的 Discord Bot Token（从 Bot 页面复制，不要用 Application ID）"
allowed_users = ["你的 Discord 用户 ID"]
```

- **allowed_users**：允许谁通过该 Bot 发指令。填 Discord **用户 ID**（一串数字）。
  - 空列表 `[]` = **拒绝所有人**，Bot 不会响应该服务器里任何人。
  - 获取用户 ID：Discord 设置 → 高级 → 开启「开发者模式」→ 在用户头像上右键 → 「复制用户 ID」。

**易错点：**

- Discord 没有类似 Telegram 的 `zeroclaw channel bind-discord` 命令，只能手动改 `config.toml` 的 `bot_token` 和 `allowed_users`。
- 填错成 Application ID 或漏填 `allowed_users`（留空）会导致无法使用或无人能控 Bot。

### 4.4 把 Bot 邀请进服务器（Add to Server）

**Server 是什么：**  
在 Discord 里，**Server** = 一个「服务器/群组」。**Add to Server** = 把 Bot 加到哪一个群组里；只有加进去后，Bot 才能在该群收消息、回复。

**步骤：**

1. 开发者后台 → 你的应用 → **OAuth2** → **URL Generator**
2. **SCOPES** 勾选：**bot**
3. **BOT PERMISSIONS** 勾选最小权限即可：
   - **Read Messages/View Channels**
   - **Send Messages**
   - **Read Message History**  
   若需要回复「主题/线程」里的消息，再勾 **Send Messages in Threads**
4. 复制页面底部 **GENERATED URL**
5. 在浏览器新标签打开该链接，在 **添加至服务器** 下拉中选择目标服务器，点击 **授权**

**若「添加至服务器」下拉为空：**

- 表示当前登录的 Discord 账号**没有任何可管理的服务器**（你不是创建者且没有「管理服务器」权限）。
- 解决：在同一账号下 **先创建一个服务器**（Discord 左侧服务器列表底部「+」→ 创建我的服务器），再用同一邀请链接，即可在下拉中看到该服务器并添加 Bot。

### 4.5 启动与校验

```bash
zeroclaw daemon
```

在 Discord 对应服务器里 @Bot 或直接发消息，应能收到回复。

可选检查：

```bash
zeroclaw channel list
zeroclaw channel doctor
```

**注意：** 同一 Bot Token 只能被一个 daemon 使用（长轮询）。多开 daemon 或用同一 Token 在多台机器跑，会导致冲突或收不到消息。

### 4.6 Discord 运行中常见日志与处理

| 日志 / 现象 | 原因 | 处理 |
|-------------|------|------|
| `Operation timed out (os error 60)`，反复 `connecting to gateway...` | 连 Discord 网关超时，多为国内网络/GFW 或未走代理。 | 见 **七、代理**；建议开 Clash **系统代理/全局** 或使用 `proxychains4 zeroclaw daemon`，让整个进程走代理（zeroclaw 的 `[proxy]` 可能不覆盖 Discord 通道）。 |
| `connected and identified` 后立刻 `Channel discord exited unexpectedly; restarting` | 连接成功但通道马上退出并循环重启。 | 先确认 **MESSAGE CONTENT INTENT** 已开（路径见 4.1 中文界面）；若已开仍出现，可能是 zeroclaw 已知 bug，可查 [GitHub Issues](https://github.com/zeroclaw-labs/zeroclaw/issues) 搜 discord。 |
| `ignoring message from unauthorized user: 用户ID` | 该 Discord 用户 ID 不在允许名单内，zeroclaw 按设计忽略其消息。 | 编辑 `~/.zeroclaw/config.toml`，在 `[channels_config.discord]` 下将 `allowed_users` 中加入该 ID，例如：`allowed_users = ["1032925155388821574"]`，保存后重启 daemon。 |

---

## 五、常见混淆与错误速查

| 问题 | 原因 / 处理 |
|------|-------------|
| Bot Token 填了仍报错 / 无响应 | 可能填成了 Application ID；或未开启 **MESSAGE CONTENT INTENT**；或 `allowed_users` 为空/未包含你的用户 ID。 |
| Add to Server 没有可选项 | 当前账号下没有「你有管理权限」的服务器；需先创建服务器或用有权限的账号操作。 |
| 重定向 URI 报错 | 在 OAuth2 → Redirects 随便填一个如 `http://localhost` 即可。 |
| Token 曾发到聊天/截图 | 必须到 Discord 开发者后台 Bot 页 **Reset Token**，并在 config 里更新为新 Token。 |
| Discord 一直 `connecting to gateway` 或 `Operation timed out (os error 60)` | 国内直连 Discord 被墙或超时；zeroclaw 的 proxy 配置可能不作用于 Discord 通道。 | 开 Clash 系统代理/全局，或 `proxychains4 zeroclaw daemon`，让整个进程走代理。 |
| Discord 已 `connected and identified` 但立刻 `exited unexpectedly; restarting` | 未开 MESSAGE CONTENT INTENT，或 zeroclaw 已知 bug。 | 先到 机器人 → Privileged Gateway Intents 打开 MESSAGE CONTENT INTENT；仍出现则查 GitHub Issues。 |
| 日志里 `ignoring message from unauthorized user: 某ID` | 该用户未在 `allowed_users` 中。 | 在 `[channels_config.discord]` 的 `allowed_users` 中加入该 ID，保存后重启 daemon。 |
| `zeroclaw` 命令找不到 | 将 `$HOME/.cargo/bin` 加入 `PATH`。 |
| 配置改了不生效 | 改的是 `~/.zeroclaw/config.toml` 后需重启 `zeroclaw daemon`（或相应 service）。 |
| Channel unhealthy | 执行 `zeroclaw channel doctor`，检查 `bot_token`、`allowed_users` 及 Discord 侧 Intent/权限。 |

---

## 六、常用命令汇总

```bash
zeroclaw onboard                    # 初始化/向导
zeroclaw onboard --channels-only   # 仅配置频道
zeroclaw daemon                    # 启动完整运行时（含 Discord）
zeroclaw status                    # 查看状态
zeroclaw doctor                    # 诊断
zeroclaw channel list              # 列出频道及状态
zeroclaw channel doctor            # 频道健康检查
zeroclaw service install           # 安装为系统/用户服务（开机自启）
zeroclaw service start / stop      # 启停服务
```

---

## 七、代理（Proxy）

在需要走代理访问 Discord/OpenAI 等（例如 GFW 环境）时，可开启 zeroclaw 的代理。

### 7.1 方式一：使用当前终端已设置的代理环境变量

你已在终端执行：

```bash
export https_proxy=http://127.0.0.1:7890 http_proxy=http://127.0.0.1:7890 all_proxy=socks5://127.0.0.1:7890
```

要让 zeroclaw **使用这些环境变量**，需要同时满足：

1. **在配置里开启 proxy**  
   编辑 `~/.zeroclaw/config.toml`，将 `[proxy]` 改为：

   ```toml
   [proxy]
   enabled = true
   no_proxy = []
   scope = "environment"
   services = []
   ```

   - `scope = "environment"` 表示使用进程继承到的 `http_proxy` / `https_proxy` / `all_proxy` 等环境变量（即你在终端 export 的那几个）。
   - 若文档或后续版本中 `scope` 可选值有变，以官方说明为准；常见还有 `zeroclaw`（仅用 ZEROCLAW_* 变量）、`services`（仅对列出的服务生效）。

2. **在同一终端里启动 zeroclaw**（保证环境变量已生效）：

   ```bash
   zeroclaw daemon
   ```

这样 Discord 网关、模型请求等出站流量会经你本机 7890 代理。

### 7.2 方式二：使用 ZEROCLAW_* 环境变量（不依赖 config）

不改 config 时，可用 zeroclaw 专用变量（官方 `.env.example` 中的约定）：

```bash
export ZEROCLAW_PROXY_ENABLED=true
export ZEROCLAW_HTTP_PROXY=http://127.0.0.1:7890
export ZEROCLAW_HTTPS_PROXY=http://127.0.0.1:7890
export ZEROCLAW_ALL_PROXY=socks5://127.0.0.1:7890
export ZEROCLAW_NO_PROXY=localhost,127.0.0.1
# 可选：scope 为 environment | zeroclaw | services
export ZEROCLAW_PROXY_SCOPE=zeroclaw
zeroclaw daemon
```

此时需在 config 里保持 `[proxy] enabled = true`，否则可能仍不生效（视版本实现而定）。若 `scope = "zeroclaw"`，则只用上述 ZEROCLAW_* 变量，不再读 `http_proxy`。

### 7.3 易错点

| 情况 | 处理 |
|------|------|
| 只 export 了 `http_proxy`，但 config 里 `enabled = false` | 将 `[proxy] enabled = true`，且 `scope = "environment"`。 |
| 用 systemd/launchd 以服务方式跑 zeroclaw | 服务默认不继承你终端的环境变量，需在 service 里配置 `Environment=HTTP_PROXY=...` 或使用 ZEROCLAW_* 并 `EnvironmentFile=`。 |
| 本地代理端口不是 7890 | 把上面所有 `127.0.0.1:7890` 改成你实际端口（如 Clash 常用 7890 HTTP、7891 SOCKS）。 |
| 仍卡在 “connecting to gateway” | 确认浏览器/curl 在同一代理下能访问 discord.com；若代理只开 HTTP 未开 SOCKS，可先只设 `HTTP_PROXY`/`HTTPS_PROXY` 试。 |

---

文档中若与官方最新文档不一致，以 [zeroclaw 官方仓库](https://github.com/zeroclaw-labs/zeroclaw) 为准。
