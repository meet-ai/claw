# Tier1 快速上手：复制后如何用

复制配置后**还不能直接当“开箱即用”**，需要先完成一次性的环境与粘贴步骤，再按下面方式日常使用。

---

## 除了加规则，还要做什么？（总览）

| 类别 | 要做的事 |
|------|----------|
| **环境** | ZeroClaw 装好、Discord 在 config 里配好、`zeroclaw daemon`（或 service）在跑 |
| **规则** | 把 [合并版 Tier1 规则](tier1-rules-consolidated.md) 整块放进 SOUL.md（或 TIER1.md） |
| **Morning Brief** | Discord 建 Webhook → 本机建 `cron-to-discord.sh` → 用 `zeroclaw cron add` 加一条 8 点任务；daemon 常驻 |
| **可选** | 若要「加待办」真的创建 Todoist 任务：配 Todoist API token、project_id，并允许 agent 调 API（如 shell+curl 或 skill） |

其它场景（Second Brain、Knowledge Base、会议纪要、统一入口的“记一下/查知识库/今天有什么”等）只依赖**环境 + 规则**，不需要再单独配置。

---

## 一、使用前必须满足的条件

| 条件 | 说明 |
|------|------|
| ZeroClaw 已安装 | `zeroclaw --version` 能跑，见 [安装与 Discord](getting-started/install-and-discord.md) |
| Discord 已接通 | `~/.zeroclaw/config.toml` 里配好 `[channels_config.discord]`，`zeroclaw daemon` 能收到/发消息 |
| 使用哪个 workspace | Tier1 规则要写进**你用来当“个人助手”的 workspace**，默认是 `~/.zeroclaw/workspace/` |

说明：若你当前用的是 **zeroclaw-programmer**（写代码角色），Tier1 是「记忆 + 简报 + 会议」等，通常放在**同一个** workspace 也行（SOUL 里同时有 Programmer 和 Tier1 规则），或单独建一个 workspace 只做助手用。

---

## 二、一次性：把 Tier1 规则“复制过去”（单块，避免 SOUL 越写越长）

**不要**从 01～05 各文档里一段段“追加”到 SOUL，否则 SOUL 会越来越长。改为**只维护一块** Tier1 规则：

### 1. 用合并版「单块」规则（推荐）

- 打开 [Tier1 行为约定（合并版）](tier1-rules-consolidated.md)。
- 从 **「## Tier1 行为约定」** 到文末整段复制，粘贴到你本机 **`~/.zeroclaw/workspace/SOUL.md`** 里，作为其中一个二级标题区块（与 Programmer 等其它区块并存即可）。
- 以后增删改 Tier1 相关规则时，**只改 SOUL 里这一块**，不再往末尾追加新段落。

这样 SOUL 不会因为 Tier1 而无限变长；新规则都合并进这同一块即可。

### 2. 可选：拆到单独文件

若希望 SOUL.md 更短，可把上述整段放到 **`~/.zeroclaw/workspace/TIER1.md`**，在 SOUL.md 里只写一行：`Tier1 助手行为见 TIER1.md`。是否生效取决于 ZeroClaw 是否加载 workspace 下其他 .md；若不加载，仍用上面「单块进 SOUL」的方式。

### 3. 保存后

保存 SOUL.md（或 TIER1.md）后**无需重启**；下次 agent 被调用时会读到新内容。

### 3. Morning Brief 需要单独配置（cron + Webhook）

简报是**定时任务**，不是“对 bot 说一句话”就有的，需要你做一次：

1. **Discord 建 Webhook**  
   在要收简报的频道：编辑频道 → 整合 → Webhook → 新 Webhook，复制 Webhook URL。

2. **本机准备发 Discord 的脚本**  
   按 [定时任务并发送到 Discord](../getting-started/cron-and-discord.md) 里的「方式一」建好 `~/.zeroclaw/scripts/cron-to-discord.sh`，并 `chmod +x`。

3. **添加一条 cron**  
   在终端执行（把 `YOUR_DISCORD_WEBHOOK_URL` 换成真实 URL）：

   ```bash
   zeroclaw cron add --tz Asia/Shanghai "0 8 * * *" \
     'OUT=$(zeroclaw agent -m "You are sending the daily morning brief. Generate a single message with: 1) News — 2-3 overnight headlines (AI, startups, tech). 2) Today tasks — from memory or recent context. 3) Content ideas — 1-2 concrete outlines. 4) What I can do for you — 2-3 specific autonomous tasks. Under 800 words, same language as user." 2>&1); ~/.zeroclaw/scripts/cron-to-discord.sh "YOUR_DISCORD_WEBHOOK_URL" "$OUT"'
   ```

4. **保证 daemon 在跑**  
   定时任务只有 `zeroclaw daemon` 运行时才会执行：  
   `zeroclaw daemon` 或 `zeroclaw service start`。

---

## 三、日常具体怎么用

下面都是**复制并做完“二”之后**的用法。

### 1. 通过 Discord 和 bot 对话

1. 启动：`zeroclaw daemon`（若已装成服务则 `zeroclaw service start`）。
2. 在 Discord 里对 bot **发消息**（或 @bot）。

**Second Brain（记忆）**

- 要记住：发 **「记住：xxx」** 或 **「保存这个链接：https://…」** 或 **「提醒我读《xxx》」** → bot 会确认“已记住”。
- 要查记忆：发 **「我有没有记过关于 xxx 的？」** 或 **「之前保存的 xxx 是什么？」** → bot 会查 memory 并回答。

**Knowledge Base（链接入库）**

- 发 **「把这条链接加入知识库：https://…」**（或你在 AGENTS 里约定的说法）→ bot 会抓取并存到 `workspace/kb/` 并确认。
- 问 **「知识库里关于 xxx 有什么？」** → bot 会从 KB 查并回复。

**Multi-Channel（统一入口）**

- **「加个待办：明天交报告」** → 记到 memory 或创建 Todoist（若已配置）。
- **「今天有什么？」** → 综合日历/任务/记忆给一段今日安排。
- **「排个会：周三下午 3 点 和 张三 讨论需求」** → 若有日历 API 则创建，否则给你一段日历草稿。

**Meeting Notes（会议纪要）**

- 发一大段会议转录（或「会议纪要」+ 转录），并说：**「请按会议纪要流程：摘要 + 行动项表，并输出 Key Decisions 和 Action Items」** → bot 会按 04 里的格式输出。

### 2. 通过命令行单次发指令

不打开 Discord 时，可以：

```bash
zeroclaw agent -m "记住：下周一前完成设计稿"
zeroclaw agent -m "我有没有记过关于缓存方案的？"
zeroclaw agent -m "今天有什么要做？"
```

同样会走 SOUL/AGENTS 里的 Tier1 规则（前提是 `zeroclaw agent` 用的也是同一个 workspace，默认就是 `~/.zeroclaw/workspace/`）。

### 3. Morning Brief（简报）

- **不用你发消息**。每天 8:00（你 cron 设的时间）daemon 会跑一次 `zeroclaw agent -m "…"` 生成简报，脚本再把结果发到 Discord Webhook。
- 你只要在 Discord 对应频道看每天早上的那条消息即可。

---

## 四、检查是否生效

| 能力 | 怎么确认 |
|------|----------|
| Second Brain | 发「记住：测试 123」→ bot 回「已记住」；再发「我记过测试吗？」→ 能提到 123 |
| Knowledge Base | 发「加入知识库：https://某文章」→ 有确认；问「知识库里关于 xxx」→ 有引用 |
| Morning Brief | 第二天 8 点后看 Discord 该频道是否有一条简报；或 `zeroclaw cron list` 看该任务存在且未 pause |
| Meeting Notes | 发一段短转录 + 「请出摘要和行动项」→ 有结构化表格 |
| Multi-Channel | 发「加个待办：xxx」→ 有确认或已出现在 Todoist |

---

## 五、常见问题

- **复制的是仓库里的文件，没用？**  
  要改的是 **本机** `~/.zeroclaw/workspace/` 下的 SOUL.md / AGENTS.md，不是 `claw` 仓库里的 zeroclaw-programmer 或 docs 里的示例。仓库里的是“模板/文档”，复制内容过去后，改的是 zeroclaw 真正读的 workspace。

- **Discord 没反应？**  
  确认 `zeroclaw daemon` 在跑、config 里 Discord `allowed_users` 包含你的 Discord 用户 ID、MESSAGE CONTENT INTENT 已开。见 [安装与 Discord](getting-started/install-and-discord.md)。

- **Morning Brief 没收到？**  
  确认 `zeroclaw daemon` 在跑、`zeroclaw cron list` 里有 8 点那条、Webhook URL 正确、`cron-to-discord.sh` 可执行且路径在 cron 里写对。

- **没有 Todoist/日历 API？**  
  多通道里“加待办”“排程”会退化为：写 memory 或给你一段文字草稿，你手动复制到 Todoist/日历。这是设计如此，见 05-multi-channel-assistant 的「无 API 时」说明。
