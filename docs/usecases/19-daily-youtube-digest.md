# 19：Daily YouTube Digest（每日 YouTube 摘要）

从指定频道或关键词拉取近期新视频，取 transcript 后做摘要或要点提取，每日定时（或按需）投递到 Discord/Telegram。

---

## 目标

- 按频道列表或关键词获取过去 24–48 小时新视频。
- 对每个新视频取 transcript 并生成 2–3 条要点摘要。
- 每日固定时间（如 8 点）将摘要列表发到指定 channel；或用户说「生成今日 YouTube 摘要」时即时生成。

---

## 前置条件

- **OpenClaw**：youtube-full skill（ClawHub）；TranscriptAPI 等；cron 或 schedule。
- **ZeroClaw**：需能调 YouTube 数据（API 或第三方 transcript 服务）；cron；发 Discord 的 Webhook。

---

## ZeroClaw 实现

若无 youtube-full，可用脚本调 YouTube Data API 拉频道最新视频列表，再用 transcript 服务取正文，写入临时文件后由 agent 做摘要；cron 每日执行并将结果发 Discord。

SOUL 约定：当用户说「今日 YouTube 摘要」或收到定时触发时，读取脚本产出的「新视频 + transcript」文件，生成摘要列表并回复或发 channel。

---

## OpenClaw 实现

安装 youtube-full skill 后，对 agent 说（或写入 AGENTS）：

```text
每天 8 点拉取以下频道过去 24–48 小时新视频，取 transcript 后给每条 2–3 句摘要，发到我的 Telegram/Discord。频道列表：[...]。把我的频道列表记在 memory 里方便以后修改。
```

详见 [daily-youtube-digest](awesome-openclaw-usecases/usecases/daily-youtube-digest.md)。

---

## 易错点

- **配额与限速**：YouTube API 与 transcript 服务有配额，频道/视频多时注意去重与限频。
- **ZeroClaw**：无现成 youtube skill 时需自写脚本或外包服务，agent 只做「读结果 + 摘要」。
