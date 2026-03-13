# 21：Daily Reddit Digest（每日 Reddit 摘要）

从指定 subreddit 拉取热门/新帖，每日定时生成摘要并投递；根据用户反馈更新偏好（如不包含 meme），用于后续筛选。

---

## 目标

- 按用户提供的 subreddit 列表，拉取 hot/new/top 帖子。
- 每日固定时间（如 17 点）生成摘要并发送；可选每日问用户「这次摘要满意吗」并据此更新 memory 做更好筛选。
- 只读，不发文、不投票、不评论。

---

## 前置条件

- **OpenClaw**：reddit-readonly skill（ClawHub，无需 auth）；cron；Telegram/Discord。
- **ZeroClaw**：需能调 Reddit API 或只读 skill/脚本；cron；发结果到 channel。

---

## ZeroClaw 实现

若无 reddit-readonly，可用脚本调 Reddit API（只读）拉取指定 subreddit 的 hot/top，将标题与链接写入文件或 stdin，由 agent 整理成摘要；cron 每日执行并发 Discord。SOUL 约定：根据用户反馈（如「不要 meme」）更新 memory，下次摘要时读取该偏好。

---

## OpenClaw 实现

安装 reddit-readonly 后：

```text
每天 17 点拉取以下 subreddit 的热门帖并给我摘要：[列表]。为 Reddit 流程单独建一个 memory，记录我喜欢的帖子类型；每天问我是否满意这次列表，根据反馈更新 memory 规则（例如不包含 meme）。
```

详见 [daily-reddit-digest](awesome-openclaw-usecases/usecases/daily-reddit-digest.md)。

---

## 易错点

- **API 限速**：Reddit API 有 rate limit，subreddit 多时注意间隔与缓存。
- **只读**：严禁在 skill 或脚本中写 post/comment/vote，避免封号。
