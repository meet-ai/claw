# ZeroClaw 定时任务并发送到 Discord

## 1. 前提

- 已配置 Discord 通道并能让 `zeroclaw daemon` 正常连上 Discord（见 [安装与 Discord 接入](install-and-discord.md)）。
- **定时任务只有在 `zeroclaw daemon` 运行时才会执行**（scheduler 在 daemon 内），所以要先 `zeroclaw daemon` 或 `zeroclaw service start`。

## 2. 定时任务怎么设

用 CLI 添加 cron，语法：

```bash
zeroclaw cron add "<cron 表达式>" "<要执行的命令>"
zeroclaw cron add --tz Asia/Shanghai "0 9 * * *" "<命令>"   # 带时区
zeroclaw cron add-at "2025-03-15T09:00:00+08:00" "<命令>"   # 单次
zeroclaw cron add-every 3600000 "<命令>"                     # 每 3600000 ms
zeroclaw cron once "30m" "<命令>"                            # 30 分钟后执行一次
```

查看/管理：

```bash
zeroclaw cron list
zeroclaw cron pause <id>
zeroclaw cron resume <id>
zeroclaw cron remove <id>
```

`<命令>` 是**一条 shell 命令**，由 daemon 到点执行。

## 3. 把结果发到 Discord 的两种方式

ZeroClaw 当前没有「cron 直接指定发到某 Discord 频道」的配置，需要靠**命令里自己发**。

### 方式一：Discord Incoming Webhook（推荐）

1. **在 Discord 里建 Webhook**  
   频道 → 编辑频道 → 整合 → Webhook → 新 Webhook，复制「Webhook URL」。

2. **写一个小脚本**（例如 `~/.zeroclaw/scripts/cron-to-discord.sh`）：

   ```bash
   #!/usr/bin/env bash
   # 用法: cron-to-discord.sh "Webhook URL" "要发的内容或标题"
   WEBHOOK_URL="$1"
   CONTENT="$2"
   if [[ -z "$WEBHOOK_URL" || -z "$CONTENT" ]]; then
     echo "Usage: $0 <WEBHOOK_URL> <CONTENT>" >&2
     exit 1
   fi
   # Discord 单条消息有长度上限，可截断
   PAYLOAD=$(printf '%s' "$CONTENT" | head -c 1900 | jq -Rs '{ content: . }')
   curl -s -X POST "$WEBHOOK_URL" \
     -H "Content-Type: application/json" \
     -d "$PAYLOAD"
   ```

   `chmod +x ~/.zeroclaw/scripts/cron-to-discord.sh`，并安装 `jq`（若没有）。

3. **定时任务里：先跑 agent（或任意命令），再把输出发到 Discord**

   ```bash
   # 每天 9 点：让 agent 生成一句话简报，结果发到 Discord
   zeroclaw cron add --tz Asia/Shanghai "0 9 * * *" \
     'OUT=$(zeroclaw agent -m "Give a one-sentence daily brief." 2>&1); ~/.zeroclaw/scripts/cron-to-discord.sh "https://discord.com/api/webhooks/YOUR_ID/YOUR_TOKEN" "$OUT"'
   ```

   把 `YOUR_ID/YOUR_TOKEN` 换成你的 Webhook URL 中对应部分，或直接整段 URL 放进脚本里用环境变量/配置文件读取（不要把 webhook 写进公开仓库）。

### 方式二：只发固定文案到 Discord（不跑 agent）

若只是「每天某时发一段固定或简单生成的内容」：

```bash
zeroclaw cron add --tz Asia/Shanghai "0 9 * * *" \
  '~/.zeroclaw/scripts/cron-to-discord.sh "https://discord.com/api/webhooks/..." "Good morning. Daily reminder: standup at 10:00."'
```

## 4. 注意

- Cron 的**工作目录、环境变量**可能与你在终端里不同；脚本里用绝对路径、必要时在 cron 命令里 `export VAR=value` 或 `source ~/.profile`。
- Webhook URL 不要提交到公开仓库；可放在 `~/.zeroclaw/` 下的配置文件或环境变量里，由脚本读取。
- 若希望「agent 的回复」和「发到 Discord」都在 ZeroClaw 内完成、且不自己写 Webhook 脚本，需要等 ZeroClaw 是否提供「cron + 指定 channel 投递」的配置（类似 OpenClaw 的 announce + channel）。

## 5. 常用命令汇总

| 目的           | 命令 |
|----------------|------|
| 添加每天 9 点  | `zeroclaw cron add --tz Asia/Shanghai "0 9 * * *" "<命令>"` |
| 列出任务       | `zeroclaw cron list` |
| 删除任务       | `zeroclaw cron remove <id>` |
| 确保到点会跑   | 保持 `zeroclaw daemon` 或 `zeroclaw service start` 运行 |
