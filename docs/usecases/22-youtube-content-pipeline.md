# 22：YouTube Content Pipeline（YouTube 内容管线）

定时扫 web + X 的 AI/领域热点，结合 90 天已发视频目录与历史选题做去重，将新选题 pitch 到 Telegram；在 Slack 分享链接时自动做调研、查 X、查知识库并生成 Asana 卡片（含大纲）。

---

## 目标

- 每小时（或每日）扫 breaking 新闻与 X，产出视频选题；与历史 pitch 与 90 天目录比对，避免重复。
- 将新选题发到 Telegram「视频选题」topic，带来源。
- 当用户在 Slack 某 channel 分享链接时，自动：调研该主题、搜 X 相关、查知识库、在 Asana 创建卡片并附完整大纲。

---

## 前置条件

- **OpenClaw**：web_search、x-research-v2、knowledge-base、Asana（或 Todoist）、gog（YouTube Analytics）；Telegram topic、Slack 监听。
- **ZeroClaw**：web_search 或等价；可写 SQLite（pitch 记录）；能发 Telegram/Discord；Slack/Asana 需 API 或脚本。

---

## ZeroClaw 实现

- **选题**：cron 周期性用 web_search 查热点，结果与本地 pitches 表（及可选 90 天目录文件）比对，新选题写入表并发 Discord/Telegram。
- **链接触发**：若 ZeroClaw 能收 Slack 事件或轮询某 channel，可约定「该 channel 出现链接时」触发 agent 做调研并写 Asana（或输出大纲到 channel）; 若无 Slack 集成则改为「用户粘贴链接到 Discord + 说做选题」时执行同样流程。

SOUL 约定：用户说「做视频选题」或提供链接时，执行调研 + 去重 + 输出大纲或创建任务。

---

## OpenClaw 实现

见原 usecase [youtube-content-pipeline](awesome-openclaw-usecases/usecases/youtube-content-pipeline.md)：hourly cron、pitches 表与向量去重、Slack #ai_trends 链接触发、Asana 卡片。

---

## 易错点

- **去重**：历史 pitch 与 90 天目录需持久化，否则会重复推荐。
- **Slack 权限**：监听某 channel 需相应 bot 权限与事件订阅。
